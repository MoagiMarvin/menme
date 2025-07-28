import 'package:flutter/material.dart';
import '../../widgets/accommodation_card.dart';
import '../../widgets/category_button.dart';
import 'accommodation_search_screen.dart';
import 'restaurant_list_screen.dart';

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
              // Beautiful modern search bar with dropdown
              Container(
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(20),
                  boxShadow: [
                    BoxShadow(
                      color: const Color(0xFF4F6CAD).withOpacity(0.1),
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
                        color: const Color(0xFF4F6CAD).withOpacity(0.1),
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: const Icon(
                        Icons.search_rounded,
                        color: Color(0xFF4F6CAD),
                        size: 24,
                      ),
                    ),
                    // Search input field
                    Expanded(
                      child: Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 8),
                        child: TextField(
                          style: const TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.w500,
                            color: Color(0xFF2D3142),
                          ),
                          decoration: InputDecoration(
                            hintText: 'Search resorts and short stays...',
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
                child: ListView(
                  children: const [
                    AccommodationCard(
                      title: "Beachfront Resort",
                      rating: 4.9,
                      location: "Coastal Area",
                      availableCount: 5,
                      price: "\$150/night",
                      imageUrl: "https://images.unsplash.com/photo-1566073771259-6a8506099945",
                      isLongStay: false,
                    ),
                    SizedBox(height: 15),
                    AccommodationCard(
                      title: "Mountain View Villa",
                      rating: 4.7,
                      location: "Highland Resort",
                      availableCount: 2,
                      price: "\$200/night",
                      imageUrl: "https://images.unsplash.com/photo-1613490493576-7fde63acd811",
                      isLongStay: false,
                    ),
                    SizedBox(height: 15),
                    AccommodationCard(
                      title: "Luxury Hotel Suite",
                      rating: 4.6,
                      location: "City Center",
                      availableCount: 1,
                      price: "\$180/night",
                      imageUrl: "https://images.unsplash.com/photo-1578683010236-d716f9a3f461",
                      isLongStay: false,
                    ),
                  ],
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
}