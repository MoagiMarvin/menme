import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import '../../widgets/accommodation_card.dart';
import '../../widgets/category_button.dart';
import 'short_stay_screen.dart';
import 'restaurant_list_screen.dart';
import 'user_profile_screen.dart';

class LongStayScreen extends StatefulWidget {
  const LongStayScreen({super.key});

  @override
  State<LongStayScreen> createState() => _LongStayScreenState();
}

class _LongStayScreenState extends State<LongStayScreen> {
  // Options for dropdown
  final List<String> _options = ['Long Stay', 'Short Stay', 'Restaurants'];
  String _selectedOption = 'Long Stay'; // Default for this screen
  
  // Category filter state  
  String _selectedCategory = '';
  final List<String> _categories = ['Single', 'Sharing', 'Bachelor', 'Apartment', 'House'];
  
  // Search bar state
  bool _isSearchExpanded = false;
  final TextEditingController _searchController = TextEditingController();
  final FocusNode _searchFocusNode = FocusNode();
  double _priceRangeMin = 800;
  double _priceRangeMax = 3000;
  
  // Database properties data
  List<Map<String, dynamic>> _allProperties = [];
  bool _isLoading = true;
  
  @override
  void initState() {
    super.initState();
    _loadProperties();
  }
  
  Future<void> _loadProperties() async {
    try {
      final supabase = Supabase.instance.client;
      
      // Query to get long stay rooms with compound and property info
      final response = await supabase
          .from('rooms')
          .select('''
            id,
            room_name,
            monthly_price,
            available_quantity,
            total_quantity,
            main_image_path,
            property_id,
            properties!inner(
              property_type,
              property_name,
              business_type,
              compound_id,
              compounds!inner(
                name,
                area,
                city,
                province
              )
            )
          ''')
          .eq('business_type', 'long_stay')
          .eq('status', 'active');
      
      setState(() {
        _allProperties = (response as List).map((room) {
          final property = room['properties'];
          final compound = property['compounds'];
          
          return {
            'id': room['id'],
            'title': room['room_name'] ?? property['property_name'],
            'category': property['property_type'],
            'location': '${compound['area']}, ${compound['city']}',
            'availableCount': room['available_quantity'] ?? 0,
            'totalCount': room['total_quantity'] ?? 0,
            'price': 'R${room['monthly_price']?.toStringAsFixed(0) ?? '0'}/month',
            'imageUrl': room['main_image_path'] != null 
                ? 'https://awzpatpmkkyltgqyuofj.supabase.co/storage/v1/object/public/room-images/${room['main_image_path']}'
                : 'https://images.unsplash.com/photo-1522708323590-d24dbb6b0267', // Fallback image
          };
        }).toList();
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
  
  // Get filtered properties based on selected category and price
  List<Map<String, dynamic>> get _filteredProperties {
    var filtered = _allProperties;
    
    // Filter by category
    if (_selectedCategory.isNotEmpty) {
      filtered = filtered.where((property) => property['category'] == _selectedCategory).toList();
    }
    
    // Filter by price range (extract numeric values from price strings)
    filtered = filtered.where((property) {
      String priceStr = property['price'] as String;
      // Extract price from strings like "R1,200/month"
      RegExp regExp = RegExp(r'R(\d{1,3}(?:,\d{3})*)');
      var match = regExp.firstMatch(priceStr);
      if (match != null) {
        String priceNumStr = match.group(1)!.replaceAll(',', '');
        int price = int.parse(priceNumStr);
        return price >= _priceRangeMin && price <= _priceRangeMax;
      }
      return true; // Include if we can't parse the price
    }).toList();
    
    return filtered;
  }
  
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.grey[100],
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(16.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Airbnb-style collapsible search bar
              AnimatedContainer(
                duration: const Duration(milliseconds: 300),
                curve: Curves.easeInOut,
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(_isSearchExpanded ? 16 : 20),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.grey.withOpacity(_isSearchExpanded ? 0.15 : 0.1),
                      blurRadius: _isSearchExpanded ? 25 : 20,
                      offset: Offset(0, _isSearchExpanded ? 10 : 8),
                      spreadRadius: 0,
                    ),
                  ],
                ),
                child: Column(
                  children: [
                    // Main search bar
                    GestureDetector(
                      onTap: () {
                        setState(() {
                          _isSearchExpanded = true;
                        });
                        _searchFocusNode.requestFocus();
                      },
                      child: Container(
                        padding: EdgeInsets.all(_isSearchExpanded ? 16 : 8),
                        child: Row(
                          children: [
                            // Search icon
                            Container(
                              padding: const EdgeInsets.all(12),
                              decoration: BoxDecoration(
                                color: Colors.grey.withOpacity(0.1),
                                borderRadius: BorderRadius.circular(12),
                              ),
                              child: const Icon(
                                Icons.search_rounded,
                                color: Colors.grey,
                                size: 24,
                              ),
                            ),
                            
                            const SizedBox(width: 12),
                            
                            // Search input
                            Expanded(
                              child: _isSearchExpanded
                                  ? TextField(
                                      controller: _searchController,
                                      focusNode: _searchFocusNode,
                                      style: const TextStyle(
                                        fontSize: 16,
                                        fontWeight: FontWeight.w500,
                                        color: Color(0xFF2D3142),
                                      ),
                                      decoration: InputDecoration(
                                        hintText: 'Search long-term accommodations...',
                                        border: InputBorder.none,
                                        hintStyle: TextStyle(
                                          color: Colors.grey[500],
                                          fontSize: 16,
                                          fontWeight: FontWeight.w400,
                                        ),
                                      ),
                                    )
                                  : Text(
                                      'Search long-term accommodations...',
                                      style: TextStyle(
                                        color: Colors.grey[500],
                                        fontSize: 16,
                                        fontWeight: FontWeight.w400,
                                      ),
                                    ),
                            ),
                            
                            // Collapse button when expanded
                            if (_isSearchExpanded) ...[
                              const SizedBox(width: 8),
                              GestureDetector(
                                onTap: () {
                                  setState(() {
                                    _isSearchExpanded = false;
                                  });
                                  _searchFocusNode.unfocus();
                                },
                                child: Container(
                                  padding: const EdgeInsets.all(8),
                                  decoration: BoxDecoration(
                                    color: Colors.grey[100],
                                    borderRadius: BorderRadius.circular(8),
                                  ),
                                  child: const Icon(
                                    Icons.close_rounded,
                                    color: Colors.grey,
                                    size: 20,
                                  ),
                                ),
                              ),
                            ],
                            
                            // Navigation dropdown (always visible when collapsed)
                            if (!_isSearchExpanded) ...[
                              const SizedBox(width: 8),
                              Container(
                                padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                                decoration: BoxDecoration(
                                  color: Colors.grey[800],
                                  borderRadius: BorderRadius.circular(12),
                                  boxShadow: [
                                    BoxShadow(
                                      color: Colors.grey.withOpacity(0.2),
                                      blurRadius: 8,
                                      offset: const Offset(0, 4),
                                    ),
                                  ],
                                ),
                                child: DropdownButton<String>(
                                  value: _selectedOption,
                                  icon: const Icon(
                                    Icons.keyboard_arrow_down_rounded,
                                    color: Colors.white,
                                    size: 20,
                                  ),
                                  elevation: 0,
                                  style: const TextStyle(
                                    color: Colors.white,
                                    fontSize: 14,
                                    fontWeight: FontWeight.w600,
                                  ),
                                  selectedItemBuilder: (BuildContext context) {
                                    return _options.map<Widget>((String value) {
                                      return Center(
                                        child: Text(
                                          value,
                                          style: const TextStyle(
                                            color: Colors.white,
                                            fontSize: 14,
                                            fontWeight: FontWeight.w600,
                                          ),
                                        ),
                                      );
                                    }).toList();
                                  },
                                  underline: const SizedBox.shrink(),
                                  dropdownColor: Colors.white,
                                  borderRadius: BorderRadius.circular(12),
                                  onChanged: (String? newValue) {
                                    setState(() {
                                      _selectedOption = newValue!;
                                    });
                                    
                                    // Navigate based on selection
                                    if (newValue == 'Short Stay') {
                                      Navigator.pushReplacement(
                                        context,
                                        MaterialPageRoute(
                                          builder: (context) => const ShortStayScreen(),
                                        ),
                                      );
                                    } else if (newValue == 'Restaurants') {
                                      Navigator.pushReplacement(
                                        context,
                                        MaterialPageRoute(
                                          builder: (context) => const RestaurantListScreen(),
                                        ),
                                      );
                                    }
                                  },
                                  items: _options.map<DropdownMenuItem<String>>((String value) {
                                    return DropdownMenuItem<String>(
                                      value: value,
                                      child: Padding(
                                        padding: const EdgeInsets.symmetric(horizontal: 8),
                                        child: Text(
                                          value,
                                          style: const TextStyle(
                                            color: Colors.black87,
                                            fontSize: 14,
                                            fontWeight: FontWeight.w600,
                                          ),
                                        ),
                                      ),
                                    );
                                  }).toList(),
                                ),
                              ),
                            ],
                          ],
                        ),
                      ),
                    ),
                    
                    // Expanded filter section (shown when search is active)
                    if (_isSearchExpanded) ...[
                      const Divider(height: 1, color: Colors.grey),
                      Padding(
                        padding: const EdgeInsets.all(16),
                        child: Column(
                          children: [
                            // Price range slider
                            Container(
                              padding: const EdgeInsets.all(16),
                              decoration: BoxDecoration(
                                color: Colors.grey[50],
                                borderRadius: BorderRadius.circular(12),
                                border: Border.all(color: Colors.grey[200]!),
                              ),
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Row(
                                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                    children: [
                                      const Text(
                                        'Monthly Price Range',
                                        style: TextStyle(
                                          fontWeight: FontWeight.w600,
                                          fontSize: 16,
                                          color: Colors.black87,
                                        ),
                                      ),
                                      Container(
                                        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
                                        decoration: BoxDecoration(
                                          color: Colors.grey[800],
                                          borderRadius: BorderRadius.circular(16),
                                        ),
                                        child: Text(
                                          'R${_priceRangeMin.round()} - R${_priceRangeMax.round()}',
                                          style: const TextStyle(
                                            fontWeight: FontWeight.w600,
                                            fontSize: 14,
                                            color: Colors.white,
                                          ),
                                        ),
                                      ),
                                    ],
                                  ),
                                  const SizedBox(height: 12),
                                  RangeSlider(
                                    values: RangeValues(_priceRangeMin, _priceRangeMax),
                                    min: 800,
                                    max: 3000,
                                    divisions: 11,
                                    activeColor: Colors.grey[800],
                                    inactiveColor: Colors.grey[300],
                                    onChanged: (RangeValues values) {
                                      setState(() {
                                        _priceRangeMin = values.start;
                                        _priceRangeMax = values.end;
                                      });
                                    },
                                  ),
                                  Row(
                                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                    children: [
                                      Text(
                                        'R800',
                                        style: TextStyle(
                                          fontSize: 12,
                                          color: Colors.grey[600],
                                        ),
                                      ),
                                      Text(
                                        'R3000',
                                        style: TextStyle(
                                          fontSize: 12,
                                          color: Colors.grey[600],
                                        ),
                                      ),
                                    ],
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ],
                ),
              ),
              
              const SizedBox(height: 20),
              
              // Category filters - horizontal scrollable
              SingleChildScrollView(
                scrollDirection: Axis.horizontal,
                child: Row(
                  children: _categories.map((category) {
                    return CategoryButton(
                      label: category,
                      isSelected: _selectedCategory == category,
                      onTap: () {
                        setState(() {
                          _selectedCategory = _selectedCategory == category ? '' : category;
                        });
                      },
                    );
                  }).toList(),
                ),
              ),
              
              const SizedBox(height: 20),
              
              // Accommodation listings
              Expanded(
                child: _isLoading
                    ? const Center(
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            CircularProgressIndicator(
                              color: Color(0xFF4F6CAD),
                            ),
                            SizedBox(height: 16),
                            Text(
                              'Loading properties...',
                              style: TextStyle(
                                fontSize: 16,
                                color: Colors.grey,
                              ),
                            ),
                          ],
                        ),
                      )
                    : _filteredProperties.isEmpty
                        ? Center(
                            child: Column(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                Icon(
                                  Icons.search_off_rounded,
                                  size: 64,
                                  color: Colors.grey[400],
                                ),
                                const SizedBox(height: 16),
                                Text(
                                  'No properties found',
                                  style: TextStyle(
                                    fontSize: 18,
                                    fontWeight: FontWeight.w600,
                                    color: Colors.grey[600],
                                  ),
                                ),
                                const SizedBox(height: 8),
                                Text(
                                  'Try adjusting your price range or category',
                                  style: TextStyle(
                                    fontSize: 14,
                                    color: Colors.grey[500],
                                  ),
                                ),
                              ],
                            ),
                          )
                        : ListView.separated(
                            padding: const EdgeInsets.only(bottom: 16),
                            itemCount: _filteredProperties.length,
                            separatorBuilder: (context, index) => const SizedBox(height: 15),
                            itemBuilder: (context, index) {
                              final property = _filteredProperties[index];
                              return AccommodationCard(
                                title: property['title'],
                                rating: 0.0,
                                location: property['location'],
                                availableCount: property['availableCount'],
                                price: property['price'],
                                imageUrl: property['imageUrl'],
                                isLongStay: true,
                              );
                            },
                          ),
              ),
            ],
          ),
        ),
      ),
      bottomNavigationBar: BottomNavigationBar(
        selectedItemColor: Colors.grey[800]!,
        unselectedItemColor: Colors.grey,
        showUnselectedLabels: true,
        onTap: (index) {
          switch (index) {
            case 0:
              // Already on Discover (Long Stay screen)
              break;
            case 1:
              // TODO: Navigate to Messages screen
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(content: Text('Messages feature coming soon!')),
              );
              break;
            case 2:
              // Navigate to Profile screen
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (context) => const UserProfileScreen(),
                ),
              );
              break;
          }
        },
        items: const [
          BottomNavigationBarItem(
            icon: Icon(Icons.explore),
            label: 'Discover',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.message),
            label: 'Messages',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.person),
            label: 'Profile',
          ),
        ],
      ),
    );
  }
}