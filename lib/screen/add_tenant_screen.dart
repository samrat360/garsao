import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'dart:io';
import 'package:dio/dio.dart';
import '../models/property.dart';
import '../services/api_service.dart';
import 'package:http_parser/http_parser.dart';

class AddTenantScreen extends StatefulWidget {
  const AddTenantScreen({super.key});

  @override
  State<AddTenantScreen> createState() => _AddTenantScreenState();
}

class _AddTenantScreenState extends State<AddTenantScreen> {
  final _nameCtrl = TextEditingController();
  final _phoneCtrl = TextEditingController();
  Property? _selectedProperty;
  final _unitCtrl = TextEditingController();
  final _rentCtrl = TextEditingController();
  final _feeCtrl = TextEditingController();
  final _depositCtrl = TextEditingController();
  final _commenceCtrl = TextEditingController();
  final _terminateCtrl = TextEditingController();
  final _increaseCtrl = TextEditingController(text: '5.00');
  final _freqCtrl = TextEditingController(text: '1');

  List<Property> _properties = [];
  bool _isLoadingProperties = true;
  File? _profileImage;
  File? _contractFile;
  bool _isSubmitting = false;

  @override
  void initState() {
    super.initState();
    _loadProperties();
  }

  Future<void> _loadProperties() async {
    try {
      final response = await ApiService().dio.get('/landlord/properties');
      final List data = response.data;
      if (mounted) {
        setState(() {
          _properties = data.map((json) => Property.fromJson(json)).toList();
          _isLoadingProperties = false;
        });
      }
    } catch (e) {
      if (mounted) {
        setState(() {
          _isLoadingProperties = false;
        });
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Failed to load properties: $e')),
        );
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
      final formData = FormData.fromMap({
        'full_name': _nameCtrl.text,
        'phone': _phoneCtrl.text,
        'rent_amount': double.tryParse(_rentCtrl.text) ?? 0.0,
        'start_date': _commenceCtrl.text, // Format YYYY-MM-DD
        'property_id': _selectedProperty!.id,
      });

      if (_profileImage != null) {
        formData.files.add(MapEntry(
          'profile_photo',
          await MultipartFile.fromFile(
            _profileImage!.path,
            filename: 'profile.jpg',
            contentType: MediaType('image', 'jpeg'),
          ),
        ));
      }

      if (_contractFile != null) {
        formData.files.add(MapEntry(
          'contract_file',
          await MultipartFile.fromFile(
            _contractFile!.path,
            filename: 'contract.pdf', // Or actual extension
            contentType: MediaType('application', 'pdf'),
          ),
        ));
      }

      await ApiService().dio.post('/landlord/tenants', data: formData);

      if (mounted) {
        Navigator.pop(context);
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Tenant onboarded successfully!'), backgroundColor: Color(0xFFE91E63)),
        );
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Onboarding failed: $e'), backgroundColor: Colors.red),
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
    _unitCtrl.dispose();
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
        title: const Text(
          'Add New Tenant',
          style: TextStyle(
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
                    text: const TextSpan(
                      children: [
                        TextSpan(
                          text: 'Onboard ',
                          style: TextStyle(
                            fontSize: 28,
                            fontWeight: FontWeight.bold,
                            color: Color(0xFF1A237E),
                          ),
                        ),
                        TextSpan(
                          text: 'New Tenant',
                          style: TextStyle(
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
                      initialValue: _selectedProperty,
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
                        });
                      },
                    ),
                  ),
                  const SizedBox(height: 16),

                  _buildLabel('UNIT / FLAT NO'),
                  const SizedBox(height: 8),
                  _buildTextField(_unitCtrl, 'e.g. 101, 3B'),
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
                    : const Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Icon(Icons.check_circle_outline, size: 20),
                    SizedBox(width: 8),
                    Text(
                      'AUTHORIZE ONBOARDING',
                      style: TextStyle(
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