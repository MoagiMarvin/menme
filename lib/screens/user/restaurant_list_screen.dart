import 'package:flutter/material.dart';
import '../../widgets/category_button.dart';
import 'accommodation_search_screen.dart';
import 'short_stay_screen.dart';
import 'restaurant_details_screen.dart';
import 'reservation_form_screen.dart';

class RestaurantListScreen extends StatefulWidget {
  const RestaurantListScreen({super.key});

  @override
  State<RestaurantListScreen> createState() => _RestaurantListScreenState();
}

class _RestaurantListScreenState extends State<RestaurantListScreen> {
  // Options for dropdown
  final List<String> _options = ['Long Stay', 'Short Stay', 'Restaurants'];
  String _selectedOption = 'Restaurants'; // Default for this screen
  
  // Category and filter state
  String _selectedCategory = '';
  final List<String> _categories = ['Fine Dining', 'Casual Dining', 'Cafe'];
  bool _showBuffetOnly = false;
  String _selectedBudget = '';
  final List<String> _budgetRanges = ['Budget', 'Mid-Range', 'Expensive'];
  
  // Search bar state
  bool _isSearchExpanded = false;
  final TextEditingController _searchController = TextEditingController();
  final FocusNode _searchFocusNode = FocusNode();
  double _priceRangeMin = 100;
  double _priceRangeMax = 800;
  
  // Mock restaurant data
  final List<Map<String, dynamic>> _allRestaurants = [
    {
      'name': 'Bolivia Lodge Restaurant',
      'category': 'Fine Dining',
      'location': 'Polokwane',
      'priceRange': 'Expensive',
      'rating': 4.8,
      'hasBuffet': true,
      'price': 'R450-650 per person',
      'imageUrl': 'https://images.unsplash.com/photo-1414235077428-338989a2e8c0',
      'features': ['Buffet Available', 'Wine Selection', 'Outdoor Seating']
    },
    {
      'name': 'Mountain View Fine Dining',
      'category': 'Fine Dining',
      'location': 'Drakensberg',
      'priceRange': 'Expensive',
      'rating': 4.9,
      'hasBuffet': false,
      'price': 'R500-750 per person',
      'imageUrl': 'https://images.unsplash.com/photo-1565299624946-b28f40a0ca4b',
      'features': ['Chef Special', 'Mountain Views', 'Wine Pairing']
    },
    {
      'name': 'Safari Lodge Boma',
      'category': 'Casual Dining',
      'location': 'Kruger Area',
      'priceRange': 'Mid-Range',
      'rating': 4.6,
      'hasBuffet': true,
      'price': 'R280-420 per person',
      'imageUrl': 'https://images.unsplash.com/photo-1551218808-94e220e084d2',
      'features': ['Buffet Available', 'Traditional Braai', 'Live Entertainment']
    },
    {
      'name': 'Vineyard Bistro',
      'category': 'Casual Dining',
      'location': 'Stellenbosch',
      'priceRange': 'Mid-Range',
      'rating': 4.4,
      'hasBuffet': false,
      'price': 'R220-350 per person',
      'imageUrl': 'https://images.unsplash.com/photo-1517248135467-4c7edcad34c4',
      'features': ['Wine Tasting', 'Farm-to-Table', 'Vineyard Views']
    },
    {
      'name': 'Hotel Breakfast Buffet',
      'category': 'Casual Dining',
      'location': 'Cape Town',
      'priceRange': 'Budget',
      'rating': 4.2,
      'hasBuffet': true,
      'price': 'R180-250 per person',
      'imageUrl': 'https://images.unsplash.com/photo-1546833999-b9f581a1996d',
      'features': ['Buffet Available', 'All Day Dining', 'Family Friendly']
    },
    {
      'name': 'Artisan Coffee House',
      'category': 'Cafe',
      'location': 'Johannesburg',
      'priceRange': 'Budget',
      'rating': 4.3,
      'hasBuffet': false,
      'price': 'R80-150 per person',
      'imageUrl': 'https://images.unsplash.com/photo-1559925393-8be0ec4767c8',
      'features': ['Specialty Coffee', 'Fresh Pastries', 'WiFi Available']
    },
    {
      'name': 'Lodge Breakfast Cafe',
      'category': 'Cafe',
      'location': 'Garden Route',
      'priceRange': 'Budget',
      'rating': 4.1,
      'hasBuffet': true,
      'price': 'R120-180 per person',
      'imageUrl': 'https://images.unsplash.com/photo-1554118811-1e0d58224f24',
      'features': ['Buffet Available', 'Ocean Views', 'Fresh Seafood']
    },
    {
      'name': 'Estate Fine Dining',
      'category': 'Fine Dining',
      'location': 'Franschhoek',
      'priceRange': 'Expensive',
      'rating': 4.7,
      'hasBuffet': false,
      'price': 'R550-800 per person',
      'imageUrl': 'https://images.unsplash.com/photo-1544148103-0773bf10d330',
      'features': ['Tasting Menu', 'Award Winning', 'Private Dining']
    },
  ];
  
  // Get filtered restaurants
  List<Map<String, dynamic>> get _filteredRestaurants {
    var filtered = _allRestaurants;
    
    // Filter by category
    if (_selectedCategory.isNotEmpty) {
      filtered = filtered.where((restaurant) => restaurant['category'] == _selectedCategory).toList();
    }
    
    // Filter by buffet
    if (_showBuffetOnly) {
      filtered = filtered.where((restaurant) => restaurant['hasBuffet'] == true).toList();
    }
    
    // Filter by budget
    if (_selectedBudget.isNotEmpty) {
      filtered = filtered.where((restaurant) => restaurant['priceRange'] == _selectedBudget).toList();
    }
    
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
                      color: const Color(0xFF4F6CAD).withOpacity(_isSearchExpanded ? 0.15 : 0.1),
                      blurRadius: _isSearchExpanded ? 25 : 20,
                      offset: Offset(0, _isSearchExpanded ? 10 : 8), // <-- removed 'const'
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
                                color: const Color(0xFF4F6CAD).withOpacity(0.1),
                                borderRadius: BorderRadius.circular(12),
                              ),
                              child: const Icon(
                                Icons.search_rounded,
                                color: Color(0xFF4F6CAD),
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
                                        hintText: 'Search restaurants, cuisine...',
                                        border: InputBorder.none,
                                        hintStyle: TextStyle(
                                          color: Colors.grey[500],
                                          fontSize: 16,
                                          fontWeight: FontWeight.w400,
                                        ),
                                      ),
                                    )
                                  : Text(
                                      'Search restaurants, cuisine...',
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
                            
                            // Navigation dropdown (always visible)
                            if (!_isSearchExpanded) ...[
                              const SizedBox(width: 8),
                              Container(
                                padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                                decoration: BoxDecoration(
                                  color: const Color(0xFF4F6CAD),
                                  borderRadius: BorderRadius.circular(12),
                                  boxShadow: [
                                    BoxShadow(
                                      color: const Color(0xFF4F6CAD).withOpacity(0.3),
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
                                          builder: (context) => const AccommodationSearchScreen(),
                                        ),
                                      );
                                    } else if (newValue == 'Short Stay') {
                                      Navigator.pushReplacement(
                                        context,
                                        MaterialPageRoute(
                                          builder: (context) => const ShortStayScreen(),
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
                                            color: Color(0xFF4F6CAD),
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
                            // Filter chips row
                            Row(
                              children: [
                                // Buffet filter
                                Expanded(
                                  child: GestureDetector(
                                    onTap: () {
                                      setState(() {
                                        _showBuffetOnly = !_showBuffetOnly;
                                      });
                                    },
                                    child: Container(
                                      padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 16),
                                      decoration: BoxDecoration(
                                        color: _showBuffetOnly ? const Color(0xFF4F6CAD) : Colors.grey[50],
                                        borderRadius: BorderRadius.circular(12),
                                        border: Border.all(
                                          color: _showBuffetOnly ? const Color(0xFF4F6CAD) : Colors.grey[300]!,
                                        ),
                                      ),
                                      child: Row(
                                        mainAxisAlignment: MainAxisAlignment.center,
                                        children: [
                                          Icon(
                                            Icons.restaurant_rounded,
                                            size: 18,
                                            color: _showBuffetOnly ? Colors.white : Colors.grey[600],
                                          ),
                                          const SizedBox(width: 6),
                                          Text(
                                            'Buffet',
                                            style: TextStyle(
                                              color: _showBuffetOnly ? Colors.white : Colors.grey[700],
                                              fontWeight: FontWeight.w600,
                                              fontSize: 14,
                                            ),
                                          ),
                                        ],
                                      ),
                                    ),
                                  ),
                                ),
                                
                                const SizedBox(width: 12),
                                
                                // Budget filter dropdown
                                Expanded(
                                  child: Container(
                                    padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
                                    decoration: BoxDecoration(
                                      color: _selectedBudget.isNotEmpty ? Colors.green : Colors.grey[50],
                                      borderRadius: BorderRadius.circular(12),
                                      border: Border.all(
                                        color: _selectedBudget.isNotEmpty ? Colors.green : Colors.grey[300]!,
                                      ),
                                    ),
                                    child: DropdownButton<String>(
                                      value: _selectedBudget.isEmpty ? null : _selectedBudget,
                                      hint: Row(
                                        mainAxisAlignment: MainAxisAlignment.center,
                                        children: [
                                          Icon(Icons.attach_money_rounded, size: 18, color: Colors.grey[600]),
                                          const SizedBox(width: 6),
                                          Text(
                                            'Budget',
                                            style: TextStyle(
                                              color: Colors.grey[700],
                                              fontWeight: FontWeight.w600,
                                              fontSize: 14,
                                            ),
                                          ),
                                        ],
                                      ),
                                      icon: Icon(
                                        Icons.keyboard_arrow_down_rounded,
                                        color: _selectedBudget.isNotEmpty ? Colors.white : Colors.grey[600],
                                        size: 18,
                                      ),
                                      underline: const SizedBox.shrink(),
                                      isExpanded: true,
                                      dropdownColor: Colors.white,
                                      borderRadius: BorderRadius.circular(12),
                                      style: TextStyle(
                                        color: _selectedBudget.isNotEmpty ? Colors.white : Colors.grey[700],
                                        fontWeight: FontWeight.w600,
                                        fontSize: 14,
                                      ),
                                      onChanged: (String? value) {
                                        setState(() {
                                          _selectedBudget = value ?? '';
                                        });
                                      },
                                      items: _budgetRanges.map((String budget) {
                                        return DropdownMenuItem<String>(
                                          value: budget,
                                          child: Row(
                                            children: [
                                              Icon(
                                                budget == 'Budget' ? Icons.attach_money_rounded :
                                                budget == 'Mid-Range' ? Icons.payments_rounded :
                                                Icons.diamond_rounded,
                                                size: 18,
                                                color: Colors.grey[600],
                                              ),
                                              const SizedBox(width: 8),
                                              Text(budget),
                                            ],
                                          ),
                                        );
                                      }).toList(),
                                    ),
                                  ),
                                ),
                              ],
                            ),
                            
                            const SizedBox(height: 16),
                            
                            // Price range slider
                            Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Row(
                                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                  children: [
                                    const Text(
                                      'Price Range',
                                      style: TextStyle(
                                        fontWeight: FontWeight.w600,
                                        fontSize: 14,
                                        color: Colors.grey,
                                      ),
                                    ),
                                    Text(
                                      'R${_priceRangeMin.round()} - R${_priceRangeMax.round()}',
                                      style: const TextStyle(
                                        fontWeight: FontWeight.w600,
                                        fontSize: 14,
                                        color: Color(0xFF4F6CAD),
                                      ),
                                    ),
                                  ],
                                ),
                                const SizedBox(height: 8),
                                RangeSlider(
                                  values: RangeValues(_priceRangeMin, _priceRangeMax),
                                  min: 50,
                                  max: 1000,
                                  divisions: 19,
                                  activeColor: const Color(0xFF4F6CAD),
                                  onChanged: (RangeValues values) {
                                    setState(() {
                                      _priceRangeMin = values.start;
                                      _priceRangeMax = values.end;
                                    });
                                  },
                                ),
                              ],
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
              
              // Restaurant listings
              Expanded(
                child: _filteredRestaurants.isEmpty
                    ? Center(
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Icon(
                              Icons.restaurant_outlined,
                              size: 64,
                              color: Colors.grey[400],
                            ),
                            const SizedBox(height: 16),
                            Text(
                              'No restaurants found',
                              style: TextStyle(
                                fontSize: 18,
                                fontWeight: FontWeight.w600,
                                color: Colors.grey[600],
                              ),
                            ),
                            const SizedBox(height: 8),
                            Text(
                              'Try adjusting your filters',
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
                        itemCount: _filteredRestaurants.length,
                        separatorBuilder: (context, index) => const SizedBox(height: 15),
                        itemBuilder: (context, index) {
                          final restaurant = _filteredRestaurants[index];
                          return _buildRestaurantCard(
                            context: context,
                            name: restaurant['name'],
                            cuisine: restaurant['category'],
                            rating: restaurant['rating'].toDouble(),
                            priceRange: restaurant['priceRange'],
                            imageUrl: restaurant['imageUrl'],
                            description: restaurant['features'].join(' • '),
                            address: restaurant['location'],
                            operatingHours: "Open daily",
                            phone: "+27 11 123 4567",
                            price: restaurant['price'],
                            hasBuffet: restaurant['hasBuffet'],
                          );
                        },
                      ),
              ),
            ],
          ),
        ),
      ),
      bottomNavigationBar: BottomNavigationBar(
        selectedItemColor: Colors.blue,
        unselectedItemColor: Colors.grey,
        showUnselectedLabels: true,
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
  
  Widget _buildRestaurantCard({
    required BuildContext context,
    required String name,
    required String cuisine,
    required double rating,
    required String priceRange,
    required String imageUrl,
    required String description,
    required String address,
    required String operatingHours,
    required String phone,
    String? price,
    bool? hasBuffet,
  }) {
    // Create restaurant data map to pass to details screen
    final Map<String, dynamic> restaurantData = {
      'name': name,
      'cuisineType': cuisine,
      'rating': rating,
      'imageUrl': imageUrl,
      'description': description,
      'address': address,
      'operatingHours': operatingHours,
      'phone': phone,
      'reservationsAccepted': true,
      'takeoutAvailable': true,
      'deliveryAvailable': cuisine != 'Fine Dining',
      'alcoholServed': true,
      'seatingCapacity': 50,
    };

    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(15),
        boxShadow: [
          BoxShadow(
            color: Colors.grey.withOpacity(0.2),
            blurRadius: 5,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Restaurant image
          ClipRRect(
            borderRadius: const BorderRadius.only(
              topLeft: Radius.circular(15),
              topRight: Radius.circular(15),
            ),
            child: Image.network(
              imageUrl,
              height: 150,
              width: double.infinity,
              fit: BoxFit.cover,
            ),
          ),
          
          Padding(
            padding: const EdgeInsets.all(12.0),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      name,
                      style: const TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    Text(
                      priceRange,
                      style: const TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 5),
                Row(
                  children: [
                    Text(
                      cuisine,
                      style: TextStyle(
                        fontSize: 14,
                        color: Colors.grey[600],
                      ),
                    ),
                    if (hasBuffet == true) ...[
                      const SizedBox(width: 8),
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                        decoration: BoxDecoration(
                          color: const Color(0xFF4F6CAD).withOpacity(0.1),
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: const Text(
                          'Buffet',
                          style: TextStyle(
                            fontSize: 12,
                            fontWeight: FontWeight.w600,
                            color: Color(0xFF4F6CAD),
                          ),
                        ),
                      ),
                    ],
                  ],
                ),
                if (price != null) ...[
                  const SizedBox(height: 4),
                  Text(
                    price!,
                    style: TextStyle(
                      fontSize: 13,
                      color: Colors.grey[500],
                      fontStyle: FontStyle.italic,
                    ),
                  ),
                ],
                const SizedBox(height: 8),
                Row(
                  children: [
                    Icon(
                      Icons.location_on,
                      color: Colors.grey[600],
                      size: 16,
                    ),
                    const SizedBox(width: 5),
                    Text(
                      address,
                      style: TextStyle(
                        fontSize: 14,
                        color: Colors.grey[600],
                      ),
                    ),
                  ],
                ),
                
                const SizedBox(height: 15),
                
                // Action buttons
                Row(
                  children: [
                    // View Details Button
                    Expanded(
                      child: ElevatedButton(
                        onPressed: () {
                          Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (context) => RestaurantDetailsScreen(
                                restaurantData: restaurantData,
                              ),
                            ),
                          );
                        },
                        style: ElevatedButton.styleFrom(
                          backgroundColor: const Color(0xFF4F6CAD),
                          foregroundColor: Colors.white,
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(8),
                          ),
                        ),
                        child: const Text('View'),
                      ),
                    ),
                    const SizedBox(width: 10),
                    // Reserve Button
                    Expanded(
                      child: ElevatedButton(
                        onPressed: () {
                          Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (context) => const ReservationFormScreen(),
                            ),
                          );
                        },
                        style: ElevatedButton.styleFrom(
                          backgroundColor: Colors.green,
                          foregroundColor: Colors.white,
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(8),
                          ),
                        ),
                        child: const Text('Reserve'),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}