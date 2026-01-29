import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'dart:io';
import '../models/property.dart';
import '../models/unit.dart';
import '../services/api_service.dart';

import '../models/tenant.dart';

class AddTenantScreen extends StatefulWidget {
  final Tenant? tenant;
  const AddTenantScreen({super.key, this.tenant});

  @override
  State<AddTenantScreen> createState() => _AddTenantScreenState();
}

class _AddTenantScreenState extends State<AddTenantScreen> {
  final _nameCtrl = TextEditingController();
  final _phoneCtrl = TextEditingController();
  Property? _selectedProperty;
  Unit? _selectedUnit;
  final _rentCtrl = TextEditingController();
  final _feeCtrl = TextEditingController();
  final _depositCtrl = TextEditingController();
  final _commenceCtrl = TextEditingController();
  final _terminateCtrl = TextEditingController();
  final _increaseCtrl = TextEditingController(text: '5.00');
  final _freqCtrl = TextEditingController(text: '1');

  List<Property> _properties = [];
  List<Unit> _units = [];
  bool _isLoadingProperties = true;
  bool _isLoadingUnits = false;
  File? _profileImage;
  File? _contractFile;
  bool _isSubmitting = false;

  @override
  void initState() {
    super.initState();
    _loadProperties();
    if (widget.tenant != null) {
      _nameCtrl.text = widget.tenant!.fullName;
      _phoneCtrl.text = widget.tenant!.phone;
      _rentCtrl.text = widget.tenant!.rentAmount.toString();
      _commenceCtrl.text = widget.tenant!.startDate ?? '';
    }
  }

  Future<void> _loadProperties() async {
    try {
      final properties = await ApiService().getProperties();
      if (mounted) {
        setState(() {
          _properties = properties;
          _isLoadingProperties = false;
          if (widget.tenant != null) {
            _selectedProperty = _properties.firstWhere(
              (p) => p.id == widget.tenant!.propertyId,
              orElse: () => _properties.first,
            );
            if (_selectedProperty != null) {
               _loadUnits(_selectedProperty!.id!);
            }
          }
        });
      }
    } catch (e) {
      if (mounted) {
        setState(() => _isLoadingProperties = false);
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Failed to load properties: $e')),
        );
      }
    }
  }

  Future<void> _loadUnits(int propertyId) async {
    setState(() => _isLoadingUnits = true);
    try {
      final allUnits = await ApiService().getUnits();
      if (mounted) {
        setState(() {
          _units = allUnits.where((u) => u.propertyId == propertyId).toList();
          _isLoadingUnits = false;
          if (widget.tenant != null) {
            try {
              _selectedUnit = _units.firstWhere((u) => u.id == widget.tenant!.unitId);
            } catch (_) {
              _selectedUnit = _units.isNotEmpty ? _units.first : null;
            }
          }
        });
      }
    } catch (e) {
      if (mounted) {
        setState(() => _isLoadingUnits = false);
      }
    }
  }

  Future<void> _pickImage(bool isProfile) async {
    final picker = ImagePicker();
    final pickedFile = await picker.pickImage(source: ImageSource.gallery);
    if (pickedFile != null) {
      setState(() {
        if (isProfile) {
          _profileImage = File(pickedFile.path);
        } else {
          _contractFile = File(pickedFile.path);
        }
      });
    }
  }

  Future<void> _submitOnboarding() async {
    if (_nameCtrl.text.isEmpty || _phoneCtrl.text.isEmpty || _selectedProperty == null || _rentCtrl.text.isEmpty || _commenceCtrl.text.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Please fill all required fields'), backgroundColor: Colors.red),
      );
      return;
    }

    setState(() => _isSubmitting = true);

    try {
      final tenantData = Tenant(
        id: widget.tenant?.id ?? 0,
        fullName: _nameCtrl.text,
        phone: _phoneCtrl.text,
        rentAmount: double.tryParse(_rentCtrl.text) ?? 0.0,
        depositAmount: double.tryParse(_depositCtrl.text) ?? 0.0,
        startDate: _commenceCtrl.text,
        propertyId: _selectedProperty!.id!,
        unitId: _selectedUnit?.id,
      );

      if (widget.tenant == null) {
        await ApiService().addTenant(tenantData, _contractFile, _profileImage);
      } else {
        await ApiService().updateTenant(widget.tenant!.id!, tenantData, _contractFile, _profileImage);
      }

      if (mounted) {
        Navigator.pop(context, true);
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Tenant ${widget.tenant == null ? 'onboarded' : 'updated'} successfully!'), 
            backgroundColor: const Color(0xFFE91E63)
          ),
        );
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Action failed: $e'), backgroundColor: Colors.red),
        );
      }
    } finally {
      if (mounted) setState(() => _isSubmitting = false);
    }
  }

  @override
  void dispose() {
    _nameCtrl.dispose();
    _phoneCtrl.dispose();
    _rentCtrl.dispose();
    _feeCtrl.dispose();
    _depositCtrl.dispose();
    _commenceCtrl.dispose();
    _terminateCtrl.dispose();
    _increaseCtrl.dispose();
    _freqCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF5F5F5),
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: Colors.black),
          onPressed: () => Navigator.pop(context),
        ),
        title: Text(
          widget.tenant == null ? 'Add New Tenant' : 'Edit Tenant',
          style: const TextStyle(
            color: Colors.black,
            fontSize: 18,
            fontWeight: FontWeight.bold,
          ),
        ),
        actions: [
          IconButton(
            icon: const Icon(Icons.close, color: Colors.black),
            onPressed: () => Navigator.pop(context),
          ),
        ],
      ),
      body: SingleChildScrollView(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Header
            Container(
              color: Colors.white,
              padding: const EdgeInsets.all(24),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  RichText(
                    text: TextSpan(
                      children: [
                        const TextSpan(
                          text: 'Onboard ',
                          style: TextStyle(
                            fontSize: 28,
                            fontWeight: FontWeight.bold,
                            color: Color(0xFF1A237E),
                          ),
                        ),
                        TextSpan(
                          text: widget.tenant == null ? 'New Tenant' : 'Tenant Details',
                          style: const TextStyle(
                            fontSize: 28,
                            fontWeight: FontWeight.bold,
                            color: Color(0xFFE91E63),
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    'Initialize lease contract and identity profile',
                    style: TextStyle(
                      fontSize: 14,
                      color: Colors.grey.shade600,
                    ),
                  ),
                ],
              ),
            ),

            const SizedBox(height: 24),

            // LEGAL IDENTITY Section
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 24),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Icon(Icons.person_outline, color: Colors.blue.shade300, size: 20),
                      const SizedBox(width: 8),
                      Text(
                        'LEGAL IDENTITY',
                        style: TextStyle(
                          fontSize: 12,
                          fontWeight: FontWeight.bold,
                          color: Colors.blue.shade300,
                          letterSpacing: 0.5,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 16),

                  _buildLabel('FULL LEGAL NAME *'),
                  const SizedBox(height: 8),
                  _buildTextField(_nameCtrl, 'e.g. Rajesh Hamal'),
                  const SizedBox(height: 16),

                  _buildLabel('CONTACT PHONE *'),
                  const SizedBox(height: 8),
                  _buildTextField(_phoneCtrl, '98XXXXXXXX', type: TextInputType.phone),
                  const SizedBox(height: 16),

                  _buildLabel('ASSIGNED PROPERTY *'),
                  const SizedBox(height: 8),
                  Container(
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(color: Colors.grey.shade200),
                    ),
                    child: _isLoadingProperties 
                        ? const LinearProgressIndicator()
                        : DropdownButtonFormField<Property>(
                      value: _selectedProperty,
                      hint: Text(
                        'Select from inventory',
                        style: TextStyle(color: Colors.grey.shade400, fontSize: 14),
                      ),
                      decoration: const InputDecoration(
                        border: InputBorder.none,
                        contentPadding: EdgeInsets.symmetric(horizontal: 16, vertical: 14),
                      ),
                      items: _properties.map((p) {
                        return DropdownMenuItem(
                          value: p,
                          child: Text(p.name, style: const TextStyle(fontSize: 14)),
                        );
                      }).toList(),
                      onChanged: (v) {
                        setState(() {
                          _selectedProperty = v;
                          _selectedUnit = null; // Reset unit
                          if (v != null) _loadUnits(v.id!);
                        });
                      },
                    ),
                  ),
                  const SizedBox(height: 16),

                  _buildLabel('UNIT / FLAT NO'),
                  const SizedBox(height: 8),
                  Container(
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(color: Colors.grey.shade200),
                    ),
                    child: _isLoadingUnits 
                        ? const LinearProgressIndicator()
                        : DropdownButtonFormField<Unit>(
                      value: _selectedUnit,
                      hint: Text(
                        'Select unit',
                        style: TextStyle(color: Colors.grey.shade400, fontSize: 14),
                      ),
                      decoration: const InputDecoration(
                        border: InputBorder.none,
                        contentPadding: EdgeInsets.symmetric(horizontal: 16, vertical: 14),
                      ),
                      items: _units.map((u) {
                        return DropdownMenuItem(
                          value: u,
                          child: Text(u.unitNumber, style: const TextStyle(fontSize: 14)),
                        );
                      }).toList(),
                      onChanged: (v) {
                        setState(() {
                          _selectedUnit = v;
                        });
                      },
                    ),
                  ),
                ],
              ),
            ),

            const SizedBox(height: 32),

            // FINANCIAL SETUP Section
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 24),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Icon(Icons.credit_card, color: Colors.green.shade300, size: 20),
                      const SizedBox(width: 8),
                      Text(
                        'FINANCIAL SETUP',
                        style: TextStyle(
                          fontSize: 12,
                          fontWeight: FontWeight.bold,
                          color: Colors.green.shade300,
                          letterSpacing: 0.5,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 16),

                  _buildLabel('MONTHLY RENT *'),
                  const SizedBox(height: 8),
                  _buildTextField(_rentCtrl, '0.00', type: TextInputType.number),
                  const SizedBox(height: 16),

                  _buildLabel('SERVICE FEE'),
                  const SizedBox(height: 8),
                  _buildTextField(_feeCtrl, '0.00', type: TextInputType.number),
                  const SizedBox(height: 16),

                  _buildLabel('DEPOSIT'),
                  const SizedBox(height: 8),
                  _buildTextField(_depositCtrl, '0.00', type: TextInputType.number),
                ],
              ),
            ),

            const SizedBox(height: 32),

            // LEASE PARAMETERS Section
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 24),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Icon(Icons.calendar_today, color: Colors.orange.shade300, size: 20),
                      const SizedBox(width: 8),
                      Text(
                        'LEASE PARAMETERS',
                        style: TextStyle(
                          fontSize: 12,
                          fontWeight: FontWeight.bold,
                          color: Colors.orange.shade300,
                          letterSpacing: 0.5,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 16),

                  _buildLabel('COMMENCEMENT *'),
                  const SizedBox(height: 8),
                  _buildDateField(_commenceCtrl),
                  const SizedBox(height: 16),

                  _buildLabel('TERMINATION DATE'),
                  const SizedBox(height: 8),
                  _buildDateField(_terminateCtrl),
                  const SizedBox(height: 16),

                  _buildLabel('YEARLY INCREASE (%)'),
                  const SizedBox(height: 8),
                  _buildTextField(_increaseCtrl, '5.00', type: TextInputType.number),
                  const SizedBox(height: 16),

                  _buildLabel('FREQUENCY (YEARS)'),
                  const SizedBox(height: 8),
                  _buildTextField(_freqCtrl, '1', type: TextInputType.number),
                  const SizedBox(height: 16),

                  Row(
                    children: [
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            _buildLabel('CONTRACT DEED'),
                            const SizedBox(height: 8),
                            GestureDetector(
                              onTap: () => _pickImage(false),
                              child: _buildUploadBox(
                                _contractFile != null ? 'FILE SELECTED' : 'SELECT DOCUMENT',
                                Icons.file_copy_outlined,
                                isSuccess: _contractFile != null,
                              ),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(width: 16),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            _buildLabel('PROFILE AVATAR'),
                            const SizedBox(height: 8),
                            GestureDetector(
                              onTap: () => _pickImage(true),
                              child: _buildUploadBox(
                                _profileImage != null ? 'IMAGE SELECTED' : 'SELECT IMAGE',
                                Icons.upload_outlined,
                                isSuccess: _profileImage != null,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),

            const SizedBox(height: 32),
          ],
        ),
      ),
      bottomNavigationBar: Container(
        padding: const EdgeInsets.all(24),
        decoration: BoxDecoration(
          color: Colors.white,
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.05),
              blurRadius: 10,
              offset: const Offset(0, -2),
            ),
          ],
        ),
        child: Row(
          children: [
            Expanded(
              child: TextButton(
                onPressed: () => Navigator.pop(context),
                style: TextButton.styleFrom(
                  padding: const EdgeInsets.symmetric(vertical: 16),
                ),
                child: Text(
                  'Discard',
                  style: TextStyle(
                    color: Colors.grey.shade600,
                    fontSize: 16,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              flex: 2,
              child: ElevatedButton(
                onPressed: _isSubmitting ? null : _submitOnboarding,
                style: ElevatedButton.styleFrom(
                  backgroundColor: const Color(0xFFE91E63),
                  padding: const EdgeInsets.symmetric(vertical: 16),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                  elevation: 0,
                ),
                child: _isSubmitting 
                    ? const SizedBox(height: 20, width: 20, child: CircularProgressIndicator(color: Colors.white, strokeWidth: 2))
                    : Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    const Icon(Icons.check_circle_outline, size: 20),
                    const SizedBox(width: 8),
                    Text(
                      widget.tenant == null ? 'AUTHORIZE ONBOARDING' : 'UPDATE TENANT',
                      style: const TextStyle(
                        fontSize: 13,
                        fontWeight: FontWeight.bold,
                        letterSpacing: 0.5,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildLabel(String text) {
    return Text(
      text,
      style: TextStyle(
        fontSize: 11,
        fontWeight: FontWeight.w600,
        color: Colors.grey.shade700,
        letterSpacing: 0.5,
      ),
    );
  }

  Widget _buildTextField(TextEditingController controller, String hint, {TextInputType? type}) {
    return TextField(
      controller: controller,
      keyboardType: type,
      decoration: InputDecoration(
        hintText: hint,
        hintStyle: TextStyle(color: Colors.grey.shade400),
        filled: true,
        fillColor: Colors.white,
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: BorderSide(color: Colors.grey.shade200),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: BorderSide(color: Colors.grey.shade200),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: const BorderSide(color: Color(0xFFE91E63)),
        ),
        contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
      ),
    );
  }

  Widget _buildDateField(TextEditingController controller) {
    return TextField(
      controller: controller,
      readOnly: true,
      decoration: InputDecoration(
        hintText: 'yyyy-mm-dd',
        hintStyle: TextStyle(color: Colors.grey.shade400),
        filled: true,
        fillColor: Colors.white,
        suffixIcon: const Icon(Icons.calendar_today, size: 18),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: BorderSide(color: Colors.grey.shade200),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: BorderSide(color: Colors.grey.shade200),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: const BorderSide(color: Color(0xFFE91E63)),
        ),
        contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
      ),
      onTap: () async {
        final date = await showDatePicker(
          context: context,
          initialDate: DateTime.now(),
          firstDate: DateTime(2000),
          lastDate: DateTime(2100),
        );
        if (date != null) {
          controller.text = '${date.year}-${date.month.toString().padLeft(2, '0')}-${date.day.toString().padLeft(2, '0')}';
        }
      },
    );
  }

  Widget _buildUploadBox(String label, IconData icon, {bool isSuccess = false}) {
    return Container(
      height: 120,
      decoration: BoxDecoration(
        color: isSuccess ? Colors.green.shade50 : Colors.white,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: isSuccess ? Colors.green.shade200 : Colors.grey.shade200, style: BorderStyle.solid),
      ),
      child: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(icon, color: isSuccess ? Colors.green.shade300 : Colors.blue.shade200, size: 32),
            const SizedBox(height: 8),
            Text(
              label,
              style: TextStyle(
                fontSize: 10,
                color: isSuccess ? Colors.green.shade600 : Colors.blue.shade200,
                fontWeight: FontWeight.w600,
              ),
              textAlign: TextAlign.center,
            ),
          ],
        ),
      ),
    );
  }
}