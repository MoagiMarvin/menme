import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import '../../models/compound.dart';
import '../../models/booking.dart';
import '../../widgets/forms/compound_property_form.dart';
import '../../widgets/forms/room_form.dart';
import '../../widgets/forms/short_stay_room_form.dart';
import '../../widgets/booking/simple_booking_widget.dart';
import '../../widgets/booking/booking_confirmation_dialog.dart';
import '../../widgets/dialogs/combined_property_dialog.dart';

class CompoundViewScreen extends StatefulWidget {
  final Compound compound;
  final Function(Map<String, dynamic>) onAddProperty;

  const CompoundViewScreen({
    super.key,
    required this.compound,
    required this.onAddProperty,
  });

  @override
  State<CompoundViewScreen> createState() => _CompoundViewScreenState();
}

class _CompoundViewScreenState extends State<CompoundViewScreen> {
  List<Map<String, dynamic>> _properties = [];
  List<Booking> _bookings = [];
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _loadProperties();
  }
  
  Future<void> _loadProperties() async {
    try {
      final supabase = Supabase.instance.client;
      final userId = supabase.auth.currentUser?.id;
      
      if (userId == null) {
        throw Exception('User not logged in');
      }
      
      // Load properties for this compound
      final response = await supabase
          .from('properties')
          .select('*, rooms(*)')
          .eq('compound_id', widget.compound.id)
          .eq('owner_id', userId);
      
      setState(() {
        if (response != null && response is List) {
          _properties = (response as List).map((item) {
            // Ensure all required fields are present and not null
            return {
              'id': item['id']?.toString() ?? '',
              'compound_id': item['compound_id']?.toString() ?? widget.compound.id,
              'owner_id': item['owner_id']?.toString() ?? '',
              'business_type': item['business_type']?.toString() ?? 'long_stay',
              'property_type': item['property_type']?.toString() ?? 'Property',
              'property_name': item['property_name']?.toString() ?? 'Unnamed Property',
              'status': item['status']?.toString() ?? 'active',
              'rooms': item['rooms'] ?? [],
            };
          }).toList();
        } else {
          _properties = [];
        }
        _isLoading = false;
      });
      
    } catch (e) {
      setState(() {
        _isLoading = false;
      });
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Error loading properties: ${e.toString()}'),
            backgroundColor: Colors.red,
          ),
        );
      }
    }
  }

  void _showAddPropertyDialog() {
    showDialog(
      context: context,
      builder: (context) => CombinedPropertyDialog(
        compound: widget.compound,
        onPropertyCreated: (property, goDirectToRooms) {
          setState(() {
            _properties.add(property);
          });
          widget.onAddProperty(property);
          
          if (goDirectToRooms) {
            // Auto-navigate to property frame
            _navigateToPropertyFrame(property);
          }
          
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text('${property['property_name']} created! ${goDirectToRooms ? 'Adding rooms...' : ''}'),
              backgroundColor: Colors.green,
            ),
          );
        },
      ),
    );
  }

  void _showPropertyTypeDialog(String businessType) {
    List<Map<String, dynamic>> propertyTypes = [];
    
    if (businessType == 'long_stay') {
      propertyTypes = [
        {'type': 'Bachelor', 'description': 'Monthly rental - Single room with private bathroom'},
        {'type': 'Single Room', 'description': 'Monthly rental - One bedroom with shared facilities'},
        {'type': 'Apartment', 'description': 'Monthly rental - Multi-room apartment unit'},
        {'type': 'House', 'description': 'Monthly rental - Full house rental'},
      ];
    } else if (businessType == 'short_stay') {
      propertyTypes = [
        {'type': 'Bachelor', 'description': 'Budget accommodation - Back rooms for exploring on a budget'},
        {'type': 'Lodge', 'description': 'Game lodges, mountain lodges, bush accommodation'},
        {'type': 'Guest House', 'description': 'B&Bs, family-run accommodation, breakfast included'},
        {'type': 'Flat', 'description': 'Short-term apartment rentals in the city'},
        {'type': 'Holiday Home', 'description': 'Villas and houses for group/family holidays'},
      ];
    } else if (businessType == 'dining') {
      propertyTypes = [
        {'type': 'Restaurant', 'description': 'Full dining establishment'},
        {'type': 'Cafe', 'description': 'Coffee shop and light meals'},
        {'type': 'Bar', 'description': 'Beverage and entertainment venue'},
        {'type': 'Fast Food', 'description': 'Quick service restaurant'},
        {'type': 'Catering', 'description': 'Catering service business'},
      ];
    }

    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Text('Select ${(businessType ?? '').replaceAll('_', ' ').toUpperCase()} Type'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: propertyTypes.map((propertyType) => ListTile(
            title: Text(propertyType['type']),
            subtitle: Text(propertyType['description']),
            onTap: () {
              Navigator.pop(context);
              _showPropertyNameDialog(businessType, propertyType['type']);
            },
          )).toList(),
        ),
      ),
    );
  }

  void _showPropertyNameDialog(String businessType, String propertyType) {
    final TextEditingController nameController = TextEditingController();
    
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Text('Enter ${propertyType} Name'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              'Give your ${(propertyType ?? '').toLowerCase()} a unique name that guests will recognize.',
              style: const TextStyle(fontSize: 14, color: Colors.grey),
            ),
            const SizedBox(height: 16),
            TextField(
              controller: nameController,
              decoration: InputDecoration(
                labelText: '${propertyType} Name',
                hintText: _getPropertyNameHint(propertyType),
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(10),
                ),
              ),
              autofocus: true,
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            onPressed: () async {
              if (nameController.text.trim().isNotEmpty) {
                Navigator.pop(context);
                await _createPropertyFrame(businessType, propertyType, nameController.text.trim());
              }
            },
            style: ElevatedButton.styleFrom(
              backgroundColor: const Color(0xFF4F6CAD),
              foregroundColor: Colors.white,
            ),
            child: const Text('Create Property'),
          ),
        ],
      ),
    );
  }

  String _getPropertyNameHint(String propertyType) {
    switch ((propertyType ?? '').toLowerCase()) {
      case 'bachelor':
        return 'e.g., City Bachelor Rooms, Student Lodge';
      case 'lodge':
        return 'e.g., Mountain View Lodge, Safari Lodge';
      case 'guest house':
        return 'e.g., Rose Guest House, Sunset B&B';
      case 'flat':
        return 'e.g., Downtown Flats, Ocean View Apartments';
      case 'holiday home':
        return 'e.g., Seaside Villa, Mountain Retreat';
      case 'single room':
        return 'e.g., University Singles, Downtown Rooms';
      case 'shared room':
        return 'e.g., Shared Living Space, Community Rooms';
      case 'apartment':
        return 'e.g., Rose Apartments, City Living';
      case 'house':
        return 'e.g., Family House, Executive Home';
      default:
        return 'e.g., Your Property Name';
    }
  }

  Future<void> _createPropertyFrame(String businessType, String propertyType, String propertyName) async {
    try {
      final supabase = Supabase.instance.client;
      final userId = supabase.auth.currentUser?.id;
      
      if (userId == null) {
        throw Exception('User not logged in');
      }
      
      // Insert property into database
      print('Creating property: $propertyName for compound: ${widget.compound.id}');
      final response = await supabase.from('properties').insert({
        'compound_id': widget.compound.id,
        'owner_id': userId,
        'business_type': businessType,
        'property_type': propertyType,
        'property_name': propertyName,
        'status': 'active',
      }).select().single();
      
      print('Property created successfully: ${response['id']}');
      
      // Create property object for local state
      final newProperty = {
        'id': response['id']?.toString() ?? '',
        'compound_id': response['compound_id']?.toString() ?? widget.compound.id,
        'owner_id': response['owner_id']?.toString() ?? userId,
        'business_type': response['business_type']?.toString() ?? businessType,
        'property_type': response['property_type']?.toString() ?? propertyType,
        'property_name': response['property_name']?.toString() ?? propertyName,
        'status': response['status']?.toString() ?? 'active',
        'rooms': <Map<String, dynamic>>[], // Initialize empty rooms list
      };
      
      setState(() {
        _properties.add(newProperty);
      });
      
      widget.onAddProperty(newProperty);
      
      // Show success message
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('$propertyName created! Click it to add rooms.'),
          backgroundColor: Colors.green,
        ),
      );
      
    } catch (e) {
      print('Error creating property: $e');
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Error creating property: ${e.toString()}'),
          backgroundColor: Colors.red,
          duration: const Duration(seconds: 5),
        ),
      );
    }
  }

  IconData _getPropertyIcon(String? businessType, String? propertyType) {
    final safeBusinessType = businessType?.toString() ?? '';
    final safePropertyType = propertyType?.toString() ?? '';
    
    if (safeBusinessType == 'dining') {
      return Icons.restaurant;
    } else if (safeBusinessType == 'short_stay') {
      switch (safePropertyType.toLowerCase()) {
        case 'bachelor':
          return Icons.single_bed;
        case 'lodge':
          return Icons.nature_people;
        case 'guest house':
          return Icons.home_work;
        case 'flat':
          return Icons.apartment;
        case 'holiday home':
          return Icons.villa;
        default:
          return Icons.hotel;
      }
    } else {
      // long_stay
      switch (safePropertyType.toLowerCase()) {
        case 'bachelor':
          return Icons.single_bed;
        case 'single room':
          return Icons.bed;
        case 'shared room':
          return Icons.group;
        case 'apartment':
          return Icons.apartment;
        case 'house':
          return Icons.house;
        default:
          return Icons.home;
      }
    }
  }

  void _navigateToPropertyFrame(Map<String, dynamic> property) {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => PropertyFrameScreen(
          compound: widget.compound,
          property: property,
          onRoomAdded: (room) {
            setState(() {
              if (property['rooms'] == null) {
                property['rooms'] = [];
              }
              property['rooms'].add(room);
            });
          },
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(widget.compound.name),
        backgroundColor: const Color(0xFF4F6CAD),
        foregroundColor: Colors.white,
      ),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Compound Info Card
            Card(
              elevation: 2,
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      widget.compound.name,
                      style: const TextStyle(
                        fontSize: 24,
                        fontWeight: FontWeight.bold,
                        color: Color(0xFF2D3142),
                      ),
                    ),
                    const SizedBox(height: 8),
                    Text(
                      '📍 ${widget.compound.street}, ${widget.compound.city}, ${widget.compound.province}',
                      style: const TextStyle(
                        fontSize: 16,
                        color: Colors.grey,
                      ),
                    ),
                    const SizedBox(height: 8),
                    Text(
                      widget.compound.description,
                      style: const TextStyle(fontSize: 14),
                    ),
                    const SizedBox(height: 12),
                    Wrap(
                      spacing: 8,
                      runSpacing: 4,
                      children: widget.compound.amenities.map((amenity) => Chip(
                        label: Text(amenity),
                        backgroundColor: const Color(0xFF4F6CAD).withOpacity(0.1),
                      )).toList(),
                    ),
                  ],
                ),
              ),
            ),
            
            const SizedBox(height: 24),
            
            // Properties Section
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                const Text(
                  '🏠 Properties',
                  style: TextStyle(
                    fontSize: 20,
                    fontWeight: FontWeight.bold,
                    color: Color(0xFF2D3142),
                  ),
                ),
                ElevatedButton.icon(
                  onPressed: _showAddPropertyDialog,
                  icon: const Icon(Icons.add, size: 18),
                  label: const Text('Add Property'),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.green,
                    foregroundColor: Colors.white,
                  ),
                ),
              ],
            ),
            
            const SizedBox(height: 16),
            
            // Properties List
            Expanded(
              child: _properties.isEmpty
                  ? _buildEmptyState()
                  : ListView.builder(
                      itemCount: _properties.length,
                      itemBuilder: (context, index) {
                        return _buildPropertyCard(_properties[index]);
                      },
                    ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildPropertyCard(Map<String, dynamic> property) {
    try {
      final rooms = property['rooms'] as List<dynamic>? ?? [];
      final propertyType = (property['property_type']?.toString() ?? 'Property');
      final businessType = (property['business_type']?.toString() ?? '');
      final propertyName = (property['property_name']?.toString() ?? '${propertyType} Property');
      
      return Card(
      margin: const EdgeInsets.only(bottom: 16),
      elevation: 8,
      shadowColor: const Color(0xFF4F6CAD).withOpacity(0.3),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(20),
        side: BorderSide(
          color: const Color(0xFF4F6CAD).withOpacity(0.2),
          width: 1.5,
        ),
      ),
      child: InkWell(
        onTap: () => _navigateToPropertyFrame(property),
        borderRadius: BorderRadius.circular(20),
        child: Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(20),
            gradient: LinearGradient(
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
              colors: [
                const Color(0xFF4F6CAD).withOpacity(0.05),
                Colors.white,
                const Color(0xFF4F6CAD).withOpacity(0.02),
              ],
            ),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Container(
                    padding: const EdgeInsets.all(16),
                    decoration: BoxDecoration(
                      gradient: LinearGradient(
                        colors: [
                          const Color(0xFF4F6CAD),
                          const Color(0xFF6B7FBD),
                        ],
                      ),
                      borderRadius: BorderRadius.circular(16),
                      boxShadow: [
                        BoxShadow(
                          color: const Color(0xFF4F6CAD).withOpacity(0.3),
                          blurRadius: 8,
                          offset: const Offset(0, 4),
                        ),
                      ],
                    ),
                    child: Icon(
                      _getPropertyIcon(businessType, propertyType),
                      color: Colors.white,
                      size: 28,
                    ),
                  ),
                  const SizedBox(width: 20),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          propertyName,
                          style: const TextStyle(
                            fontSize: 20,
                            fontWeight: FontWeight.bold,
                            color: Color(0xFF2D3142),
                          ),
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                        ),
                        const SizedBox(height: 4),
                        Container(
                          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                          decoration: BoxDecoration(
                            color: const Color(0xFF4F6CAD).withOpacity(0.1),
                            borderRadius: BorderRadius.circular(10),
                          ),
                          child: Text(
                            businessType.replaceAll('_', ' ').toUpperCase(),
                            style: const TextStyle(
                              color: Color(0xFF4F6CAD),
                              fontSize: 10,
                              fontWeight: FontWeight.w600,
                              letterSpacing: 0.5,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                    decoration: BoxDecoration(
                      gradient: LinearGradient(
                        colors: rooms.isEmpty 
                          ? [Colors.orange, Colors.orangeAccent] 
                          : [Colors.green, Colors.greenAccent],
                      ),
                      borderRadius: BorderRadius.circular(20),
                      boxShadow: [
                        BoxShadow(
                          color: (rooms.isEmpty ? Colors.orange : Colors.green).withOpacity(0.3),
                          blurRadius: 4,
                          offset: const Offset(0, 2),
                        ),
                      ],
                    ),
                    child: Text(
                      '${rooms.length} Room${rooms.length != 1 ? 's' : ''}',
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 11,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                ],
              ),
              
              const SizedBox(height: 12),
              
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    colors: [
                      Colors.grey[50]!,
                      Colors.white,
                    ],
                    begin: Alignment.topCenter,
                    end: Alignment.bottomCenter,
                  ),
                  borderRadius: BorderRadius.circular(16),
                  border: Border.all(
                    color: const Color(0xFF4F6CAD).withOpacity(0.1),
                    width: 1.5,
                  ),
                  boxShadow: [
                    BoxShadow(
                      color: const Color(0xFF4F6CAD).withOpacity(0.05),
                      blurRadius: 6,
                      offset: const Offset(0, 2),
                    ),
                  ],
                ),
                child: Column(
                  children: [
                    if (rooms.isEmpty) ...[
                      Container(
                        padding: const EdgeInsets.all(12),
                        decoration: BoxDecoration(
                          color: const Color(0xFF4F6CAD).withOpacity(0.1),
                          borderRadius: BorderRadius.circular(50),
                        ),
                        child: Icon(
                          Icons.add_circle_outline,
                          size: 32,
                          color: const Color(0xFF4F6CAD),
                        ),
                      ),
                      const SizedBox(height: 8),
                      Text(
                        'Ready to Add Rooms',
                        style: TextStyle(
                          fontSize: 16,
                          color: const Color(0xFF2D3142),
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        'Click to add ${propertyType?.toLowerCase() ?? 'property'} rooms',
                        style: TextStyle(
                          fontSize: 14,
                          color: Colors.grey[600],
                          fontStyle: FontStyle.italic,
                        ),
                      ),
                    ] else ...[
                      Container(
                        padding: const EdgeInsets.all(12),
                        decoration: BoxDecoration(
                          color: Colors.green.withOpacity(0.1),
                          borderRadius: BorderRadius.circular(50),
                        ),
                        child: Icon(
                          Icons.room,
                          size: 28,
                          color: Colors.green,
                        ),
                      ),
                      const SizedBox(height: 8),
                      Text(
                        'Property Active',
                        style: TextStyle(
                          fontSize: 16,
                          color: const Color(0xFF2D3142),
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        'Click to manage rooms',
                        style: TextStyle(
                          fontSize: 14,
                          color: Colors.grey[600],
                          fontStyle: FontStyle.italic,
                        ),
                      ),
                    ],
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
    } catch (e) {
      // Handle any errors in building the property card
      return Card(
        margin: const EdgeInsets.only(bottom: 16),
        elevation: 2,
        child: Container(
          padding: const EdgeInsets.all(16),
          child: Column(
            children: [
              Icon(
                Icons.error_outline,
                size: 48,
                color: Colors.red[300],
              ),
              const SizedBox(height: 8),
              Text(
                'Error loading property',
                style: TextStyle(
                  fontSize: 16,
                  color: Colors.red[600],
                  fontWeight: FontWeight.w600,
                ),
              ),
              const SizedBox(height: 4),
              Text(
                'Property ID: ${property['id'] ?? 'Unknown'}',
                style: TextStyle(
                  fontSize: 12,
                  color: Colors.grey[600],
                ),
              ),
            ],
          ),
        ),
      );
    }
  }

  Widget _buildEmptyState() {
    return Container(
      padding: const EdgeInsets.all(32),
      decoration: BoxDecoration(
        color: Colors.grey[100],
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: Colors.grey[300]!),
      ),
      child: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              Icons.home_outlined,
              size: 64,
              color: Colors.grey[400],
            ),
            const SizedBox(height: 16),
            Text(
              'No Properties Yet',
              style: TextStyle(
                fontSize: 18,
                color: Colors.grey[600],
                fontWeight: FontWeight.w500,
              ),
            ),
            const SizedBox(height: 8),
            Text(
              'Add your first property to start managing rooms',
              textAlign: TextAlign.center,
              style: TextStyle(
                fontSize: 14,
                color: Colors.grey[500],
              ),
            ),
            const SizedBox(height: 16),
            ElevatedButton(
              onPressed: _showAddPropertyDialog,
              style: ElevatedButton.styleFrom(
                backgroundColor: const Color(0xFF4F6CAD),
                foregroundColor: Colors.white,
              ),
              child: const Text('Add Property'),
            ),
          ],
        ),
      ),
    );
  }
}

class PropertyFrameScreen extends StatefulWidget {
  final Compound compound;
  final Map<String, dynamic> property;
  final Function(Map<String, dynamic>) onRoomAdded;

  const PropertyFrameScreen({
    super.key,
    required this.compound,
    required this.property,
    required this.onRoomAdded,
  });

  @override
  State<PropertyFrameScreen> createState() => _PropertyFrameScreenState();
}

class _PropertyFrameScreenState extends State<PropertyFrameScreen> {
  List<Map<String, dynamic>> _rooms = [];
  List<Booking> _bookings = [];

  @override
  void initState() {
    super.initState();
    _rooms = List<Map<String, dynamic>>.from(widget.property['rooms'] ?? []);
    _loadRooms();
  }
  
  Future<void> _loadRooms() async {
    try {
      final supabase = Supabase.instance.client;
      final userId = supabase.auth.currentUser?.id;
      
      if (userId == null) {
        throw Exception('User not logged in');
      }
      
      // Load rooms for this property
      final response = await supabase
          .from('rooms')
          .select('*')
          .eq('property_id', widget.property['id'])
          .eq('owner_id', userId);
      
      setState(() {
        _rooms = List<Map<String, dynamic>>.from(response);
      });
      
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Error loading rooms: ${e.toString()}'),
            backgroundColor: Colors.red,
          ),
        );
      }
    }
  }
  
  Future<void> _createRoom(Map<String, dynamic> roomData, String businessType) async {
    try {
      final supabase = Supabase.instance.client;
      final userId = supabase.auth.currentUser?.id;
      
      if (userId == null) {
        throw Exception('User not logged in');
      }
      
      // Prepare room data for database with null safety
      Map<String, dynamic> dbRoomData = {
        'property_id': widget.property['id']?.toString() ?? '',
        'compound_id': widget.compound.id.toString(),
        'owner_id': userId.toString(),
        'business_type': businessType.toString(),
        'status': 'active',
      };
      
      if (businessType == 'long_stay') {
        dbRoomData.addAll({
          'room_name': (roomData['title'] ?? 'Unnamed Room').toString(),
          'monthly_price': double.tryParse(roomData['price']?.toString() ?? '0') ?? 0.0,
          'total_quantity': roomData['quantity'] ?? 1,
          'available_quantity': roomData['available'] ?? 1,
        });
      } else {
        // short_stay
        dbRoomData.addAll({
          'room_name': (roomData['roomType'] ?? roomData['title'] ?? 'Unnamed Room').toString(),
          'nightly_price': double.tryParse(roomData['nightlyPrice']?.toString() ?? '0') ?? 0.0,
          'max_guests': roomData['maxGuests'] ?? 2,
          'total_quantity': roomData['quantity'] ?? 1,
          'available_quantity': roomData['available'] ?? 1,
          'description': (roomData['description'] ?? '').toString(),
        });
      }
      
      // Insert room into database
      final response = await supabase.from('rooms').insert(dbRoomData).select().single();
      
      // Create room object for local state
      final newRoom = Map<String, dynamic>.from(response);
      
      setState(() {
        _rooms.add(newRoom);
      });
      
      widget.onRoomAdded(newRoom);
      Navigator.pop(context);
      
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('${widget.property['property_type']} room added successfully!'),
          backgroundColor: Colors.green,
        ),
      );
      
    } catch (e) {
      Navigator.pop(context);
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Error creating room: ${e.toString()}'),
          backgroundColor: Colors.red,
        ),
      );
    }
  }

  void _showAddRoomDialog() {
    try {
      final businessType = widget.property['business_type']?.toString() ?? 'long_stay';
      
      print('DEBUG: Opening room dialog for business type: $businessType');
      print('DEBUG: Property data: ${widget.property}');
      
      // Use different forms based on business type
      if (businessType == 'long_stay') {
        _showLongStayRoomForm();
      } else if (businessType == 'short_stay') {
        _showShortStayRoomForm();
      } else {
        // For dining or other types, use the original form
        _showLongStayRoomForm();
      }
    } catch (e) {
      print('DEBUG: Error in _showAddRoomDialog: $e');
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Error opening room form: ${e.toString()}'),
          backgroundColor: Colors.red,
        ),
      );
    }
  }
  
  void _showLongStayRoomForm() {
    try {
      print('DEBUG: Creating long stay room form...');
      showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (context) => Container(
        height: MediaQuery.of(context).size.height * 0.9,
        decoration: const BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
        ),
        child: Column(
          children: [
            // Handle bar
            Container(
              width: 40,
              height: 4,
              margin: const EdgeInsets.symmetric(vertical: 8),
              decoration: BoxDecoration(
                color: Colors.grey[300],
                borderRadius: BorderRadius.circular(2),
              ),
            ),
            // Header
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
              decoration: BoxDecoration(
                border: Border(
                  bottom: BorderSide(color: Colors.grey[200]!),
                ),
              ),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    'Add ${widget.property['property_type'] ?? 'Property'} Room',
                    style: const TextStyle(
                      fontSize: 20,
                      fontWeight: FontWeight.bold,
                      color: Color(0xFF2D3142),
                    ),
                  ),
                  IconButton(
                    icon: const Icon(Icons.close),
                    onPressed: () => Navigator.of(context).pop(),
                  ),
                ],
              ),
            ),
            // Form content
            Expanded(
              child: RoomForm(
                propertyType: widget.property['property_type']?.toString() ?? 'Property',
                compoundId: widget.compound.id.toString(),
                onSubmit: (roomData) async {
                  await _createRoom(roomData, 'long_stay');
                },
              ),
            ),
          ],
        ),
      ),
    );
    } catch (e) {
      print('DEBUG: Error in _showLongStayRoomForm: $e');
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Error creating room form: ${e.toString()}'),
          backgroundColor: Colors.red,
        ),
      );
    }
  }
  
  void _showShortStayRoomForm() {
    try {
      print('DEBUG: Creating short stay room form...');
      final propertyType = widget.property['property_type']?.toString() ?? '';
      final isHolidayHome = propertyType == 'Holiday Home';
      
      showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (context) => Container(
        height: MediaQuery.of(context).size.height * 0.9,
        decoration: const BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
        ),
        child: Column(
          children: [
            // Handle bar
            Container(
              width: 40,
              height: 4,
              margin: const EdgeInsets.symmetric(vertical: 8),
              decoration: BoxDecoration(
                color: Colors.grey[300],
                borderRadius: BorderRadius.circular(2),
              ),
            ),
            // Header
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
              decoration: BoxDecoration(
                border: Border(
                  bottom: BorderSide(color: Colors.grey[200]!),
                ),
              ),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    isHolidayHome ? 'Add Holiday Home' : 'Add ${propertyType} Room',
                    style: const TextStyle(
                      fontSize: 20,
                      fontWeight: FontWeight.bold,
                      color: Color(0xFF2D3142),
                    ),
                  ),
                  IconButton(
                    icon: const Icon(Icons.close),
                    onPressed: () => Navigator.of(context).pop(),
                  ),
                ],
              ),
            ),
            // Form content
            Expanded(
              child: ShortStayRoomForm(
                propertyType: propertyType,
                compoundId: widget.compound.id.toString(),
                isHolidayHome: isHolidayHome,
                onSubmit: (roomData) async {
                  await _createRoom(roomData, 'short_stay');
                },
              ),
            ),
          ],
        ),
      ),
    );
    } catch (e) {
      print('DEBUG: Error in _showShortStayRoomForm: $e');
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Error creating short stay room form: ${e.toString()}'),
          backgroundColor: Colors.red,
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text('${widget.property['property_type'] ?? 'Property'} - ${widget.compound.name}'),
        backgroundColor: const Color(0xFF4F6CAD),
        foregroundColor: Colors.white,
      ),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Property Info Card
            Card(
              elevation: 2,
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      widget.property['property_name'] ?? '${widget.property['property_type']} Property',
                      style: const TextStyle(
                        fontSize: 20,
                        fontWeight: FontWeight.bold,
                        color: Color(0xFF2D3142),
                      ),
                    ),
                    const SizedBox(height: 8),
                    Text(
                      '${widget.property['property_type'] ?? 'Property'} • ${(widget.property['business_type'] ?? '').replaceAll('_', ' ').toUpperCase()}',
                      style: const TextStyle(
                        fontSize: 14,
                        color: Colors.grey,
                      ),
                    ),
                  ],
                ),
              ),
            ),
            
            const SizedBox(height: 24),
            
            // Rooms Section
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  '🏠 ${widget.property['property_type']} Rooms',
                  style: const TextStyle(
                    fontSize: 20,
                    fontWeight: FontWeight.bold,
                    color: Color(0xFF2D3142),
                  ),
                ),
                ElevatedButton.icon(
                  onPressed: _showAddRoomDialog,
                  icon: const Icon(Icons.add, size: 18),
                  label: const Text('Add Room'),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.green,
                    foregroundColor: Colors.white,
                  ),
                ),
              ],
            ),
            
            const SizedBox(height: 16),
            
            // Rooms List
            Expanded(
              child: _rooms.isEmpty
                  ? _buildEmptyState()
                  : ListView.builder(
                      itemCount: _rooms.length,
                      itemBuilder: (context, index) {
                        return _buildRoomCard(_rooms[index]);
                      },
                    ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildRoomCard(Map<String, dynamic> room) {
    final amenities = room['amenities'] as List<dynamic>? ?? [];
    final systemType = room['business_type'] ?? 'long_stay';
    final price = systemType == 'long_stay' ? room['monthly_price']?.toString() ?? '0' : room['nightly_price']?.toString() ?? '0';
    
    if (systemType == 'short_stay') {
      return _buildShortStayRoomCard(room, amenities, price);
    } else {
      return _buildLongStayRoomCard(room, amenities, price);
    }
  }
  
  Widget _buildLongStayRoomCard(Map<String, dynamic> room, List<dynamic> amenities, String price) {
    final quantity = room['total_quantity'] ?? 0;
    final available = room['available_quantity'] ?? 0;
    
    return Card(
      margin: const EdgeInsets.only(bottom: 16),
      elevation: 2,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(
                  Icons.room,
                  color: const Color(0xFF4F6CAD),
                  size: 24,
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        room['room_name'] ?? 'Unnamed Room',
                        style: const TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.bold,
                          color: Color(0xFF2D3142),
                        ),
                      ),
                      Text(
                        'R$price per month',
                        style: const TextStyle(
                          color: Colors.grey,
                          fontSize: 14,
                        ),
                      ),
                    ],
                  ),
                ),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                  decoration: BoxDecoration(
                    color: available > 0 ? Colors.green : Colors.red,
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: Text(
                    '$available/$quantity Available',
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 12,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                ),
              ],
            ),
            
            const SizedBox(height: 12),
            
            // Quantity info
            Row(
              children: [
                Icon(
                  Icons.info_outline,
                  size: 16,
                  color: Colors.grey[600],
                ),
                const SizedBox(width: 4),
                Text(
                  'Total: $quantity rooms, Available: $available',
                  style: TextStyle(
                    fontSize: 14,
                    color: Colors.grey[600],
                  ),
                ),
              ],
            ),
            
            if (amenities.isNotEmpty) ...[
              const SizedBox(height: 12),
              Wrap(
                spacing: 6,
                runSpacing: 4,
                children: amenities.take(4).map((amenity) => Chip(
                  label: Text(
                    amenity.toString(),
                    style: const TextStyle(fontSize: 10),
                  ),
                  backgroundColor: const Color(0xFF4F6CAD).withOpacity(0.1),
                  materialTapTargetSize: MaterialTapTargetSize.shrinkWrap,
                )).toList(),
              ),
              if (amenities.length > 4)
                Padding(
                  padding: const EdgeInsets.only(top: 4),
                  child: Text(
                    '+${amenities.length - 4} more amenities',
                    style: TextStyle(
                      fontSize: 12,
                      color: Colors.grey[600],
                      fontStyle: FontStyle.italic,
                    ),
                  ),
                ),
            ],
          ],
        ),
      ),
    );
  }
  
  Widget _buildShortStayRoomCard(Map<String, dynamic> room, List<dynamic> amenities, String price) {
    final maxGuests = room['max_guests'] ?? 2;
    final quantity = room['total_quantity'] ?? 0;
    final available = room['available_quantity'] ?? 0;
    final description = room['description'] ?? '';
    
    return Card(
      margin: const EdgeInsets.only(bottom: 16),
      elevation: 2,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(
                  Icons.hotel,
                  color: const Color(0xFF4F6CAD),
                  size: 24,
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        room['room_name'] ?? 'Unnamed Room',
                        style: const TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.bold,
                          color: Color(0xFF2D3142),
                        ),
                      ),
                      Text(
                        'R$price per night • Max $maxGuests guests',
                        style: const TextStyle(
                          color: Colors.grey,
                          fontSize: 14,
                        ),
                      ),
                    ],
                  ),
                ),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                  decoration: BoxDecoration(
                    color: available > 0 ? Colors.green : Colors.red,
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: Text(
                    '$available/$quantity Available',
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 12,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                ),
              ],
            ),
            
            const SizedBox(height: 12),
            
            // Quantity info
            Row(
              children: [
                Icon(
                  Icons.info_outline,
                  size: 16,
                  color: Colors.grey[600],
                ),
                const SizedBox(width: 4),
                Text(
                  'Total: $quantity rooms, Available: $available',
                  style: TextStyle(
                    fontSize: 14,
                    color: Colors.grey[600],
                  ),
                ),
              ],
            ),
            
            if (description.isNotEmpty) ...[
              const SizedBox(height: 12),
              Text(
                description,
                style: const TextStyle(
                  fontSize: 14,
                  color: Colors.grey,
                ),
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
              ),
            ],
            
            if (amenities.isNotEmpty) ...[
              const SizedBox(height: 12),
              Wrap(
                spacing: 6,
                runSpacing: 4,
                children: amenities.take(4).map((amenity) => Chip(
                  label: Text(
                    amenity.toString(),
                    style: const TextStyle(fontSize: 10),
                  ),
                  backgroundColor: const Color(0xFF4F6CAD).withOpacity(0.1),
                  materialTapTargetSize: MaterialTapTargetSize.shrinkWrap,
                )).toList(),
              ),
              if (amenities.length > 4)
                Padding(
                  padding: const EdgeInsets.only(top: 4),
                  child: Text(
                    '+${amenities.length - 4} more amenities',
                    style: TextStyle(
                      fontSize: 12,
                      color: Colors.grey[600],
                      fontStyle: FontStyle.italic,
                    ),
                  ),
                ),
            ],
            
            // Add booking button for short stay
            const SizedBox(height: 12),
            SizedBox(
              width: double.infinity,
              child: ElevatedButton.icon(
                onPressed: () => _showBookingCalendar(room),
                icon: const Icon(Icons.calendar_today, size: 16),
                label: const Text('Book Now'),
                style: ElevatedButton.styleFrom(
                  backgroundColor: const Color(0xFF4F6CAD),
                  foregroundColor: Colors.white,
                  padding: const EdgeInsets.symmetric(vertical: 12),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(8),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  void _showBookingCalendar(Map<String, dynamic> room) {
    showDialog(
      context: context,
      builder: (context) => Dialog(
        insetPadding: const EdgeInsets.all(16),
        child: SimpleBookingWidget(
          room: room,
          existingBookings: _bookings.where((booking) => booking.roomId == room['id']).toList(),
          onBookingConfirmed: (checkIn, checkOut, guests) {
            Navigator.of(context).pop();
            _showBookingConfirmation(room, checkIn, checkOut, guests);
          },
          onCancel: () => Navigator.of(context).pop(),
        ),
      ),
    );
  }

  void _showBookingConfirmation(Map<String, dynamic> room, DateTime checkIn, DateTime checkOut, int guests) {
    final nights = checkOut.difference(checkIn).inDays;
    final nightlyRate = double.tryParse(room['price']?.toString() ?? '0') ?? 0.0;
    final totalPrice = nights * nightlyRate;

    showDialog(
      context: context,
      builder: (context) => BookingConfirmationDialog(
        room: room,
        checkIn: checkIn,
        checkOut: checkOut,
        numberOfGuests: guests,
        totalPrice: totalPrice,
        onBookingConfirmed: (booking) {
          setState(() {
            _bookings.add(booking);
          });
          
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text('Booking confirmed for ${booking.guestName}!'),
              backgroundColor: Colors.green,
            ),
          );
        },
      ),
    );
  }

  Widget _buildEmptyState() {
    return Container(
      padding: const EdgeInsets.all(32),
      decoration: BoxDecoration(
        color: Colors.grey[100],
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: Colors.grey[300]!),
      ),
      child: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              Icons.room_outlined,
              size: 64,
              color: Colors.grey[400],
            ),
            const SizedBox(height: 16),
            Text(
              'No Rooms Yet',
              style: TextStyle(
                fontSize: 18,
                color: Colors.grey[600],
                fontWeight: FontWeight.w500,
              ),
            ),
            const SizedBox(height: 8),
            Text(
              'Add your first ${(widget.property['property_type'] as String?)?.toLowerCase() ?? 'property'} room',
              textAlign: TextAlign.center,
              style: TextStyle(
                fontSize: 14,
                color: Colors.grey[500],
              ),
            ),
            const SizedBox(height: 16),
            ElevatedButton(
              onPressed: _showAddRoomDialog,
              style: ElevatedButton.styleFrom(
                backgroundColor: const Color(0xFF4F6CAD),
                foregroundColor: Colors.white,
              ),
              child: const Text('Add Room'),
            ),
          ],
        ),
      ),
    );
  }
}