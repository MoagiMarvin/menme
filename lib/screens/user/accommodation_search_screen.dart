import 'package:flutter/material.dart';
import 'short_stay_screen.dart';
import 'restaurant_list_screen.dart';
import '../../widgets/category_button.dart';
import '../../widgets/accommodation_card.dart';
import '../../theme/app_theme.dart';
import '../../widgets/theme_switcher.dart';

class AccommodationSearchScreen extends StatefulWidget {
  const AccommodationSearchScreen({super.key});

  @override
  State<AccommodationSearchScreen> createState() => _AccommodationSearchScreenState();
}

class _AccommodationSearchScreenState extends State<AccommodationSearchScreen> {
  // Options for dropdown
  final List<String> _options = ['Long Stay', 'Short Stay', 'Restaurants'];
  String _selectedOption = 'Long Stay'; // Default selection
  
  // Category filter state
  String _selectedCategory = '';
  final List<String> _categories = ['Bachelor', 'Single', 'House', 'Apartment'];
  
  // Sample accommodation data with types for filtering
  final List<Map<String, dynamic>> _allAccommodations = [
    {
      'title': 'Modern Bachelor Pad',
      'type': 'Bachelor',
      'rating': 4.2,
      'location': 'Polokwane Central',
      'availability': 'Available Immediately',
      'availableCount': 6,
      'price': 'R2,500/month',
      'imageUrl': 'https://images.unsplash.com/photo-1522708323590-d24dbb6b0267',
    },
    {
      'title': 'Cozy Bachelor Room',
      'type': 'Bachelor',
      'rating': 4.0,
      'location': 'University Area',
      'availability': 'Available from August',
      'availableCount': 3,
      'price': 'R2,000/month',
      'imageUrl': 'https://images.unsplash.com/photo-1560448204-e02f11c3d0e2',
    },
    {
      'title': 'Single Room Near Campus',
      'type': 'Single',
      'rating': 4.3,
      'location': 'Bendor',
      'availability': 'Available Immediately',
      'availableCount': 1,
      'price': 'R1,800/month',
      'imageUrl': 'https://images.unsplash.com/photo-1568605114967-8130f3a36994',
    },
    {
      'title': 'Luxury Single Room',
      'type': 'Single',
      'rating': 4.7,
      'location': 'Ivy Park',
      'availability': 'Available from July',
      'availableCount': 2,
      'price': 'R2,200/month',
      'imageUrl': 'https://images.unsplash.com/photo-1505693416388-ac5ce068fe85',
    },
    {
      'title': 'Spacious Family House',
      'type': 'House',
      'rating': 4.8,
      'location': 'Florapark',
      'availability': 'Available from September',
      'availableCount': 8,
      'price': 'R8,500/month',
      'imageUrl': 'https://images.unsplash.com/photo-1570129477492-45c003edd2be',
    },
    {
      'title': 'Modern 2-Bedroom Apartment',
      'type': 'Apartment',
      'rating': 4.5,
      'location': 'CBD',
      'availability': 'Available Immediately',
      'availableCount': 4,
      'price': 'R5,200/month',
      'imageUrl': 'https://images.unsplash.com/photo-1545324418-cc1a3fa10c00',
    },
  ];
  
  // Filtered accommodations based on selected category
  List<Map<String, dynamic>> get _filteredAccommodations {
    if (_selectedCategory.isEmpty) {
      return _allAccommodations;
    }
    return _allAccommodations.where((accommodation) => 
      accommodation['type'] == _selectedCategory
    ).toList();
  }
  
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppTheme.backgroundColor,
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(16.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Beautiful modern search bar with dropdown
              Container(
                decoration: BoxDecoration(
                  color: AppTheme.cardBackground,
                  borderRadius: BorderRadius.circular(20),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.grey.withOpacity(0.1),
                      blurRadius: 20,
                      offset: const Offset(0, 8),
                      spreadRadius: 0,
                    ),
                  ],
                ),
                child: Row(
                  children: [
                    // Search icon with beautiful background
                    Container(
                      margin: const EdgeInsets.all(8),
                      padding: const EdgeInsets.all(12),
                      decoration: BoxDecoration(
                        color: AppTheme.primaryLight,
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: Icon(
                        Icons.search_rounded,
                        color: AppTheme.primaryColor,
                        size: 24,
                      ),
                    ),
                    // Search input field
                    Expanded(
                      child: Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 8),
                        child: TextField(
                          style: TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.w500,
                            color: AppTheme.textPrimary,
                          ),
                          decoration: InputDecoration(
                            hintText: _getSearchHint(),
                            border: InputBorder.none,
                            hintStyle: TextStyle(
                              color: Colors.grey[500],
                              fontSize: 16,
                              fontWeight: FontWeight.w400,
                            ),
                          ),
                        ),
                      ),
                    ),
                    // Modern dropdown with better styling
                    Container(
                      margin: const EdgeInsets.all(8),
                      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                      decoration: BoxDecoration(
                        color: AppTheme.primaryColor,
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
                            Navigator.push(
                              context,
                              MaterialPageRoute(
                                builder: (context) => const ShortStayScreen(),
                              ),
                            );
                          } else if (newValue == 'Restaurants') {
                            Navigator.push(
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
              
              // Accommodation listings - now with real filtering!
              Expanded(
                child: _filteredAccommodations.isEmpty
                  ? Center(
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Icon(
                            Icons.search_off,
                            size: 64,
                            color: Colors.grey[400],
                          ),
                          const SizedBox(height: 16),
                          Text(
                            'No ${_selectedCategory.toLowerCase()} accommodations found',
                            style: TextStyle(
                              fontSize: 18,
                              color: Colors.grey[600],
                              fontWeight: FontWeight.w500,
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
                  : ListView.builder(
                      itemCount: _filteredAccommodations.length,
                      itemBuilder: (context, index) {
                        final accommodation = _filteredAccommodations[index];
                        return Padding(
                          padding: const EdgeInsets.only(bottom: 15),
                          child: AccommodationCard(
                            title: accommodation['title'],
                            rating: accommodation['rating'].toDouble(),
                            location: accommodation['location'],
                            availableCount: accommodation['availableCount'],
                            price: accommodation['price'],
                            imageUrl: accommodation['imageUrl'],
                            isLongStay: true,
                          ),
                        );
                      },
                    ),
              ),
            ],
          ),
        ),
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: () {
          showModalBottomSheet(
            context: context,
            backgroundColor: Colors.transparent,
            builder: (context) => ThemeSwitcher(
              onThemeChanged: () {
                setState(() {}); // Refresh UI with new theme
              },
            ),
          );
        },
        backgroundColor: AppTheme.primaryColor,
        child: const Icon(
          Icons.palette,
          color: Colors.white,
        ),
      ),
      bottomNavigationBar: BottomNavigationBar(
        selectedItemColor: AppTheme.primaryColor,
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
  
  // Helper method to get search hint based on selected option
  String _getSearchHint() {
    switch (_selectedOption) {
      case 'Long Stay':
        return 'Search long-term accommodations...';
      case 'Short Stay':
        return 'Search resorts and short stays...';
      case 'Restaurants':
        return 'Search restaurants...';
      default:
        return 'Search...';
    }
  }
}