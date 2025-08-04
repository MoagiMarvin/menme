import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import '../../models/compound.dart';
import '../../widgets/forms/compound_form.dart';
import 'compound_view_screen.dart';

class OwnerDashboard extends StatefulWidget {
  const OwnerDashboard({super.key});

  @override
  State<OwnerDashboard> createState() => _OwnerDashboardState();
}

class _OwnerDashboardState extends State<OwnerDashboard> {
  // Database data
  List<Compound> _compounds = [];
  List<Map<String, dynamic>> _properties = [];
  bool _isLoading = true;
  
  @override
  void initState() {
    super.initState();
    _loadOwnerData();
  }
  
  Future<void> _loadOwnerData() async {
    try {
      final supabase = Supabase.instance.client;
      final userId = supabase.auth.currentUser?.id;
      
      if (userId == null) {
        throw Exception('User not logged in');
      }
      
      // Load compounds owned by current user
      final compoundsResponse = await supabase
          .from('compounds')
          .select('*')
          .eq('owner_id', userId);
      
      // Load properties for compound counts
      final propertiesResponse = await supabase
          .from('properties')
          .select('*, rooms(*)')
          .eq('owner_id', userId);
      
      setState(() {
        _compounds = (compoundsResponse as List).map((data) => Compound(
          id: data['id'],
          name: data['name'] ?? '',
          street: data['street'] ?? '',
          city: data['city'] ?? '',
          province: data['province'] ?? '',
          postalCode: data['postal_code'] ?? '',
          description: data['description'] ?? '',
          amenities: List<String>.from(data['amenities'] ?? []),
          tags: List<String>.from(data['tags'] ?? []),
          latitude: data['latitude']?.toDouble() ?? 0.0,
          longitude: data['longitude']?.toDouble() ?? 0.0,
          images: List<String>.from(data['image_paths'] ?? []),
        )).toList();
        
        _properties = List<Map<String, dynamic>>.from(propertiesResponse);
        _isLoading = false;
      });
      
    } catch (e) {
      setState(() {
        _isLoading = false;
      });
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Error loading data: ${e.toString()}'),
            backgroundColor: Colors.red,
          ),
        );
      }
    }
  }

  // Statistics will be calculated from compound properties
  int get totalCompounds => _compounds.length;
  
  int get totalProperties {
    // This will be updated when properties are added through compound view
    return _properties.length;
  }

  int get totalRooms {
    // This will be calculated from actual room data in compound properties
    return _properties.fold(0, (sum, property) {
      final rooms = property['rooms'] as List<dynamic>? ?? [];
      return sum + rooms.length;
    });
  }

  int get availableRooms {
    // Count available rooms
    return _properties.fold(0, (sum, property) {
      final rooms = property['rooms'] as List<dynamic>? ?? [];
      return sum + rooms.where((room) => room['isAvailable'] == true).length;
    });
  }

  int get occupiedRooms => totalRooms - availableRooms;

  double get occupancyRate => totalRooms > 0 ? (occupiedRooms / totalRooms) * 100 : 0;

  Future<void> _createCompound(Map<String, dynamic> compoundData) async {
    try {
      final supabase = Supabase.instance.client;
      final userId = supabase.auth.currentUser?.id;
      
      if (userId == null) {
        throw Exception('User not logged in');
      }
      
      // Insert compound into database
      final response = await supabase.from('compounds').insert({
        'owner_id': userId,
        'name': compoundData['name'],
        'description': compoundData['description'] ?? '',
        'street': compoundData['street'],
        'area': compoundData['suburb'] ?? '', // suburb maps to area
        'city': compoundData['city'],
        'province': compoundData['province'],
        'postal_code': compoundData['postalCode'] ?? '',
        'latitude': compoundData['latitude'],
        'longitude': compoundData['longitude'],
        'amenities': compoundData['amenities'] ?? [],
        'tags': compoundData['tags'] ?? [],
        'status': 'active',
      }).select().single();
      
      // Create Compound object and add to local list
      final newCompound = Compound(
        id: response['id'],
        name: response['name'],
        street: response['street'],
        city: response['city'],
        province: response['province'],
        postalCode: response['postal_code'] ?? '',
        description: response['description'] ?? '',
        amenities: List<String>.from(response['amenities'] ?? []),
        tags: List<String>.from(response['tags'] ?? []),
        latitude: response['latitude']?.toDouble() ?? 0.0,
        longitude: response['longitude']?.toDouble() ?? 0.0,
        images: List<String>.from(response['image_paths'] ?? []),
      );
      
      setState(() {
        _compounds.add(newCompound);
      });
      
      Navigator.of(context).pop();
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Compound created successfully!'),
          backgroundColor: Colors.green,
        ),
      );
      
    } catch (e) {
      Navigator.of(context).pop();
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Error creating compound: ${e.toString()}'),
          backgroundColor: Colors.red,
        ),
      );
    }
  }

  void _showAddCompoundDialog() {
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
                  const Text(
                    'Add New Compound',
                    style: TextStyle(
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
              child: CompoundForm(
                onSubmit: (compoundData) async {
                  await _createCompound(compoundData);
                },
              ),
            ),
          ],
        ),
      ),
    );
  }


  Compound? _getCompoundForProperty(String compoundId) {
    try {
      return _compounds.firstWhere((compound) => compound.id == compoundId);
    } catch (e) {
      return null;
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.grey[50],
      appBar: AppBar(
        title: const Text('Owner Dashboard'),
        backgroundColor: const Color(0xFF4F6CAD),
        foregroundColor: Colors.white,
        elevation: 0,
        actions: [
          IconButton(
            icon: const Icon(Icons.notifications),
            onPressed: () {
              // TODO: Show notifications
            },
          ),
          IconButton(
            icon: const Icon(Icons.settings),
            onPressed: () {
              // TODO: Show settings
            },
          ),
        ],
      ),
      body: _isLoading
          ? const Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  CircularProgressIndicator(
                    color: Color(0xFF4F6CAD),
                  ),
                  SizedBox(height: 16),
                  Text(
                    'Loading dashboard...',
                    style: TextStyle(
                      fontSize: 16,
                      color: Colors.grey,
                    ),
                  ),
                ],
              ),
            )
          : SingleChildScrollView(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Quick Stats Cards
                  _buildStatsCards(),
                  
                  const SizedBox(height: 24),
                  
                  // Compounds Section
                  _buildCompoundsSection(),
                  
                  const SizedBox(height: 24),
                  
                  // Quick Actions
                  _buildQuickActions(),
                ],
              ),
            ),
    );
  }

  Widget _buildStatsCards() {
    return Row(
      children: [
        Expanded(
          child: _buildStatCard(
            'Compounds',
            totalCompounds.toString(),
            Icons.location_city,
            Colors.blue,
          ),
        ),
        const SizedBox(width: 16),
        Expanded(
          child: _buildStatCard(
            'Properties',
            totalProperties.toString(),
            Icons.home,
            Colors.green,
          ),
        ),
        const SizedBox(width: 16),
        Expanded(
          child: _buildStatCard(
            'Total Rooms',
            totalRooms.toString(),
            Icons.hotel,
            Colors.orange,
          ),
        ),
        const SizedBox(width: 16),
        Expanded(
          child: _buildStatCard(
            'Available',
            availableRooms.toString(),
            Icons.check_circle,
            Colors.purple,
          ),
        ),
      ],
    );
  }

  Widget _buildStatCard(String title, String value, IconData icon, Color color) {
    return Card(
      elevation: 2,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(icon, color: color, size: 24),
                const Spacer(),
                Text(
                  value,
                  style: TextStyle(
                    fontSize: 24,
                    fontWeight: FontWeight.bold,
                    color: color,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 8),
            Text(
              title,
              style: const TextStyle(
                fontSize: 14,
                color: Colors.grey,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildCompoundsSection() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            const Text(
              '📍 My Compounds',
              style: TextStyle(
                fontSize: 20,
                fontWeight: FontWeight.bold,
                color: Color(0xFF2D3142),
              ),
            ),
            ElevatedButton.icon(
              onPressed: _showAddCompoundDialog,
              icon: const Icon(Icons.add, size: 18),
              label: const Text('Add Compound'),
              style: ElevatedButton.styleFrom(
                backgroundColor: const Color(0xFF4F6CAD),
                foregroundColor: Colors.white,
              ),
            ),
          ],
        ),
        const SizedBox(height: 16),
        if (_compounds.isEmpty)
          _buildEmptyState(
            'No compounds yet',
            'Add your first compound to start managing properties',
            Icons.location_city,
            _showAddCompoundDialog,
          )
        else
          SizedBox(
            height: 120,
            child: ListView.builder(
              scrollDirection: Axis.horizontal,
              itemCount: _compounds.length,
              itemBuilder: (context, index) {
                return _buildCompoundCard(_compounds[index]);
              },
            ),
          ),
      ],
    );
  }

  Widget _buildCompoundCard(Compound compound) {
    final propertyCount = _properties.where((p) => p['compoundId'] == compound.id).length;
    
    return Container(
      width: 200,
      margin: const EdgeInsets.only(right: 16),
      child: Card(
        elevation: 2,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
        child: InkWell(
          onTap: () {
            Navigator.push(
              context,
              MaterialPageRoute(
                builder: (context) => CompoundViewScreen(
                  compound: compound,
                  onAddProperty: (propertyData) {
                    setState(() {
                      _properties.add(propertyData);
                    });
                  },
                ),
              ),
            );
          },
          borderRadius: BorderRadius.circular(12),
          child: Padding(
            padding: const EdgeInsets.all(12),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  compound.name,
                  style: const TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.bold,
                    color: Color(0xFF2D3142),
                  ),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
                const SizedBox(height: 4),
                Text(
                  '📍 ${compound.city}, ${compound.province}',
                  style: const TextStyle(
                    fontSize: 12,
                    color: Colors.grey,
                  ),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
                const SizedBox(height: 8),
                Text(
                  '↳ $propertyCount Properties',
                  style: const TextStyle(
                    fontSize: 12,
                    color: Color(0xFF4F6CAD),
                    fontWeight: FontWeight.w500,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }


  Widget _buildQuickActions() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          '🎯 Quick Actions',
          style: TextStyle(
            fontSize: 20,
            fontWeight: FontWeight.bold,
            color: Color(0xFF2D3142),
          ),
        ),
        const SizedBox(height: 16),
        Row(
          children: [
            Expanded(
              child: ElevatedButton.icon(
                onPressed: () {
                  // TODO: Show bookings
                },
                icon: const Icon(Icons.calendar_today),
                label: const Text('View Bookings'),
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.blue,
                  foregroundColor: Colors.white,
                  padding: const EdgeInsets.symmetric(vertical: 15),
                ),
              ),
            ),
            const SizedBox(width: 16),
            Expanded(
              child: ElevatedButton.icon(
                onPressed: () {
                  // TODO: Show income tracking
                },
                icon: const Icon(Icons.attach_money),
                label: const Text('Income Tracking'),
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.green,
                  foregroundColor: Colors.white,
                  padding: const EdgeInsets.symmetric(vertical: 15),
                ),
              ),
            ),
          ],
        ),
      ],
    );
  }

  Widget _buildEmptyState(String title, String subtitle, IconData icon, VoidCallback onPressed) {
    return Container(
      padding: const EdgeInsets.all(32),
      decoration: BoxDecoration(
        color: Colors.grey[100],
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: Colors.grey[300]!),
      ),
      child: Center(
        child: Column(
          children: [
            Icon(
              icon,
              size: 64,
              color: Colors.grey[400],
            ),
            const SizedBox(height: 16),
            Text(
              title,
              style: TextStyle(
                fontSize: 18,
                color: Colors.grey[600],
                fontWeight: FontWeight.w500,
              ),
            ),
            const SizedBox(height: 8),
            Text(
              subtitle,
              textAlign: TextAlign.center,
              style: TextStyle(
                fontSize: 14,
                color: Colors.grey[500],
              ),
            ),
            const SizedBox(height: 16),
            ElevatedButton(
              onPressed: onPressed,
              style: ElevatedButton.styleFrom(
                backgroundColor: const Color(0xFF4F6CAD),
                foregroundColor: Colors.white,
              ),
              child: const Text('Get Started'),
            ),
          ],
        ),
      ),
    );
  }
}