
import 'package:flutter/material.dart';
import '../models/unit.dart';
import '../models/property.dart';
import '../services/api_service.dart';

class UnitsScreen extends StatefulWidget {
  final Property property;

  const UnitsScreen({super.key, required this.property});

  @override
  State<UnitsScreen> createState() => _UnitsScreenState();
}

class _UnitsScreenState extends State<UnitsScreen> {
  List<Unit> _units = [];
  bool _isLoading = true;
  String _error = '';


  @override
  void initState() {
    super.initState();
    _loadUnits();
  }

  Future<void> _loadUnits() async {
    setState(() {
      _isLoading = true;
      _error = '';
    });
    try {
      final propertyId = widget.property.id;
      if (propertyId == null) {
         setState(() {
          _error = 'Property ID is null';
          _isLoading = false;
        });
        return;
      }
      final allUnits = await ApiService().getUnits();
      if (mounted) {
        setState(() {
          _units = allUnits.where((u) => u.propertyId == propertyId).toList();
          _isLoading = false;
        });
      }
    } catch (e) {
      if (mounted) {
        setState(() {
          _error = 'Failed to load units: $e';
          _isLoading = false;
        });
      }
    }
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
          'Units: ${widget.property.name}',
          style: const TextStyle(color: Colors.black, fontWeight: FontWeight.bold),
        ),
        actions: [
          IconButton(
            icon: const Icon(Icons.add, color: Color(0xFFE91E63)),
            onPressed: () => _showUnitDialog(),
          ),
        ],
      ),
      body: RefreshIndicator(
        onRefresh: _loadUnits,
        child: _isLoading
            ? const Center(child: CircularProgressIndicator())
            : _error.isNotEmpty
                ? Center(child: Text(_error))
                : _units.isEmpty
                    ? _buildEmptyState()
                    : ListView.builder(
                        padding: const EdgeInsets.all(16),
                        itemCount: _units.length,
                        itemBuilder: (context, index) {
                          return _buildUnitCard(_units[index]);
                        },
                      ),
      ),
    );
  }

  Widget _buildEmptyState() {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          const Icon(Icons.door_front_door_outlined, size: 64, color: Colors.grey),
          const SizedBox(height: 16),
          const Text('No units found for this property', style: TextStyle(color: Colors.grey)),
          const SizedBox(height: 24),
          ElevatedButton(
            onPressed: () => _showUnitDialog(),
            style: ElevatedButton.styleFrom(backgroundColor: const Color(0xFFE91E63)),
            child: const Text('Add First Unit', style: TextStyle(color: Colors.white)),
          ),
        ],
      ),
    );
  }

  Widget _buildUnitCard(Unit unit) {
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.05),
            blurRadius: 5,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Unit ${unit.unitNumber}',
                  style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
                ),
                Text(
                  unit.type ?? 'N/A',
                  style: TextStyle(fontSize: 12, color: Colors.grey.shade600),
                ),
              ],
            )
          ),
          Row(
            children: [
              IconButton(
                icon: const Icon(Icons.edit_outlined, color: Colors.blue, size: 20),
                onPressed: () => _showUnitDialog(unit: unit),
              ),
              IconButton(
                icon: const Icon(Icons.delete_outline, color: Colors.red, size: 20),
                onPressed: () => _confirmDelete(unit),
              ),
            ],
          ),
        ],
      ),
    );
  }

  void _showUnitDialog({Unit? unit}) {
    final TextEditingController numberCtrl = TextEditingController(text: unit?.unitNumber);
    final TextEditingController floorCtrl = TextEditingController(text: unit?.floor?.toString() ?? '1');
    final TextEditingController bedroomsCtrl = TextEditingController(text: unit?.bedrooms?.toString() ?? '1');
    final TextEditingController bathroomsCtrl = TextEditingController(text: unit?.bathrooms?.toString() ?? '1');
    final TextEditingController kitchensCtrl = TextEditingController(text: unit?.kitchens?.toString() ?? '1');
    final TextEditingController hallsCtrl = TextEditingController(text: unit?.halls?.toString() ?? '0');
    final TextEditingController typeCtrl = TextEditingController(text: unit?.type ?? 'Apartment');
    bool isSaving = false;

    showDialog(
      context: context,
      builder: (context) => StatefulBuilder(
        builder: (context, setDialogState) => AlertDialog(
          title: Text(unit == null ? 'Add Unit' : 'Edit Unit'),
          content: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                TextField(
                  controller: numberCtrl,
                  decoration: const InputDecoration(labelText: 'Unit Number / Name *'),
                ),
                const SizedBox(height: 12),
                Row(
                  children: [
                    Expanded(
                      child: TextField(
                        controller: floorCtrl,
                        keyboardType: TextInputType.number,
                        decoration: const InputDecoration(labelText: 'Floor'),
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: TextField(
                        controller: bedroomsCtrl,
                        keyboardType: TextInputType.number,
                        decoration: const InputDecoration(labelText: 'Bedrooms'),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 12),
                Row(
                  children: [
                    Expanded(
                      child: TextField(
                        controller: bathroomsCtrl,
                        keyboardType: TextInputType.number,
                        decoration: const InputDecoration(labelText: 'Bathrooms'),
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: TextField(
                        controller: kitchensCtrl,
                        keyboardType: TextInputType.number,
                        decoration: const InputDecoration(labelText: 'Kitchens'),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 12),
                TextField(
                  controller: hallsCtrl,
                  keyboardType: TextInputType.number,
                  decoration: const InputDecoration(labelText: 'Halls'),
                ),
                const SizedBox(height: 12),
                TextField(
                  controller: typeCtrl,
                  decoration: const InputDecoration(labelText: 'Unit Type (e.g. 2BHK)'),
                ),
              ],
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: const Text('Cancel'),
            ),
            ElevatedButton(
              onPressed: isSaving ? null : () async {
                if (numberCtrl.text.isEmpty) return;
                
                setDialogState(() => isSaving = true);
                try {
                  final propertyId = widget.property.id!;
                  final newUnit = Unit(
                    id: unit?.id ?? 0,
                    propertyId: propertyId,
                    unitNumber: numberCtrl.text,
                    floor: int.tryParse(floorCtrl.text),
                    bedrooms: int.tryParse(bedroomsCtrl.text),
                    bathrooms: int.tryParse(bathroomsCtrl.text),
                    kitchens: int.tryParse(kitchensCtrl.text),
                    halls: int.tryParse(hallsCtrl.text),
                    type: typeCtrl.text,
                  );

                  if (unit == null) {
                    await ApiService().addUnit(newUnit);
                  } else {
                    await ApiService().updateUnit(unit.id!, newUnit);
                  }

                  if (context.mounted) {
                    Navigator.pop(context);
                    _loadUnits();
                    ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(content: Text('Unit ${unit == null ? 'added' : 'updated'} successfully')),
                    );
                  }
                } catch (e) {
                  if (context.mounted) {
                    ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(content: Text('Error: $e'), backgroundColor: Colors.red),
                    );
                  }
                } finally {
                  setDialogState(() => isSaving = false);
                }
              },
              style: ElevatedButton.styleFrom(backgroundColor: const Color(0xFFE91E63)),
              child: isSaving 
                  ? const SizedBox(height: 20, width: 20, child: CircularProgressIndicator(color: Colors.white, strokeWidth: 2))
                  : const Text('Save', style: TextStyle(color: Colors.white)),
            ),
          ],
        ),
      ),
    );
  }

  void _confirmDelete(Unit unit) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Delete Unit'),
        content: Text('Are you sure you want to delete unit ${unit.unitNumber}?'),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context), child: const Text('Cancel')),
          TextButton(
            onPressed: () async {
              try {
                await ApiService().deleteUnit(unit.id!);
                if (context.mounted) {
                  Navigator.pop(context);
                  _loadUnits();
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(content: Text('Unit deleted successfully')),
                  );
                }
              } catch (e) {
                if (context.mounted) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(content: Text('Error: $e'), backgroundColor: Colors.red),
                  );
                }
              }
            },
            child: const Text('Delete', style: TextStyle(color: Colors.red)),
          ),
        ],
      ),
    );
  }
}
