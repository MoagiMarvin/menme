import 'package:flutter/material.dart';

class LandlordProfileViewScreen extends StatefulWidget {
  final String landlordId;
  final String landlordName;
  final String profileImageUrl;
  
  const LandlordProfileViewScreen({
    super.key,
    required this.landlordId,
    required this.landlordName,
    required this.profileImageUrl,
  });

  @override
  State<LandlordProfileViewScreen> createState() => _LandlordProfileViewScreenState();
}

class _LandlordProfileViewScreenState extends State<LandlordProfileViewScreen> {
  // Mock landlord data - will be replaced with database fetch
  Map<String, dynamic> landlordData = {};
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _loadLandlordData();
  }

  Future<void> _loadLandlordData() async {
    // TODO: Replace with actual database fetch
    await Future.delayed(const Duration(seconds: 1));
    
    setState(() {
      landlordData = {
        'name': widget.landlordName,
        'profileImage': widget.profileImageUrl,
        'bio': 'Experienced property manager with over 8 years in the rental business. I pride myself on providing clean, comfortable accommodations and excellent customer service.',
        'joinDate': DateTime(2020, 3, 15),
        'verificationStatus': 'Verified',
        'responseRate': 98,
        'responseTime': '2 hours',
        'properties': 12,
        'totalBookings': 156,
        'rating': 4.8,
        'reviewCount': 89,
        'languages': ['English', 'Afrikaans', 'Zulu'],
        'hobbies': ['Travel', 'Photography', 'Cooking', 'Hiking'],
        'propertyTypes': ['Apartments', 'Guest Houses', 'Holiday Homes'],
        'location': 'Cape Town, South Africa',
        'phoneVerified': true,
        'emailVerified': true,
        'govIdVerified': true,
        'gallery': [
          'https://images.unsplash.com/photo-1560472354-b33ff0c44a43?w=300&h=200&fit=crop',
          'https://images.unsplash.com/photo-1502672260266-1c1ef2d93688?w=300&h=200&fit=crop',
          'https://images.unsplash.com/photo-1484154218962-a197022b5858?w=300&h=200&fit=crop',
          'https://images.unsplash.com/photo-1493809842364-78817add7ffb?w=300&h=200&fit=crop',
        ],
        'recentReviews': [
          {
            'guestName': 'Sarah M.',
            'rating': 5,
            'comment': 'Amazing host! Very responsive and the place was exactly as described.',
            'date': '2 weeks ago',
          },
          {
            'guestName': 'Mike T.',
            'rating': 5,
            'comment': 'Great communication and beautiful property. Highly recommend!',
            'date': '1 month ago',
          },
          {
            'guestName': 'Lisa K.',
            'rating': 4,
            'comment': 'Nice place, clean and comfortable. Would stay again.',
            'date': '2 months ago',
          },
        ],
      };
      _isLoading = false;
    });
  }

  void _openChat() {
    // TODO: Implement messaging
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text('Opening chat with landlord...'),
        backgroundColor: Colors.green,
      ),
    );
  }

  void _reportUser() {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Report User'),
        content: const Text('Are you sure you want to report this landlord?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancel'),
          ),
          TextButton(
            onPressed: () {
              Navigator.pop(context);
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(
                  content: Text('Report submitted. Thank you for your feedback.'),
                  backgroundColor: Colors.orange,
                ),
              );
            },
            child: const Text('Report', style: TextStyle(color: Colors.red)),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    if (_isLoading) {
      return Scaffold(
        appBar: AppBar(
          title: const Text('Landlord Profile'),
          backgroundColor: Colors.green,
          foregroundColor: Colors.white,
        ),
        body: const Center(child: CircularProgressIndicator()),
      );
    }

    return Scaffold(
      backgroundColor: Colors.grey[50],
      body: CustomScrollView(
        slivers: [
          // App bar with profile image
          SliverAppBar(
            expandedHeight: 300,
            pinned: true,
            backgroundColor: Colors.green,
            flexibleSpace: FlexibleSpaceBar(
              background: Stack(
                fit: StackFit.expand,
                children: [
                  Image.network(
                    landlordData['profileImage'],
                    fit: BoxFit.cover,
                  ),
                  Container(
                    decoration: BoxDecoration(
                      gradient: LinearGradient(
                        begin: Alignment.topCenter,
                        end: Alignment.bottomCenter,
                        colors: [
                          Colors.black.withOpacity(0.3),
                          Colors.transparent,
                          Colors.black.withOpacity(0.7),
                        ],
                      ),
                    ),
                  ),
                  Positioned(
                    bottom: 20,
                    left: 20,
                    right: 20,
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            Text(
                              landlordData['name'],
                              style: const TextStyle(
                                color: Colors.white,
                                fontSize: 28,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                            const SizedBox(width: 8),
                            if (landlordData['verificationStatus'] == 'Verified')
                              const Icon(
                                Icons.verified,
                                color: Colors.blue,
                                size: 24,
                              ),
                          ],
                        ),
                        const SizedBox(height: 4),
                        Text(
                          landlordData['location'],
                          style: const TextStyle(
                            color: Colors.white70,
                            fontSize: 16,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
            actions: [
              PopupMenuButton<String>(
                icon: const Icon(Icons.more_vert, color: Colors.white),
                onSelected: (value) {
                  if (value == 'report') {
                    _reportUser();
                  }
                },
                itemBuilder: (context) => [
                  const PopupMenuItem(
                    value: 'report',
                    child: Row(
                      children: [
                        Icon(Icons.flag, color: Colors.red),
                        SizedBox(width: 8),
                        Text('Report User'),
                      ],
                    ),
                  ),
                ],
              ),
            ],
          ),
          
          // Content
          SliverToBoxAdapter(
            child: Column(
              children: [
                const SizedBox(height: 20),
                
                // Quick stats and action buttons
                Container(
                  margin: const EdgeInsets.symmetric(horizontal: 20),
                  padding: const EdgeInsets.all(20),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(16),
                    boxShadow: [
                      BoxShadow(
                        color: Colors.black.withOpacity(0.05),
                        blurRadius: 10,
                        offset: const Offset(0, 2),
                      ),
                    ],
                  ),
                  child: Column(
                    children: [
                      // Rating and stats
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                        children: [
                          _buildStatItem(
                            '${landlordData['rating']}',
                            'Rating',
                            Icons.star,
                            Colors.orange,
                          ),
                          _buildStatItem(
                            '${landlordData['properties']}',
                            'Properties',
                            Icons.home,
                            Colors.green,
                          ),
                          _buildStatItem(
                            '${landlordData['reviewCount']}',
                            'Reviews',
                            Icons.reviews,
                            Colors.blue,
                          ),
                        ],
                      ),
                      
                      const SizedBox(height: 20),
                      
                      // Action buttons
                      Row(
                        children: [
                          Expanded(
                            child: ElevatedButton.icon(
                              onPressed: _openChat,
                              icon: const Icon(Icons.chat_bubble_rounded),
                              label: const Text('Message'),
                              style: ElevatedButton.styleFrom(
                                backgroundColor: Colors.green,
                                foregroundColor: Colors.white,
                                padding: const EdgeInsets.symmetric(vertical: 16),
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(12),
                                ),
                              ),
                            ),
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: OutlinedButton.icon(
                              onPressed: () {
                                // TODO: Implement call
                                ScaffoldMessenger.of(context).showSnackBar(
                                  const SnackBar(content: Text('Calling landlord...')),
                                );
                              },
                              icon: const Icon(Icons.phone),
                              label: const Text('Call'),
                              style: OutlinedButton.styleFrom(
                                foregroundColor: Colors.green,
                                side: const BorderSide(color: Colors.green),
                                padding: const EdgeInsets.symmetric(vertical: 16),
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(12),
                                ),
                              ),
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
                
                const SizedBox(height: 24),
                
                // Bio section
                _buildSection(
                  'About ${landlordData['name']}',
                  Icons.person,
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        landlordData['bio'],
                        style: TextStyle(
                          fontSize: 16,
                          color: Colors.grey[700],
                          height: 1.5,
                        ),
                      ),
                      const SizedBox(height: 16),
                      
                      // Languages
                      Wrap(
                        children: [
                          const Text('Languages: ', style: TextStyle(fontWeight: FontWeight.w600)),
                          ...landlordData['languages'].map<Widget>((lang) => 
                            Container(
                              margin: const EdgeInsets.only(right: 8, top: 4),
                              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                              decoration: BoxDecoration(
                                color: Colors.green.withOpacity(0.1),
                                borderRadius: BorderRadius.circular(12),
                              ),
                              child: Text(
                                lang,
                                style: const TextStyle(
                                  color: Colors.green,
                                  fontWeight: FontWeight.w500,
                                  fontSize: 12,
                                ),
                              ),
                            ),
                          ).toList(),
                        ],
                      ),
                      
                      const SizedBox(height: 12),
                      
                      // Hobbies
                      Wrap(
                        children: [
                          const Text('Interests: ', style: TextStyle(fontWeight: FontWeight.w600)),
                          ...landlordData['hobbies'].map<Widget>((hobby) => 
                            Container(
                              margin: const EdgeInsets.only(right: 8, top: 4),
                              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                              decoration: BoxDecoration(
                                color: Colors.blue.withOpacity(0.1),
                                borderRadius: BorderRadius.circular(12),
                              ),
                              child: Text(
                                hobby,
                                style: const TextStyle(
                                  color: Colors.blue,
                                  fontWeight: FontWeight.w500,
                                  fontSize: 12,
                                ),
                              ),
                            ),
                          ).toList(),
                        ],
                      ),
                    ],
                  ),
                ),
                
                const SizedBox(height: 24),
                
                // Verification status
                _buildSection(
                  'Verification',
                  Icons.verified_user,
                  Column(
                    children: [
                      _buildVerificationItem('Phone number', landlordData['phoneVerified']),
                      _buildVerificationItem('Email address', landlordData['emailVerified']),
                      _buildVerificationItem('Government ID', landlordData['govIdVerified']),
                    ],
                  ),
                ),
                
                const SizedBox(height: 24),
                
                // Property gallery
                _buildSection(
                  'Property Gallery',
                  Icons.photo_library,
                  SizedBox(
                    height: 120,
                    child: ListView.builder(
                      scrollDirection: Axis.horizontal,
                      itemCount: landlordData['gallery'].length,
                      itemBuilder: (context, index) {
                        return Container(
                          width: 160,
                          margin: const EdgeInsets.only(right: 12),
                          decoration: BoxDecoration(
                            borderRadius: BorderRadius.circular(12),
                            image: DecorationImage(
                              image: NetworkImage(landlordData['gallery'][index]),
                              fit: BoxFit.cover,
                            ),
                          ),
                        );
                      },
                    ),
                  ),
                ),
                
                const SizedBox(height: 24),
                
                // Recent reviews
                _buildSection(
                  'Recent Reviews',
                  Icons.reviews,
                  Column(
                    children: landlordData['recentReviews'].map<Widget>((review) {
                      return Container(
                        margin: const EdgeInsets.only(bottom: 16),
                        padding: const EdgeInsets.all(16),
                        decoration: BoxDecoration(
                          color: Colors.grey[50],
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: [
                                Row(
                                  children: [
                                    Text(
                                      review['guestName'],
                                      style: const TextStyle(fontWeight: FontWeight.w600),
                                    ),
                                    const SizedBox(width: 8),
                                    Row(
                                      children: List.generate(
                                        review['rating'],
                                        (index) => const Icon(
                                          Icons.star,
                                          color: Colors.orange,
                                          size: 16,
                                        ),
                                      ),
                                    ),
                                  ],
                                ),
                                Text(
                                  review['date'],
                                  style: TextStyle(
                                    color: Colors.grey[600],
                                    fontSize: 12,
                                  ),
                                ),
                              ],
                            ),
                            const SizedBox(height: 8),
                            Text(
                              review['comment'],
                              style: TextStyle(
                                color: Colors.grey[700],
                                height: 1.4,
                              ),
                            ),
                          ],
                        ),
                      );
                    }).toList(),
                  ),
                ),
                
                const SizedBox(height: 100),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildStatItem(String value, String label, IconData icon, Color color) {
    return Column(
      children: [
        Icon(icon, color: color, size: 24),
        const SizedBox(height: 4),
        Text(
          value,
          style: TextStyle(
            fontSize: 18,
            fontWeight: FontWeight.bold,
            color: color,
          ),
        ),
        Text(
          label,
          style: TextStyle(
            fontSize: 12,
            color: Colors.grey[600],
          ),
        ),
      ],
    );
  }

  Widget _buildSection(String title, IconData icon, Widget content) {
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 20),
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.05),
            blurRadius: 10,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(icon, color: Colors.green, size: 20),
              const SizedBox(width: 8),
              Text(
                title,
                style: const TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          content,
        ],
      ),
    );
  }

  Widget _buildVerificationItem(String title, bool isVerified) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        children: [
          Icon(
            isVerified ? Icons.check_circle : Icons.radio_button_unchecked,
            color: isVerified ? Colors.green : Colors.grey,
            size: 20,
          ),
          const SizedBox(width: 12),
          Text(title),
        ],
      ),
    );
  }
}