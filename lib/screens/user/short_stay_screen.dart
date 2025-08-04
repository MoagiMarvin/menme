import 'package:flutter/material.dart';
import '../../widgets/accommodation_card.dart';
import '../../widgets/category_button.dart';
import 'long_stay_screen.dart';
import 'restaurant_list_screen.dart';
import 'user_profile_screen.dart';

class ShortStayScreen extends StatefulWidget {
  const ShortStayScreen({super.key});

  @override
  State<ShortStayScreen> createState() => _ShortStayScreenState();
}

class _ShortStayScreenState extends State<ShortStayScreen> {
  // Options for dropdown
  final List<String> _options = ['Long Stay', 'Short Stay', 'Restaurants'];
  String _selectedOption = 'Short Stay'; // Default for this screen
  
  // Category filter state  
  String _selectedCategory = '';
  final List<String> _categories = ['Bachelor', 'Lodge', 'Guest House', 'Flat', 'Holiday Home'];
  
  // Search bar state
  bool _isSearchExpanded = false;
  final TextEditingController _searchController = TextEditingController();
  final FocusNode _searchFocusNode = FocusNode();
  double _priceRangeMin = 1000;
  double _priceRangeMax = 5000;
  
  // Mock data for properties
  final List<Map<String, dynamic>> _allProperties = [
    {
      'title': 'Beachfront Resort',
      'category': 'Lodge',
      'location': 'Durban Coast',
      'availableCount': 5,
      'price': 'R2,850/night',
      'imageUrl': 'https://images.unsplash.com/photo-1566073771259-6a8506099945',
    },
    {
      'title': 'Mountain View Villa',
      'category': 'Holiday Home',
      'location': 'Drakensberg',
      'availableCount': 2,
      'price': 'R3,200/night',
      'imageUrl': 'https://images.unsplash.com/photo-1613490493576-7fde63acd811',
    },
    {
      'title': 'Luxury Hotel Suite',
      'category': 'Flat',
      'location': 'Cape Town CBD',
      'availableCount': 1,
      'price': 'R2,950/night',
      'imageUrl': 'https://images.unsplash.com/photo-1578683010236-d716f9a3f461',
    },
    {
      'title': 'Cozy Bachelor Pad',
      'category': 'Bachelor',
      'location': 'Johannesburg',
      'availableCount': 3,
      'price': 'R1,850/night',
      'imageUrl': 'https://images.unsplash.com/photo-1522708323590-d24dbb6b0267',
    },
    {
      'title': 'Elegant Guest House',
      'category': 'Guest House',
      'location': 'Stellenbosch',
      'availableCount': 4,
      'price': 'R2,450/night',
      'imageUrl': 'https://images.unsplash.com/photo-1560448204-e02f11c3d0e2',
    },
    {
      'title': 'Modern City Flat',
      'category': 'Flat',
      'location': 'Sandton',
      'availableCount': 2,
      'price': 'R3,100/night',
      'imageUrl': 'https://images.unsplash.com/photo-1568605114967-8130f3a36994',
    },
    {
      'title': 'Safari Lodge',
      'category': 'Lodge',
      'location': 'Kruger Park',
      'availableCount': 6,
      'price': 'R4,200/night',
      'imageUrl': 'https://images.unsplash.com/photo-1564501049412-61c2a3083791',
    },
    {
      'title': 'Wine Estate Cottage',
      'category': 'Holiday Home',
      'location': 'Franschhoek',
      'availableCount': 1,
      'price': 'R3,750/night',
      'imageUrl': 'https://images.unsplash.com/photo-1449824913935-59a10b8d2000',
    },
  ];
  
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
      // Extract price from strings like "R2,850/night"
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
                                        hintText: 'Search accommodations, location...',
                                        border: InputBorder.none,
                                        hintStyle: TextStyle(
                                          color: Colors.grey[500],
                                          fontSize: 16,
                                          fontWeight: FontWeight.w400,
                                        ),
                                      ),
                                    )
                                  : Text(
                                      'Search accommodations, location...',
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
                                    if (newValue == 'Long Stay') {
                                      Navigator.pushReplacement(
                                        context,
                                        MaterialPageRoute(
                                          builder: (context) => const LongStayScreen(),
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
                                        'Price Range',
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
                                    min: 500,
                                    max: 8000,
                                    divisions: 15,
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
                                        'R500',
                                        style: TextStyle(
                                          fontSize: 12,
                                          color: Colors.grey[600],
                                        ),
                                      ),
                                      Text(
                                        'R8000',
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
                child: _filteredProperties.isEmpty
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
                              'Try selecting a different category',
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
                            isLongStay: false,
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
              // Already on Discover (Short Stay screen)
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