import 'package:flutter/material.dart';
import '../../models/compound.dart';

class CombinedPropertyDialog extends StatefulWidget {
  final Compound compound;
  final Function(Map<String, dynamic> property, bool goDirectToRooms) onPropertyCreated;

  const CombinedPropertyDialog({
    super.key,
    required this.compound,
    required this.onPropertyCreated,
  });

  @override
  State<CombinedPropertyDialog> createState() => _CombinedPropertyDialogState();
}

class _CombinedPropertyDialogState extends State<CombinedPropertyDialog> {
  final _formKey = GlobalKey<FormState>();
  final _propertyNameController = TextEditingController();
  
  String? _selectedBusinessType;
  String? _selectedPropertyType;
  List<Map<String, dynamic>> _availablePropertyTypes = [];
  
  final Map<String, List<Map<String, dynamic>>> _propertyTypesMap = {
    'long_stay': [
      {'type': 'Bachelor', 'description': 'Monthly rental'},
      {'type': 'Single Room', 'description': 'One bedroom'},
      {'type': 'Shared Room', 'description': 'Shared accommodation'},
      {'type': 'Apartment', 'description': 'Multi-room apartment'},
      {'type': 'House', 'description': 'Full house rental'},
    ],
    'short_stay': [
      {'type': 'Bachelor', 'description': 'Budget accommodation'},
      {'type': 'Lodge', 'description': 'Game/mountain lodges'},
      {'type': 'Guest House', 'description': 'B&Bs, family-run'},
      {'type': 'Flat', 'description': 'Short-term apartments'},
      {'type': 'Holiday Home', 'description': 'Villas for groups'},
    ],
    'dining': [
      {'type': 'Restaurant', 'description': 'Full dining'},
      {'type': 'Cafe', 'description': 'Coffee & light meals'},
      {'type': 'Bar', 'description': 'Beverages & entertainment'},
    ],
  };

  @override
  void dispose() {
    _propertyNameController.dispose();
    super.dispose();
  }

  void _updatePropertyTypes(String? businessType) {
    if (businessType != null) {
      setState(() {
        _availablePropertyTypes = _propertyTypesMap[businessType] ?? [];
        _selectedPropertyType = null;
      });
    }
  }

  String _getPropertyNameHint(String? propertyType) {
    switch (propertyType?.toLowerCase()) {
      case 'bachelor': return 'e.g., Student Lodge, City Bachelors';
      case 'lodge': return 'e.g., Mountain View Lodge';
      case 'guest house': return 'e.g., Rose Guest House';
      case 'holiday home': return 'e.g., Seaside Villa';
      default: return 'e.g., Your Property Name';
    }
  }

  void _createProperty({required bool goDirectToRooms}) {
    if (_formKey.currentState!.validate() && 
        _selectedBusinessType != null && 
        _selectedPropertyType != null) {
      
      final newProperty = {
        'id': DateTime.now().millisecondsSinceEpoch.toString(),
        'compoundId': widget.compound.id,
        'businessType': _selectedBusinessType!,
        'propertyType': _selectedPropertyType!,
        'propertyName': _propertyNameController.text.trim(),
        'rooms': <Map<String, dynamic>>[], 
      };
      
      Navigator.of(context).pop();
      widget.onPropertyCreated(newProperty, goDirectToRooms);
    }
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: const Text('Create New Property'),
      content: SizedBox(
        width: double.maxFinite,
        child: Form(
          key: _formKey,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              // Business Type Dropdown
              DropdownButtonFormField<String>(
                value: _selectedBusinessType,
                decoration: InputDecoration(
                  labelText: 'Business Type',
                  border: OutlineInputBorder(borderRadius: BorderRadius.circular(10)),
                  prefixIcon: Icon(_getBusinessIcon(_selectedBusinessType)),
                ),
                items: const [
                  DropdownMenuItem(value: 'long_stay', child: Text('Long Stay')),
                  DropdownMenuItem(value: 'short_stay', child: Text('Short Stay')),
                  DropdownMenuItem(value: 'dining', child: Text('Dining')),
                ],
                onChanged: (value) {
                  setState(() {
                    _selectedBusinessType = value;
                  });
                  _updatePropertyTypes(value);
                },
                validator: (value) => value == null ? 'Please select business type' : null,
              ),
              
              const SizedBox(height: 16),
              
              // Property Type Dropdown
              DropdownButtonFormField<String>(
                value: _selectedPropertyType,
                decoration: InputDecoration(
                  labelText: 'Property Type',
                  border: OutlineInputBorder(borderRadius: BorderRadius.circular(10)),
                ),
                items: _availablePropertyTypes.map<DropdownMenuItem<String>>((pt) => 
                  DropdownMenuItem<String>(
                    value: pt['type'] as String, 
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Text(pt['type'] as String, style: const TextStyle(fontWeight: FontWeight.w500)),
                        Text(pt['description'] as String, style: TextStyle(fontSize: 12, color: Colors.grey[600])),
                      ],
                    )
                  )
                ).toList(),
                onChanged: (value) {
                  setState(() {
                    _selectedPropertyType = value;
                  });
                },
                validator: (value) => value == null ? 'Please select property type' : null,
              ),
              
              const SizedBox(height: 16),
              
              // Property Name Field
              TextFormField(
                controller: _propertyNameController,
                decoration: InputDecoration(
                  labelText: 'Property Name',
                  hintText: _getPropertyNameHint(_selectedPropertyType),
                  border: OutlineInputBorder(borderRadius: BorderRadius.circular(10)),
                  prefixIcon: const Icon(Icons.business),
                ),
                validator: (value) => 
                  value?.isEmpty ?? true ? 'Please enter property name' : null,
              ),

              if (_selectedPropertyType != null) ...[
                const SizedBox(height: 8),
                Text(
                  'Give your ${_selectedPropertyType!.toLowerCase()} a unique name guests will recognize',
                  style: TextStyle(fontSize: 12, color: Colors.grey[600]),
                ),
              ],
            ],
          ),
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(context).pop(),
          child: const Text('Cancel'),
        ),
        ElevatedButton(
          onPressed: () => _createProperty(goDirectToRooms: false),
          style: ElevatedButton.styleFrom(
            backgroundColor: Colors.grey[600],
            foregroundColor: Colors.white,
          ),
          child: const Text('Create Only'),
        ),
        ElevatedButton(
          onPressed: () => _createProperty(goDirectToRooms: true),
          style: ElevatedButton.styleFrom(
            backgroundColor: const Color(0xFF4F6CAD),
            foregroundColor: Colors.white,
          ),
          child: const Text('Create & Add Rooms'),
        ),
      ],
    );
  }

  IconData _getBusinessIcon(String? businessType) {
    switch (businessType) {
      case 'long_stay': return Icons.hotel;
      case 'short_stay': return Icons.event;
      case 'dining': return Icons.restaurant;
      default: return Icons.business;
    }
  }
}