import 'package:flutter/material.dart';
import '../common/form_fields.dart';
import '../common/image_picker_widget.dart';
import 'dart:io';
import 'package:image_picker/image_picker.dart';

class RoomForm extends StatefulWidget {
  final Function(Map<String, dynamic>) onSubmit;
  final Map<String, dynamic>? initialData;
  final String propertyType;
  final String compoundId;

  const RoomForm({
    super.key,
    required this.onSubmit,
    required this.propertyType,
    required this.compoundId,
    this.initialData,
  });

  @override
  State<RoomForm> createState() => _RoomFormState();
}

class _RoomFormState extends State<RoomForm> {
  final GlobalKey<FormState> formKey = GlobalKey<FormState>();
  final TextEditingController titleController = TextEditingController();
  final TextEditingController descriptionController = TextEditingController();
  final TextEditingController priceController = TextEditingController();
  final TextEditingController quantityController = TextEditingController();
  final TextEditingController availableController = TextEditingController();
  // Common house rules
  final List<Map<String, dynamic>> commonRules = [
    {'rule': 'No smoking indoors', 'selected': false},
    {'rule': 'No pets allowed', 'selected': false},
    {'rule': 'Quiet hours: 10PM - 7AM', 'selected': false},
    {'rule': 'No visitors after 10PM', 'selected': false},
    {'rule': 'Keep common areas clean', 'selected': false},
    {'rule': 'Report damages immediately', 'selected': false},
    {'rule': 'No parties/loud music', 'selected': false},
    {'rule': 'Remove shoes indoors', 'selected': false},
    {'rule': 'No overnight guests', 'selected': false},
    {'rule': 'Kitchen cleaning required', 'selected': false},
  ];
  
  List<String> customRules = [];
  final TextEditingController customRuleController = TextEditingController();
  
  List<dynamic> selectedImages = [];
  final int maxImages = 8;
  
  // Room-specific amenities
  final List<Map<String, dynamic>> roomAmenities = [
    {'name': 'Private Bathroom', 'icon': Icons.bathtub, 'selected': false},
    {'name': 'Shared Bathroom', 'icon': Icons.bathtub_outlined, 'selected': false},
    {'name': 'Kitchenette', 'icon': Icons.kitchen, 'selected': false},
    {'name': 'Air Conditioning', 'icon': Icons.ac_unit, 'selected': false},
    {'name': 'Heating', 'icon': Icons.thermostat, 'selected': false},
    {'name': 'WiFi', 'icon': Icons.wifi, 'selected': false},
    {'name': 'Desk', 'icon': Icons.desk, 'selected': false},
    {'name': 'Wardrobe', 'icon': Icons.checkroom, 'selected': false},
    {'name': 'Balcony', 'icon': Icons.balcony, 'selected': false},
    {'name': 'TV', 'icon': Icons.tv, 'selected': false},
    {'name': 'Microwave', 'icon': Icons.microwave, 'selected': false},
    {'name': 'Mini Fridge', 'icon': Icons.kitchen, 'selected': false},
    {'name': 'Safe', 'icon': Icons.security, 'selected': false},
  ];
  

  @override
  void initState() {
    super.initState();
    
    // Initialize form with existing data if available
    if (widget.initialData != null) {
      final data = widget.initialData!;
      titleController.text = data['title'] ?? '';
      descriptionController.text = data['description'] ?? '';
      priceController.text = data['price'] ?? '';
      quantityController.text = data['quantity']?.toString() ?? '';
      availableController.text = data['available']?.toString() ?? '';
      
      if (data['rules'] != null && data['rules'] is List) {
        final selectedRulesList = data['rules'] as List;
        for (var rule in commonRules) {
          if (selectedRulesList.contains(rule['rule'])) {
            rule['selected'] = true;
          }
        }
        // Load custom rules
        customRules = selectedRulesList
            .where((rule) => !commonRules.any((common) => common['rule'] == rule))
            .cast<String>()
            .toList();
      }
      
      if (data['images'] != null && data['images'] is List) {
        selectedImages = List<dynamic>.from(data['images']);
      }
      
      if (data['amenities'] != null && data['amenities'] is List) {
        final selectedAmenitiesList = data['amenities'] as List;
        for (var amenity in roomAmenities) {
          if (selectedAmenitiesList.contains(amenity['name'])) {
            amenity['selected'] = true;
          }
        }
      }
    } else {
      // Set default quantity and available
      quantityController.text = '1';
      availableController.text = '1';
    }
  }

  @override
  void dispose() {
    titleController.dispose();
    descriptionController.dispose();
    priceController.dispose();
    quantityController.dispose();
    availableController.dispose();
    customRuleController.dispose();
    super.dispose();
  }

  void addCustomRule() {
    final rule = customRuleController.text.trim();
    if (rule.isNotEmpty && !customRules.contains(rule)) {
      setState(() {
        customRules.add(rule);
        customRuleController.clear();
      });
    }
  }

  void removeCustomRule(int index) {
    setState(() {
      customRules.removeAt(index);
    });
  }

  void submitForm() {
    if (formKey.currentState!.validate()) {
      // Validate quantity and available
      final quantity = int.tryParse(quantityController.text) ?? 0;
      final available = int.tryParse(availableController.text) ?? 0;
      
      if (quantity <= 0) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Quantity must be greater than 0'),
            backgroundColor: Colors.red,
          ),
        );
        return;
      }
      
      if (available > quantity) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Available rooms cannot exceed total quantity'),
            backgroundColor: Colors.red,
          ),
        );
        return;
      }
      
      
      // Get selected amenities
      List<String> selectedAmenitiesList = roomAmenities
          .where((amenity) => amenity['selected'] as bool)
          .map((amenity) => amenity['name'] as String)
          .toList();
      
      final Map<String, dynamic> formData = {
        'title': titleController.text,
        'description': descriptionController.text,
        'price': priceController.text,
        'quantity': quantity,
        'available': available,
        'amenities': selectedAmenitiesList,
        'images': selectedImages,
        'rules': [
          ...commonRules
              .where((rule) => rule['selected'] as bool)
              .map((rule) => rule['rule'] as String),
          ...customRules,
        ],
        'propertyType': widget.propertyType,
        'compoundId': widget.compoundId,
        'venueType': 'room',
      };
      
      widget.onSubmit(formData);
    }
  }

  @override
  Widget build(BuildContext context) {
    final isEditing = widget.initialData != null;
    final theme = Theme.of(context);
    
    return Form(
      key: formKey,
      child: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Room Details Card
            Card(
              elevation: 2,
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Room Details',
                      style: theme.textTheme.titleMedium?.copyWith(
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    const SizedBox(height: 16),
                    TextFormField(
                      controller: titleController,
                      decoration: InputDecoration(
                        labelText: 'Room Name',
                        prefixIcon: const Icon(Icons.bed),
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(8),
                        ),
                        hintText: 'e.g., Standard Bachelor, Premium Single',
                      ),
                      validator: (value) {
                        if (value == null || value.isEmpty) {
                          return 'Please enter a room name';
                        }
                        return null;
                      },
                    ),
                    const SizedBox(height: 16),
                    TextFormField(
                      controller: descriptionController,
                      decoration: InputDecoration(
                        labelText: 'Room Description',
                        prefixIcon: const Icon(Icons.description),
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(8),
                        ),
                        hintText: 'Describe the room features, size, furnishing, etc.',
                      ),
                      maxLines: 3,
                      validator: (value) {
                        if (value == null || value.isEmpty) {
                          return 'Please enter a room description';
                        }
                        return null;
                      },
                    ),
                    const SizedBox(height: 16),
                    TextFormField(
                      controller: priceController,
                      decoration: InputDecoration(
                        labelText: 'Price (R)',
                        prefixIcon: const Icon(Icons.attach_money),
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(8),
                        ),
                        hintText: 'e.g., 3000',
                        prefixText: 'R ',
                      ),
                      keyboardType: TextInputType.number,
                      validator: (value) {
                        if (value == null || value.isEmpty) {
                          return 'Please enter the price';
                        }
                        if (double.tryParse(value) == null) {
                          return 'Please enter a valid price';
                        }
                        return null;
                      },
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 16),

            // Availability Card
            Card(
              elevation: 2,
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Availability',
                      style: theme.textTheme.titleMedium?.copyWith(
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    const SizedBox(height: 8),
                    Text(
                      'Manage room quantity and availability',
                      style: theme.textTheme.bodySmall?.copyWith(
                        color: Colors.grey[600],
                      ),
                    ),
                    const SizedBox(height: 16),
                    Row(
                      children: [
                        Expanded(
                          child: TextFormField(
                            controller: quantityController,
                            decoration: InputDecoration(
                              labelText: 'Total Quantity',
                              prefixIcon: const Icon(Icons.inventory),
                              border: OutlineInputBorder(
                                borderRadius: BorderRadius.circular(8),
                              ),
                              hintText: 'e.g., 10',
                              suffixText: 'rooms',
                            ),
                            keyboardType: TextInputType.number,
                            validator: (value) {
                              if (value == null || value.isEmpty) {
                                return 'Required';
                              }
                              final num = int.tryParse(value);
                              if (num == null || num <= 0) {
                                return 'Must be > 0';
                              }
                              return null;
                            },
                          ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: TextFormField(
                            controller: availableController,
                            decoration: InputDecoration(
                              labelText: 'Available',
                              prefixIcon: const Icon(Icons.check_circle),
                              border: OutlineInputBorder(
                                borderRadius: BorderRadius.circular(8),
                              ),
                              hintText: 'e.g., 8',
                              suffixText: 'rooms',
                            ),
                            keyboardType: TextInputType.number,
                            validator: (value) {
                              if (value == null || value.isEmpty) {
                                return 'Required';
                              }
                              final available = int.tryParse(value);
                              final quantity = int.tryParse(quantityController.text);
                              if (available == null || available < 0) {
                                return 'Must be ≥ 0';
                              }
                              if (quantity != null && available > quantity) {
                                return 'Cannot exceed quantity';
                              }
                              return null;
                            },
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 16),

            // Amenities Card
            Card(
              elevation: 2,
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Room Amenities',
                      style: theme.textTheme.titleMedium?.copyWith(
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    const SizedBox(height: 8),
                    Text(
                      'Select amenities available in this room type',
                      style: theme.textTheme.bodySmall?.copyWith(
                        color: Colors.grey[600],
                      ),
                    ),
                    const SizedBox(height: 12),
                    Wrap(
                      spacing: 8,
                      runSpacing: 4,
                      children: roomAmenities.map((amenity) {
                        final selected = amenity['selected'] as bool;
                        return FilterChip(
                          label: Text(amenity['name']),
                          selected: selected,
                          selectedColor: theme.primaryColor.withOpacity(0.2),
                          checkmarkColor: theme.primaryColor,
                          onSelected: (isSelected) {
                            setState(() {
                              amenity['selected'] = isSelected;
                            });
                          },
                        );
                      }).toList(),
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 16),

            // Rules Card
            Card(
              elevation: 2,
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Rules',
                      style: theme.textTheme.titleMedium?.copyWith(
                        fontWeight: FontWeight.w600,
                        color: Colors.black,
                      ),
                    ),
                    const SizedBox(height: 12),
                    // Common rules as filter chips
                    Wrap(
                      spacing: 8,
                      runSpacing: 4,
                      children: commonRules.map((rule) {
                        final selected = rule['selected'] as bool;
                        return FilterChip(
                          label: Text(rule['rule']),
                          selected: selected,
                          selectedColor: theme.primaryColor.withOpacity(0.2),
                          checkmarkColor: theme.primaryColor,
                          onSelected: (isSelected) {
                            setState(() {
                              rule['selected'] = isSelected;
                            });
                          },
                        );
                      }).toList(),
                    ),
                    const SizedBox(height: 16),
                    // Add custom rule section
                    Row(
                      children: [
                        Expanded(
                          child: TextField(
                            controller: customRuleController,
                            decoration: InputDecoration(
                              hintText: 'Add custom rule',
                              border: OutlineInputBorder(
                                borderRadius: BorderRadius.circular(8),
                              ),
                              contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                              isDense: true,
                            ),
                            onSubmitted: (_) => addCustomRule(),
                          ),
                        ),
                        const SizedBox(width: 8),
                        IconButton(
                          onPressed: addCustomRule,
                          icon: Icon(
                            Icons.add_circle,
                            color: theme.primaryColor,
                          ),
                          tooltip: 'Add Rule',
                        ),
                      ],
                    ),
                    // Display custom rules as chips
                    if (customRules.isNotEmpty) ...[
                      const SizedBox(height: 12),
                      Wrap(
                        spacing: 8,
                        runSpacing: 4,
                        children: customRules.asMap().entries.map((entry) {
                          final index = entry.key;
                          final rule = entry.value;
                          return Chip(
                            label: Text(rule),
                            deleteIcon: const Icon(Icons.close, size: 18),
                            onDeleted: () => removeCustomRule(index),
                            backgroundColor: Colors.grey[100],
                          );
                        }).toList(),
                      ),
                    ],
                  ],
                ),
              ),
            ),
            const SizedBox(height: 16),

            // Images Card
            Card(
              elevation: 2,
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Room Images',
                      style: theme.textTheme.titleMedium?.copyWith(
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    const SizedBox(height: 8),
                    Text(
                      'Add up to $maxImages images of this room type',
                      style: theme.textTheme.bodySmall?.copyWith(
                        color: Colors.grey[600],
                      ),
                    ),
                    const SizedBox(height: 12),
                    ImagePickerWidget(
                      selectedImages: selectedImages,
                      maxImages: maxImages,
                      onImagesSelected: (imgs) {
                        setState(() {
                          selectedImages = imgs.map((img) {
                            if (img is String) return img;
                            if (img is XFile) return img.path;
                            if (img is File) return img.path;
                            return img.toString();
                          }).toList();
                        });
                      },
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 32),

            // Submit Button
            SizedBox(
              width: double.infinity,
              height: 50,
              child: ElevatedButton(
                onPressed: submitForm,
                style: ElevatedButton.styleFrom(
                  backgroundColor: theme.primaryColor,
                  foregroundColor: Colors.white,
                  elevation: 2,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                ),
                child: Text(
                  isEditing ? 'Update Room' : 'Add Room',
                  style: const TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
            ),
            
            // Add some bottom padding for better scrolling
            const SizedBox(height: 40),
          ],
        ),
      ),
    );
  }
}