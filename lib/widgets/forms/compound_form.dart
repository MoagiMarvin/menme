import 'package:flutter/material.dart';
// Import your image picker widget if available
import '../common/image_picker_widget.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';
import 'package:geolocator/geolocator.dart';
import '../common/location_picker_dialog.dart';

class CompoundForm extends StatefulWidget {
  final void Function(Map<String, dynamic>) onSubmit;
  const CompoundForm({super.key, required this.onSubmit});

  @override
  State<CompoundForm> createState() => _CompoundFormState();
}

class _CompoundFormState extends State<CompoundForm> {
  final _formKey = GlobalKey<FormState>();
  String _name = '';
  String _street = '';
  String _city = '';
  String _suburb = '';
  String _province = '';
  final List<String> _tags = [];
  double? _latitude;
  double? _longitude;

  // Example options for dropdowns and chips
  final List<String> _provinceOptions = [
    'Eastern Cape',
    'Free State',
    'Gauteng',
    'KwaZulu-Natal',
    'Limpopo',
    'Mpumalanga',
    'Northern Cape',
    'North West',
    'Western Cape',
  ];
  
  final Map<String, List<String>> _citiesByProvince = {
    'Limpopo': ['Polokwane', 'Tzaneen', 'Thohoyandou', 'Mokopane', 'Makhado', 'Musina', 'Giyani', 'Phalaborwa', 'Hoedspruit', 'Bela-Bela'],
    'Gauteng': ['Johannesburg', 'Pretoria', 'Soweto', 'Sandton', 'Randburg', 'Roodepoort', 'Germiston', 'Benoni', 'Boksburg', 'Kempton Park'],
    'Western Cape': ['Cape Town', 'Stellenbosch', 'Paarl', 'George', 'Worcester', 'Oudtshoorn', 'Mossel Bay', 'Hermanus', 'Swellendam', 'Caledon'],
    'KwaZulu-Natal': ['Durban', 'Pietermaritzburg', 'Newcastle', 'Richards Bay', 'Ladysmith', 'Kokstad', 'Ulundi', 'Vryheid', 'Estcourt', 'Dundee'],
    'Eastern Cape': ['Port Elizabeth', 'East London', 'Uitenhage', 'King Williams Town', 'Mdantsane', 'Bhisho', 'Mthatha', 'Grahamstown', 'Queenstown', 'Butterworth'],
    'Free State': ['Bloemfontein', 'Welkom', 'Kroonstad', 'Bethlehem', 'Sasolburg', 'Phuthaditjhaba', 'Virginia', 'Heilbron', 'Parys', 'Bothaville'],
    'Mpumalanga': ['Nelspruit', 'Witbank', 'Middelburg', 'Secunda', 'Standerton', 'Piet Retief', 'Ermelo', 'Barberton', 'White River', 'Hazyview'],
    'North West': ['Rustenburg', 'Klerksdorp', 'Potchefstroom', 'Mahikeng', 'Brits', 'Vryburg', 'Lichtenburg', 'Zeerust', 'Schweizer-Reneke', 'Coligny'],
    'Northern Cape': ['Kimberley', 'Upington', 'Kuruman', 'De Aar', 'Springbok', 'Alexander Bay', 'Postmasburg', 'Carnarvon', 'Prieska', 'Calvinia'],
  };

  // Add a TextEditingController for tag input
  final TextEditingController _tagController = TextEditingController();

  // Add a TextEditingController for coordinates
  final TextEditingController _coordinatesController = TextEditingController();


  void _submit() {
    if (_formKey.currentState!.validate() &&
        _latitude != null &&
        _longitude != null &&
        _province.isNotEmpty &&
        _city.isNotEmpty &&
        _suburb.isNotEmpty) {
      if (_tags.length > 5) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('You can add up to 5 search tags only.')),
        );
        return;
      }
      widget.onSubmit({
        'name': _name,
        'street': _street,
        'city': _city,
        'suburb': _suburb,
        'province': _province,
        'tags': _tags,
        'latitude': _latitude,
        'longitude': _longitude,
      });
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Please complete all required fields.')),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    
    return Form(
      key: _formKey,
      child: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Header
            Text(
              'Create New Compound',
              style: theme.textTheme.headlineSmall?.copyWith(
                fontWeight: FontWeight.bold,
                color: theme.primaryColor,
              ),
            ),
            const SizedBox(height: 24),

            // Basic Information Card
            Card(
              elevation: 2,
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Basic Information',
                      style: theme.textTheme.titleMedium?.copyWith(
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    const SizedBox(height: 16),
                    TextFormField(
                      decoration: InputDecoration(
                        labelText: 'Compound Name',
                        prefixIcon: const Icon(Icons.business),
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(8),
                        ),
                      ),
                      validator: (value) => value == null || value.isEmpty ? 'Enter compound name' : null,
                      onChanged: (value) => _name = value,
                    ),
                    const SizedBox(height: 16),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 16),

            // Address Card
            Card(
              elevation: 2,
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Address',
                      style: theme.textTheme.titleMedium?.copyWith(
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    const SizedBox(height: 16),
                    DropdownButtonFormField<String>(
                      decoration: InputDecoration(
                        labelText: 'Province',
                        prefixIcon: const Icon(Icons.map),
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(8),
                        ),
                      ),
                      value: _province.isNotEmpty ? _province : null,
                      items: _provinceOptions.map((province) => DropdownMenuItem(
                        value: province,
                        child: Text(province),
                      )).toList(),
                      onChanged: (value) => setState(() {
                        _province = value ?? '';
                        _city = ''; // Reset city when province changes
                      }),
                      validator: (value) => value == null || value.isEmpty ? 'Select province' : null,
                    ),
                    const SizedBox(height: 16),
                    DropdownButtonFormField<String>(
                      decoration: InputDecoration(
                        labelText: 'City/Town',
                        prefixIcon: const Icon(Icons.location_city),
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(8),
                        ),
                      ),
                      value: _city.isNotEmpty ? _city : null,
                      items: _province.isNotEmpty 
                          ? _citiesByProvince[_province]?.map((city) => DropdownMenuItem(
                              value: city,
                              child: Text(city),
                            )).toList() ?? []
                          : [],
                      onChanged: _province.isEmpty 
                          ? null 
                          : (value) => setState(() => _city = value ?? ''),
                      validator: (value) => value == null || value.isEmpty ? 'Select city' : null,
                    ),
                    const SizedBox(height: 16),
                    TextFormField(
                      decoration: InputDecoration(
                        labelText: 'Suburb/Area',
                        prefixIcon: const Icon(Icons.place),
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(8),
                        ),
                        hintText: 'e.g. Bendor, Florapark, Lenyenye',
                      ),
                      validator: (value) => value == null || value.isEmpty ? 'Enter suburb/area' : null,
                      onChanged: (value) => _suburb = value,
                    ),
                    const SizedBox(height: 16),
                    TextFormField(
                      decoration: InputDecoration(
                        labelText: 'Street Address',
                        prefixIcon: const Icon(Icons.location_on),
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(8),
                        ),
                      ),
                      validator: (value) => value == null || value.isEmpty ? 'Enter street' : null,
                      onChanged: (value) => _street = value,
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 16),

            // Tags Card
            Card(
              elevation: 2,
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Search Tags',
                      style: theme.textTheme.titleMedium?.copyWith(
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    const SizedBox(height: 8),
                    Text(
                      'Add up to 5 tags (max 30 characters each)',
                      style: theme.textTheme.bodySmall?.copyWith(
                        color: Colors.grey[600],
                      ),
                    ),
                    const SizedBox(height: 12),
                    Wrap(
                      spacing: 8,
                      runSpacing: 4,
                      children: [
                        ..._tags.map((tag) => Chip(
                          label: Text(tag),
                          deleteIcon: const Icon(Icons.close, size: 18),
                          onDeleted: () {
                            setState(() {
                              _tags.remove(tag);
                            });
                          },
                        )),
                        if (_tags.length < 5)
                          SizedBox(
                            width: 140,
                            child: TextField(
                              controller: _tagController,
                              maxLength: 30,
                              decoration: InputDecoration(
                                hintText: 'Add tag',
                                counterText: '',
                                border: OutlineInputBorder(
                                  borderRadius: BorderRadius.circular(20),
                                ),
                                isDense: true,
                                contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                              ),
                              onSubmitted: (value) {
                                final tag = value.trim();
                                if (tag.isNotEmpty && tag.length <= 30 && !_tags.contains(tag)) {
                                  setState(() {
                                    _tags.add(tag);
                                    _tagController.clear();
                                  });
                                }
                              },
                            ),
                          ),
                      ],
                    ),
                    if (_tags.length >= 5)
                      Padding(
                        padding: const EdgeInsets.only(top: 8),
                        child: Text(
                          'Maximum 5 tags reached',
                          style: TextStyle(
                            color: Colors.orange[600],
                            fontSize: 12,
                          ),
                        ),
                      ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 16),

            // Location Card
            Card(
              elevation: 2,
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Location',
                      style: theme.textTheme.titleMedium?.copyWith(
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    const SizedBox(height: 8),
                    Text(
                      'Enter coordinates or pick location on map',
                      style: theme.textTheme.bodySmall?.copyWith(
                        color: Colors.grey[600],
                      ),
                    ),
                    const SizedBox(height: 12),
                    Row(
                      children: [
                        Expanded(
                          child: TextFormField(
                            controller: _coordinatesController,
                            decoration: InputDecoration(
                              hintText: 'e.g. -26.2041, 28.0473',
                              prefixIcon: const Icon(Icons.gps_fixed),
                              border: OutlineInputBorder(
                                borderRadius: BorderRadius.circular(8),
                              ),
                            ),
                            validator: (value) {
                              if (value == null || value.isEmpty) {
                                return 'Enter coordinates or pick on map';
                              }
                              final parts = value.split(',');
                              if (parts.length != 2) return 'Enter valid coordinates';
                              final lat = double.tryParse(parts[0].trim());
                              final lng = double.tryParse(parts[1].trim());
                              if (lat == null || lng == null) return 'Enter valid numbers';
                              return null;
                            },
                            onChanged: (value) {
                              final parts = value.split(',');
                              if (parts.length == 2) {
                                final lat = double.tryParse(parts[0].trim());
                                final lng = double.tryParse(parts[1].trim());
                                if (lat != null && lng != null) {
                                  setState(() {
                                    _latitude = lat;
                                    _longitude = lng;
                                  });
                                }
                              }
                            },
                          ),
                        ),
                        const SizedBox(width: 12),
                        ElevatedButton.icon(
                          onPressed: () async {
                            LatLng initial;
                            try {
                              final pos = await Geolocator.getCurrentPosition();
                              initial = LatLng(pos.latitude, pos.longitude);
                            } catch (_) {
                              initial = const LatLng(-26.2041, 28.0473);
                            }
                            final LatLng? picked = await showDialog<LatLng>(
                              context: context,
                              builder: (context) => LocationPickerDialog(
                                initialLocation: (_latitude != null && _longitude != null)
                                    ? LatLng(_latitude!, _longitude!)
                                    : initial,
                              ),
                            );
                            if (picked != null) {
                              setState(() {
                                _latitude = picked.latitude;
                                _longitude = picked.longitude;
                                _coordinatesController.text =
                                    '${picked.latitude.toStringAsFixed(6)}, ${picked.longitude.toStringAsFixed(6)}';
                              });
                            }
                          },
                          icon: const Icon(Icons.map, size: 18),
                          label: const Text('Map'),
                          style: ElevatedButton.styleFrom(
                            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                          ),
                        ),
                      ],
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
                onPressed: _submit,
                style: ElevatedButton.styleFrom(
                  backgroundColor: theme.primaryColor,
                  foregroundColor: Colors.white,
                  elevation: 2,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                ),
                child: const Text(
                  'Create Compound',
                  style: TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
            ),
            const SizedBox(height: 16),
          ],
        ),
      ),
    );
  }
}
