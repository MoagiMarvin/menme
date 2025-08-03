import 'package:flutter/material.dart';
import '../../widgets/feature_item.dart';
import '../../widgets/rule_item.dart';

class ShortStayDetailsPage extends StatefulWidget {
  final String title;
  final double rating;
  final String location;
  final String availability;
  final String price;
  final String imageUrl;

  const ShortStayDetailsPage({
    super.key,
    required this.title,
    required this.rating,
    required this.location,
    required this.availability,
    required this.price,
    required this.imageUrl,
  });

  @override
  State<ShortStayDetailsPage> createState() => _ShortStayDetailsPageState();
}

class _ShortStayDetailsPageState extends State<ShortStayDetailsPage> {
  bool _showFullDescription = false;
  bool _showAllAmenities = false;
  bool _showAllRules = false;
  
  // Date selection
  DateTime? _checkInDate;
  DateTime? _checkOutDate;
  int _numberOfNights = 0;

  // Calculate nights and total price
  void _calculateStay() {
    if (_checkInDate != null && _checkOutDate != null) {
      setState(() {
        _numberOfNights = _checkOutDate!.difference(_checkInDate!).inDays;
      });
    }
  }

  // Extract price number from price string (e.g., "R500/night" -> 500)
  double _getPricePerNight() {
    final RegExp priceRegex = RegExp(r'R(\d{1,3}(?:,\d{3})*)');
    final match = priceRegex.firstMatch(widget.price);
    if (match != null) {
      final priceString = match.group(1)!.replaceAll(',', '');
      return double.parse(priceString);
    }
    return 0.0;
  }

  // Calculate total cost
  double _getTotalCost() {
    return _getPricePerNight() * _numberOfNights;
  }

  // Show date picker
  Future<void> _selectDate(BuildContext context, bool isCheckIn) async {
    final DateTime? picked = await showDatePicker(
      context: context,
      initialDate: DateTime.now(),
      firstDate: DateTime.now(),
      lastDate: DateTime.now().add(const Duration(days: 365)),
    );
    if (picked != null) {
      setState(() {
        if (isCheckIn) {
          _checkInDate = picked;
          // Reset checkout if it's before new checkin
          if (_checkOutDate != null && _checkOutDate!.isBefore(_checkInDate!)) {
            _checkOutDate = null;
            _numberOfNights = 0;
          }
        } else {
          if (_checkInDate != null && picked.isAfter(_checkInDate!)) {
            _checkOutDate = picked;
          }
        }
        _calculateStay();
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: CustomScrollView(
        slivers: [
          // App bar with image
          SliverAppBar(
            expandedHeight: 300,
            pinned: true,
            flexibleSpace: FlexibleSpaceBar(
              background: Stack(
                fit: StackFit.expand,
                children: [
                  Image.network(
                    widget.imageUrl,
                    fit: BoxFit.cover,
                  ),
                  // Gradient overlay for better text visibility
                  Container(
                    decoration: BoxDecoration(
                      gradient: LinearGradient(
                        begin: Alignment.topCenter,
                        end: Alignment.bottomCenter,
                        colors: [
                          Colors.black.withOpacity(0.4),
                          Colors.transparent,
                          Colors.black.withOpacity(0.4),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
            ),
            leading: IconButton(
              icon: Container(
                padding: const EdgeInsets.all(8),
                decoration: BoxDecoration(
                  color: Colors.white.withOpacity(0.8),
                  shape: BoxShape.circle,
                ),
                child: const Icon(Icons.arrow_back, color: Colors.black),
              ),
              onPressed: () => Navigator.pop(context),
            ),
            actions: [
              IconButton(
                icon: Container(
                  padding: const EdgeInsets.all(8),
                  decoration: BoxDecoration(
                    color: Colors.white.withOpacity(0.8),
                    shape: BoxShape.circle,
                  ),
                  child: const Icon(Icons.favorite_border, color: Colors.black),
                ),
                onPressed: () {},
              ),
              IconButton(
                icon: Container(
                  padding: const EdgeInsets.all(8),
                  decoration: BoxDecoration(
                    color: Colors.white.withOpacity(0.8),
                    shape: BoxShape.circle,
                  ),
                  child: const Icon(Icons.share, color: Colors.black),
                ),
                onPressed: () {},
              ),
              const SizedBox(width: 8),
            ],
          ),
          
          // Content
          SliverToBoxAdapter(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Padding(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      // Title and Price Row
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  widget.title,
                                  style: const TextStyle(
                                    fontSize: 26,
                                    fontWeight: FontWeight.bold,
                                    color: Color(0xFF1A1A1A),
                                    letterSpacing: -0.5,
                                  ),
                                ),
                                const SizedBox(height: 8),
                                Row(
                                  children: [
                                    Container(
                                      padding: const EdgeInsets.all(6),
                                      decoration: BoxDecoration(
                                        color: const Color(0xFF4F6CAD).withOpacity(0.1),
                                        borderRadius: BorderRadius.circular(8),
                                      ),
                                      child: const Icon(
                                        Icons.location_on_rounded,
                                        color: Color(0xFF4F6CAD),
                                        size: 16,
                                      ),
                                    ),
                                    const SizedBox(width: 8),
                                    Text(
                                      widget.location,
                                      style: const TextStyle(
                                        fontSize: 16,
                                        fontWeight: FontWeight.w500,
                                        color: Color(0xFF666666),
                                      ),
                                    ),
                                  ],
                                ),
                              ],
                            ),
                          ),
                          const SizedBox(width: 16),
                          Column(
                            crossAxisAlignment: CrossAxisAlignment.end,
                            children: [
                              Text(
                                widget.price,
                                style: const TextStyle(
                                  fontSize: 24,
                                  fontWeight: FontWeight.bold,
                                  color: Color(0xFF4F6CAD),
                                ),
                              ),
                              const SizedBox(height: 4),
                              Container(
                                padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                                decoration: BoxDecoration(
                                  color: Colors.green.withOpacity(0.1),
                                  borderRadius: BorderRadius.circular(20),
                                ),
                                child: Text(
                                  widget.availability,
                                  style: const TextStyle(
                                    fontSize: 12,
                                    fontWeight: FontWeight.w600,
                                    color: Colors.green,
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ],
                      ),
                      
                      const SizedBox(height: 24),
                      
                      // Landlord Info and Actions
                      Container(
                        padding: const EdgeInsets.all(16),
                        decoration: BoxDecoration(
                          color: Colors.grey[50],
                          borderRadius: BorderRadius.circular(16),
                          border: Border.all(color: Colors.grey[200]!),
                        ),
                        child: Row(
                          children: [
                            // Clickable Landlord Profile Picture
                            GestureDetector(
                              onTap: () {
                                // Navigate to landlord profile
                                ScaffoldMessenger.of(context).showSnackBar(
                                  const SnackBar(
                                    content: Text('Opening landlord profile...'),
                                    duration: Duration(seconds: 1),
                                  ),
                                );
                              },
                              child: Container(
                                width: 60,
                                height: 60,
                                decoration: BoxDecoration(
                                  color: const Color(0xFF4F6CAD),
                                  borderRadius: BorderRadius.circular(30),
                                  image: const DecorationImage(
                                    image: NetworkImage('https://images.unsplash.com/photo-1507003211169-0a1dd7228f2d?w=100&h=100&fit=crop&crop=face'),
                                    fit: BoxFit.cover,
                                  ),
                                  border: Border.all(
                                    color: const Color(0xFF4F6CAD),
                                    width: 2,
                                  ),
                                ),
                              ),
                            ),
                            const SizedBox(width: 16),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  const Text(
                                    'Hosted by Sarah',
                                    style: TextStyle(
                                      fontSize: 16,
                                      fontWeight: FontWeight.w600,
                                      color: Color(0xFF1A1A1A),
                                    ),
                                  ),
                                  const SizedBox(height: 4),
                                  Text(
                                    'Joined in 2020 • Superhost',
                                    style: TextStyle(
                                      fontSize: 14,
                                      color: Colors.grey[600],
                                    ),
                                  ),
                                ],
                              ),
                            ),
                            // Messaging Button
                            GestureDetector(
                              onTap: () {
                                // Open messaging
                                ScaffoldMessenger.of(context).showSnackBar(
                                  const SnackBar(
                                    content: Text('Opening chat with host...'),
                                    duration: Duration(seconds: 1),
                                  ),
                                );
                              },
                              child: Container(
                                width: 60,
                                height: 60,
                                decoration: BoxDecoration(
                                  color: Colors.green,
                                  borderRadius: BorderRadius.circular(30),
                                  border: Border.all(
                                    color: Colors.green,
                                    width: 2,
                                  ),
                                ),
                                child: const Icon(
                                  Icons.chat_bubble_rounded,
                                  color: Colors.white,
                                  size: 24,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                      
                      const SizedBox(height: 24),
                      
                      // Date Selection Section
                      Container(
                        padding: const EdgeInsets.all(16),
                        decoration: BoxDecoration(
                          color: const Color(0xFF4F6CAD).withOpacity(0.05),
                          borderRadius: BorderRadius.circular(16),
                          border: Border.all(color: const Color(0xFF4F6CAD).withOpacity(0.2)),
                        ),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            const Text(
                              'Select your dates',
                              style: TextStyle(
                                fontSize: 18,
                                fontWeight: FontWeight.bold,
                                color: Color(0xFF1A1A1A),
                              ),
                            ),
                            const SizedBox(height: 16),
                            Row(
                              children: [
                                // Check-in date
                                Expanded(
                                  child: GestureDetector(
                                    onTap: () => _selectDate(context, true),
                                    child: Container(
                                      padding: const EdgeInsets.all(12),
                                      decoration: BoxDecoration(
                                        color: Colors.white,
                                        borderRadius: BorderRadius.circular(12),
                                        border: Border.all(color: Colors.grey[300]!),
                                      ),
                                      child: Column(
                                        crossAxisAlignment: CrossAxisAlignment.start,
                                        children: [
                                          const Text(
                                            'Check-in',
                                            style: TextStyle(
                                              fontSize: 12,
                                              color: Colors.grey,
                                              fontWeight: FontWeight.w500,
                                            ),
                                          ),
                                          const SizedBox(height: 4),
                                          Text(
                                            _checkInDate != null 
                                                ? '${_checkInDate!.day}/${_checkInDate!.month}/${_checkInDate!.year}'
                                                : 'Select date',
                                            style: TextStyle(
                                              fontSize: 16,
                                              fontWeight: FontWeight.w600,
                                              color: _checkInDate != null 
                                                  ? const Color(0xFF1A1A1A)
                                                  : Colors.grey,
                                            ),
                                          ),
                                        ],
                                      ),
                                    ),
                                  ),
                                ),
                                const SizedBox(width: 12),
                                // Check-out date
                                Expanded(
                                  child: GestureDetector(
                                    onTap: () {
                                      if (_checkInDate != null) {
                                        _selectDate(context, false);
                                      } else {
                                        ScaffoldMessenger.of(context).showSnackBar(
                                          const SnackBar(
                                            content: Text('Please select check-in date first'),
                                          ),
                                        );
                                      }
                                    },
                                    child: Container(
                                      padding: const EdgeInsets.all(12),
                                      decoration: BoxDecoration(
                                        color: Colors.white,
                                        borderRadius: BorderRadius.circular(12),
                                        border: Border.all(color: Colors.grey[300]!),
                                      ),
                                      child: Column(
                                        crossAxisAlignment: CrossAxisAlignment.start,
                                        children: [
                                          const Text(
                                            'Check-out',
                                            style: TextStyle(
                                              fontSize: 12,
                                              color: Colors.grey,
                                              fontWeight: FontWeight.w500,
                                            ),
                                          ),
                                          const SizedBox(height: 4),
                                          Text(
                                            _checkOutDate != null 
                                                ? '${_checkOutDate!.day}/${_checkOutDate!.month}/${_checkOutDate!.year}'
                                                : 'Select date',
                                            style: TextStyle(
                                              fontSize: 16,
                                              fontWeight: FontWeight.w600,
                                              color: _checkOutDate != null 
                                                  ? const Color(0xFF1A1A1A)
                                                  : Colors.grey,
                                            ),
                                          ),
                                        ],
                                      ),
                                    ),
                                  ),
                                ),
                              ],
                            ),
                            // Show stay summary
                            if (_numberOfNights > 0) ...[
                              const SizedBox(height: 16),
                              Container(
                                padding: const EdgeInsets.all(12),
                                decoration: BoxDecoration(
                                  color: const Color(0xFF4F6CAD).withOpacity(0.1),
                                  borderRadius: BorderRadius.circular(8),
                                ),
                                child: Row(
                                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                  children: [
                                    Text(
                                      '$_numberOfNights ${_numberOfNights == 1 ? 'night' : 'nights'}',
                                      style: const TextStyle(
                                        fontSize: 16,
                                        fontWeight: FontWeight.w600,
                                        color: Color(0xFF4F6CAD),
                                      ),
                                    ),
                                    Text(
                                      'Total: R${_getTotalCost().toStringAsFixed(0)}',
                                      style: const TextStyle(
                                        fontSize: 18,
                                        fontWeight: FontWeight.bold,
                                        color: Color(0xFF4F6CAD),
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ],
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
                
                // Content sections - all in one scrollable view
                Padding(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      // Description Section - Collapsible
                      const Text(
                        'About this place',
                        style: TextStyle(
                          fontSize: 22,
                          fontWeight: FontWeight.bold,
                          color: Color(0xFF1A1A1A),
                          letterSpacing: -0.3,
                        ),
                      ),
                      const SizedBox(height: 16),
                      
                      // Short description (always visible)
                      Text(
                        'Welcome to this stunning property in ${widget.location}! This beautifully designed space offers the perfect combination of modern comfort and convenience.',
                        style: TextStyle(
                          fontSize: 16,
                          color: Colors.grey[700],
                          height: 1.6,
                          letterSpacing: 0.1,
                        ),
                      ),
                      
                      // Collapsible full description
                      AnimatedCrossFade(
                        firstChild: const SizedBox.shrink(),
                        secondChild: Text(
                          '\n\n✨ Highlights:\n• Fully furnished with contemporary decor\n• High-speed WiFi throughout\n• Prime location with easy access to transport\n• Professional cleaning between stays\n• 24/7 support available\n\nWhether you\'re here for business or leisure, you\'ll find everything you need for a comfortable stay. The space is thoughtfully designed with your comfort in mind.\n\nThe neighborhood is vibrant and safe, with excellent restaurants, cafes, and shopping within walking distance. Public transport is easily accessible, making it convenient to explore the city.',
                          style: TextStyle(
                            fontSize: 16,
                            color: Colors.grey[700],
                            height: 1.6,
                            letterSpacing: 0.1,
                          ),
                        ),
                        crossFadeState: _showFullDescription 
                            ? CrossFadeState.showSecond 
                            : CrossFadeState.showFirst,
                        duration: const Duration(milliseconds: 300),
                      ),
                      
                      const SizedBox(height: 12),
                      
                      // Show more/less button for description
                      GestureDetector(
                        onTap: () {
                          setState(() {
                            _showFullDescription = !_showFullDescription;
                          });
                        },
                        child: Container(
                          padding: const EdgeInsets.symmetric(vertical: 8, horizontal: 12),
                          decoration: BoxDecoration(
                            color: Colors.grey.withOpacity(0.1),
                            borderRadius: BorderRadius.circular(8),
                          ),
                          child: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Text(
                                _showFullDescription ? 'Show less' : 'Read more',
                                style: TextStyle(
                                  color: Colors.grey[700],
                                  fontWeight: FontWeight.w600,
                                  fontSize: 14,
                                ),
                              ),
                              const SizedBox(width: 4),
                              Icon(
                                _showFullDescription 
                                    ? Icons.keyboard_arrow_up_rounded 
                                    : Icons.keyboard_arrow_down_rounded,
                                color: Colors.grey[700],
                                size: 18,
                              ),
                            ],
                          ),
                        ),
                      ),
                      const SizedBox(height: 24),
                      
                      // What this place offers Section - Collapsible
                      const Text(
                        'What this place offers',
                        style: TextStyle(
                          fontSize: 22,
                          fontWeight: FontWeight.bold,
                          color: Color(0xFF1A1A1A),
                          letterSpacing: -0.3,
                        ),
                      ),
                      const SizedBox(height: 16),
                      Container(
                        padding: const EdgeInsets.all(16),
                        decoration: BoxDecoration(
                          color: Colors.grey[50],
                          borderRadius: BorderRadius.circular(12),
                          border: Border.all(color: Colors.grey[200]!),
                        ),
                        child: Column(
                          children: [
                            // Always visible amenities (top 5)
                            const FeatureItem(icon: Icons.wifi_rounded, text: 'High-speed WiFi (100+ Mbps)'),
                            const FeatureItem(icon: Icons.tv_rounded, text: 'Smart TV with streaming services'),
                            const FeatureItem(icon: Icons.kitchen_rounded, text: 'Fully equipped modern kitchen'),
                            const FeatureItem(icon: Icons.local_parking_rounded, text: 'Free dedicated parking space'),
                            const FeatureItem(icon: Icons.ac_unit_rounded, text: 'Climate control & heating'),
                            
                            // Collapsible amenities
                            AnimatedCrossFade(
                              firstChild: const SizedBox.shrink(),
                              secondChild: const Column(
                                children: [
                                  FeatureItem(icon: Icons.local_laundry_service_rounded, text: 'In-unit washer & dryer'),
                                  FeatureItem(icon: Icons.bathtub_rounded, text: 'Private bathroom with hot water'),
                                  FeatureItem(icon: Icons.security_rounded, text: '24/7 security & keyless entry'),
                                  FeatureItem(icon: Icons.cleaning_services_rounded, text: 'Weekly cleaning service'),
                                  FeatureItem(icon: Icons.elevator_rounded, text: 'Elevator access (no stairs)'),
                                  FeatureItem(icon: Icons.balcony_rounded, text: 'Private balcony with view'),
                                  FeatureItem(icon: Icons.fitness_center_rounded, text: 'Gym access included'),
                                ],
                              ),
                              crossFadeState: _showAllAmenities 
                                  ? CrossFadeState.showSecond 
                                  : CrossFadeState.showFirst,
                              duration: const Duration(milliseconds: 300),
                            ),
                            
                            const SizedBox(height: 8),
                            
                            // Show more/less button
                            GestureDetector(
                              onTap: () {
                                setState(() {
                                  _showAllAmenities = !_showAllAmenities;
                                });
                              },
                              child: Container(
                                padding: const EdgeInsets.symmetric(vertical: 8, horizontal: 12),
                                decoration: BoxDecoration(
                                  color: const Color(0xFF4F6CAD).withOpacity(0.1),
                                  borderRadius: BorderRadius.circular(8),
                                ),
                                child: Row(
                                  mainAxisSize: MainAxisSize.min,
                                  children: [
                                    Text(
                                      _showAllAmenities ? 'Show less' : 'Show 7 more amenities',
                                      style: const TextStyle(
                                        color: Color(0xFF4F6CAD),
                                        fontWeight: FontWeight.w600,
                                        fontSize: 14,
                                      ),
                                    ),
                                    const SizedBox(width: 4),
                                    Icon(
                                      _showAllAmenities 
                                          ? Icons.keyboard_arrow_up_rounded 
                                          : Icons.keyboard_arrow_down_rounded,
                                      color: const Color(0xFF4F6CAD),
                                      size: 18,
                                    ),
                                  ],
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                      
                      const SizedBox(height: 32),
                      
                      // House Rules Section - Collapsible
                      const Text(
                        'House Rules',
                        style: TextStyle(
                          fontSize: 22,
                          fontWeight: FontWeight.bold,
                          color: Color(0xFF1A1A1A),
                          letterSpacing: -0.3,
                        ),
                      ),
                      const SizedBox(height: 16),
                      Container(
                        padding: const EdgeInsets.all(16),
                        decoration: BoxDecoration(
                          color: Colors.blue[50],
                          borderRadius: BorderRadius.circular(12),
                          border: Border.all(color: Colors.blue[100]!),
                        ),
                        child: Column(
                          children: [
                            // Always visible rules (top 3)
                            const RuleItem(icon: Icons.smoke_free_rounded, text: 'Smoke-free property'),
                            const RuleItem(icon: Icons.login_rounded, text: 'Check-in: 3:00 PM onwards'),
                            const RuleItem(icon: Icons.logout_rounded, text: 'Check-out: Before 11:00 AM'),
                            
                            // Collapsible rules
                            AnimatedCrossFade(
                              firstChild: const SizedBox.shrink(),
                              secondChild: const Column(
                                children: [
                                  RuleItem(icon: Icons.pets_rounded, text: 'Pet-friendly (contact host first)'),
                                  RuleItem(icon: Icons.volume_off_rounded, text: 'Quiet hours: 10 PM - 8 AM'),
                                  RuleItem(icon: Icons.group_rounded, text: 'Maximum 4 guests'),
                                  RuleItem(icon: Icons.celebration_outlined, text: 'No parties or events'),
                                ],
                              ),
                              crossFadeState: _showAllRules 
                                  ? CrossFadeState.showSecond 
                                  : CrossFadeState.showFirst,
                              duration: const Duration(milliseconds: 300),
                            ),
                            
                            const SizedBox(height: 8),
                            
                            // Show more/less button
                            GestureDetector(
                              onTap: () {
                                setState(() {
                                  _showAllRules = !_showAllRules;
                                });
                              },
                              child: Container(
                                padding: const EdgeInsets.symmetric(vertical: 8, horizontal: 12),
                                decoration: BoxDecoration(
                                  color: Colors.blue.withOpacity(0.1),
                                  borderRadius: BorderRadius.circular(8),
                                ),
                                child: Row(
                                  mainAxisSize: MainAxisSize.min,
                                  children: [
                                    Text(
                                      _showAllRules ? 'Show less' : 'Show 4 more rules',
                                      style: const TextStyle(
                                        color: Colors.blue,
                                        fontWeight: FontWeight.w600,
                                        fontSize: 14,
                                      ),
                                    ),
                                    const SizedBox(width: 4),
                                    Icon(
                                      _showAllRules 
                                          ? Icons.keyboard_arrow_up_rounded 
                                          : Icons.keyboard_arrow_down_rounded,
                                      color: Colors.blue,
                                      size: 18,
                                    ),
                                  ],
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(height: 100), // Extra space for bottom navigation
                    ],
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
      bottomNavigationBar: Container(
        padding: const EdgeInsets.all(20),
        decoration: BoxDecoration(
          color: Colors.white,
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.1),
              blurRadius: 20,
              offset: const Offset(0, -10),
            ),
          ],
        ),
        child: SafeArea(
          child: Row(
            children: [
              // Save to favorites button
              Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  border: Border.all(color: Colors.grey[300]!),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: const Icon(
                  Icons.favorite_border_rounded,
                  color: Color(0xFF4F6CAD),
                  size: 24,
                ),
              ),
              const SizedBox(width: 16),
              // Book now button
              Expanded(
                child: ElevatedButton(
                  onPressed: _numberOfNights > 0 ? () {
                    // Show modern booking confirmation
                    showModalBottomSheet(
                      context: context,
                      backgroundColor: Colors.transparent,
                      builder: (context) => Container(
                        padding: const EdgeInsets.all(24),
                        decoration: const BoxDecoration(
                          color: Colors.white,
                          borderRadius: BorderRadius.only(
                            topLeft: Radius.circular(20),
                            topRight: Radius.circular(20),
                          ),
                        ),
                        child: Column(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Container(
                              width: 40,
                              height: 4,
                              decoration: BoxDecoration(
                                color: Colors.grey[300],
                                borderRadius: BorderRadius.circular(2),
                              ),
                            ),
                            const SizedBox(height: 24),
                            const Text(
                              'Confirm your booking',
                              style: TextStyle(
                                fontSize: 20,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                            const SizedBox(height: 16),
                            Text(
                              '${widget.title}',
                              style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w600),
                              textAlign: TextAlign.center,
                            ),
                            const SizedBox(height: 8),
                            Text(
                              '$_numberOfNights ${_numberOfNights == 1 ? 'night' : 'nights'} • ${widget.price}',
                              style: const TextStyle(fontSize: 14, color: Colors.grey),
                              textAlign: TextAlign.center,
                            ),
                            const SizedBox(height: 12),
                            Container(
                              padding: const EdgeInsets.all(16),
                              decoration: BoxDecoration(
                                color: const Color(0xFF4F6CAD).withOpacity(0.1),
                                borderRadius: BorderRadius.circular(12),
                              ),
                              child: Column(
                                children: [
                                  const Text(
                                    'Total Amount to Pay',
                                    style: TextStyle(
                                      fontSize: 16,
                                      fontWeight: FontWeight.w600,
                                      color: Color(0xFF4F6CAD),
                                    ),
                                  ),
                                  const SizedBox(height: 8),
                                  Text(
                                    'R${_getTotalCost().toStringAsFixed(0)}',
                                    style: const TextStyle(
                                      fontSize: 24,
                                      fontWeight: FontWeight.bold,
                                      color: Color(0xFF4F6CAD),
                                    ),
                                  ),
                                ],
                              ),
                            ),
                            const SizedBox(height: 24),
                            Row(
                              children: [
                                Expanded(
                                  child: TextButton(
                                    onPressed: () => Navigator.pop(context),
                                    child: const Text('Cancel'),
                                  ),
                                ),
                                const SizedBox(width: 16),
                                Expanded(
                                  child: ElevatedButton(
                                    onPressed: () {
                                      Navigator.pop(context);
                                      ScaffoldMessenger.of(context).showSnackBar(
                                        SnackBar(
                                          content: Text('🎉 Payment of R${_getTotalCost().toStringAsFixed(0)} confirmed! Booking successful. Check your email for details.'),
                                          backgroundColor: Colors.green,
                                          duration: const Duration(seconds: 4),
                                        ),
                                      );
                                    },
                                    style: ElevatedButton.styleFrom(
                                      backgroundColor: const Color(0xFF4F6CAD),
                                      foregroundColor: Colors.white,
                                      padding: const EdgeInsets.symmetric(vertical: 16),
                                      shape: RoundedRectangleBorder(
                                        borderRadius: BorderRadius.circular(12),
                                      ),
                                    ),
                                    child: Text(
                                      'Pay R${_getTotalCost().toStringAsFixed(0)}',
                                      style: const TextStyle(fontWeight: FontWeight.w600),
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ],
                        ),
                      ),
                    );
                  } : null,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: const Color(0xFF4F6CAD),
                    foregroundColor: Colors.white,
                    elevation: 0,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                    padding: const EdgeInsets.symmetric(vertical: 18),
                  ),
                  child: const Text(
                    'Book Now',
                    style: TextStyle(
                      fontWeight: FontWeight.bold,
                      fontSize: 16,
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}