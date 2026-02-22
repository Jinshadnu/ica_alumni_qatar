import 'package:flutter/material.dart';

class SouqDetailsScreen extends StatelessWidget {
  final Map args;

  const SouqDetailsScreen({super.key, required this.args});

  @override
  Widget build(BuildContext context) {
    const darkGreen = Color(0xFF0D3B36);
    const goldColor = Color(0xFFC5A059);

    // Extract args with defaults
    final String name = args['name'] ?? 'Unknown';
    final String souqName = args['souqName'] ?? '';
    final String item = args['item'] ?? 'Unknown Item';
    final String details = args['details'] ?? 'No details provided.';
    final String status = args['status'] ?? 'Unknown';
    final String? imagePath = args['imagePath'];
    final String? imageUrl = args['imageUrl'];
    final String? logoUrl = args['logoUrl'];
    final List<String> posterUrls = (args['posterUrls'] as List?)
            ?.whereType<String>()
            .where((u) => u.trim().isNotEmpty)
            .take(5) // Show more if available
            .toList() ??
        const <String>[];
    final String contact = args['contact'] ?? '';

    final String? mainImageUrl =
        (imageUrl != null && imageUrl.trim().isNotEmpty)
            ? imageUrl
            : (logoUrl != null && logoUrl.trim().isNotEmpty)
                ? logoUrl
                : posterUrls.isNotEmpty
                    ? posterUrls.first
                    : null;

    return Scaffold(
      backgroundColor: const Color(0xFFF9FAFB), // Softer background
      body: CustomScrollView(
        slivers: [
          // 1. Sliver App Bar with Large Image
          SliverAppBar(
            expandedHeight: 320.0,
            pinned: true,
            backgroundColor: darkGreen,
            leading: Container(
              margin: const EdgeInsets.all(8),
              decoration: BoxDecoration(
                color: Colors.black26,
                shape: BoxShape.circle,
              ),
              child: IconButton(
                icon: const Icon(Icons.arrow_back, color: Colors.white),
                onPressed: () => Navigator.of(context).pop(),
              ),
            ),
            actions: [
               Container(
                margin: const EdgeInsets.symmetric(horizontal: 4, vertical: 8),
                decoration: const BoxDecoration(
                  color: Colors.black26,
                  shape: BoxShape.circle,
                ),
                child: IconButton(
                  icon: const Icon(Icons.share, color: Colors.white, size: 20),
                  onPressed: () {},
                ),
              ),
              Container(
                margin: const EdgeInsets.only(right: 12, top: 8, bottom: 8, left: 4),
                decoration: const BoxDecoration(
                  color: Colors.black26,
                  shape: BoxShape.circle,
                ),
                child: IconButton(
                  icon: const Icon(Icons.favorite_border, color: Colors.white, size: 20),
                  onPressed: () {},
                ),
              ),
            ],
            flexibleSpace: FlexibleSpaceBar(
              background: Stack(
                fit: StackFit.expand,
                children: [
                   // Image
                  (mainImageUrl != null && mainImageUrl.trim().isNotEmpty)
                      ? Image.network(
                          mainImageUrl,
                          fit: BoxFit.cover,
                          errorBuilder: (_, __, ___) => _buildPlaceholderImage(),
                        )
                      : (imagePath != null && imagePath.trim().isNotEmpty)
                          ? Image.asset(
                              imagePath,
                              fit: BoxFit.cover,
                            )
                          : _buildPlaceholderImage(),
                  
                  // Gradient Overlay for text readability
                  Container(
                    decoration: BoxDecoration(
                      gradient: LinearGradient(
                        begin: Alignment.topCenter,
                        end: Alignment.bottomCenter,
                        colors: [
                          Colors.black.withOpacity(0.3),
                          Colors.transparent,
                          Colors.black.withOpacity(0.6),
                        ],
                      ),
                    ),
                  ),
                  
                  // Title on Image
                  Positioned(
                    bottom: 16,
                    left: 16,
                    right: 16,
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Container(
                          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                          decoration: BoxDecoration(
                            color: goldColor,
                            borderRadius: BorderRadius.circular(4),
                          ),
                          child: Text(
                            souqName.toUpperCase(),
                            style: const TextStyle(
                              color: Colors.white,
                              fontWeight: FontWeight.bold,
                              fontSize: 10,
                              letterSpacing: 1.0
                            ),
                          ),
                        ),
                        const SizedBox(height: 8),
                        Text(
                          item,
                          style: const TextStyle(
                            color: Colors.white,
                            fontWeight: FontWeight.bold,
                            fontSize: 24,
                            shadows: [Shadow(color: Colors.black45, blurRadius: 4, offset: Offset(0, 2))]
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),

          // 2. Content Body
          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.all(20.0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Status and Name Row
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                       Expanded(
                         child: Column(
                           crossAxisAlignment: CrossAxisAlignment.start,
                           children: [
                             Text(
                               'Posted by',
                               style: TextStyle(
                                 color: Colors.grey[600],
                                 fontSize: 12,
                               ),
                             ),
                             const SizedBox(height: 2),
                             Text(
                               name.isNotEmpty ? name : 'Unknown User',
                               style: const TextStyle(
                                 fontWeight: FontWeight.w600,
                                 fontSize: 16,
                                 color: Colors.black87,
                               ),
                             ),
                           ],
                         ),
                       ),
                       Container(
                         padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                         decoration: BoxDecoration(
                           color: status.toLowerCase() == 'active' 
                              ? Colors.green.withOpacity(0.1) 
                              : Colors.grey.withOpacity(0.1),
                           borderRadius: BorderRadius.circular(20),
                           border: Border.all(
                             color: status.toLowerCase() == 'active' 
                                ? Colors.green 
                                : Colors.grey
                           ),
                         ),
                         child: Row(
                           children: [
                             Icon(
                               Icons.circle,
                               size: 8,
                               color: status.toLowerCase() == 'active' ? Colors.green : Colors.grey,
                             ),
                             const SizedBox(width: 6),
                             Text(
                               status,
                               style: TextStyle(
                                 color: status.toLowerCase() == 'active' ? Colors.green[700] : Colors.grey[700],
                                 fontWeight: FontWeight.bold,
                                 fontSize: 12,
                               ),
                             ),
                           ],
                         ),
                       ),
                    ],
                  ),

                  const SizedBox(height: 24),
                  const Divider(height: 1),
                  const SizedBox(height: 24),

                  // Description
                  Text(
                    'Description',
                    style: TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                      color: darkGreen,
                    ),
                  ),
                  const SizedBox(height: 12),
                  Text(
                    details,
                    style: TextStyle(
                      fontSize: 15,
                      height: 1.6,
                      color: Colors.grey[800],
                    ),
                  ),

                  // Mock features/bullet points if needed (static for now based on previous code)
                  const SizedBox(height: 16),
                  Container(
                    padding: const EdgeInsets.all(16),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(color: Colors.grey.shade200),
                      boxShadow: [
                         BoxShadow(
                          color: Colors.black.withOpacity(0.03),
                          blurRadius: 10,
                          offset: const Offset(0, 4),
                        ),
                      ],
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        _buildFeatureItem(Icons.check_circle_outline, 'Healthy & well-grown plants'),
                        const SizedBox(height: 12),
                        _buildFeatureItem(Icons.water_drop_outlined, 'Easy to maintain (low water & care)'),
                        const SizedBox(height: 12),
                        _buildFeatureItem(Icons.card_giftcard, 'Perfect for home, office, and gifts'),
                      ],
                    ),
                  ),

                  // Gallery
                  if (posterUrls.isNotEmpty) ...[
                    const SizedBox(height: 30),
                    Text(
                      'Gallery',
                       style: TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                        color: darkGreen,
                      ),
                    ),
                    const SizedBox(height: 16),
                    SizedBox(
                      height: 100,
                      child: ListView.separated(
                        scrollDirection: Axis.horizontal,
                        itemCount: posterUrls.length,
                        separatorBuilder: (_, __) => const SizedBox(width: 12),
                        itemBuilder: (context, index) {
                          return Container(
                            width: 100,
                            decoration: BoxDecoration(
                              borderRadius: BorderRadius.circular(12),
                              border: Border.all(color: Colors.grey.shade200),
                              image: DecorationImage(
                                image: NetworkImage(posterUrls[index]),
                                fit: BoxFit.cover,
                              ),
                             boxShadow: [
                                BoxShadow(
                                  color: Colors.black.withOpacity(0.1),
                                  blurRadius: 4,
                                  offset: const Offset(0, 2),
                                ),
                              ],
                            ),
                          );
                        },
                      ),
                    ),
                  ],

                  const SizedBox(height: 32),

                  // Contact / Action Button
                  Container(
                    width: double.infinity,
                    padding: const EdgeInsets.all(20),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(16),
                      boxShadow: [
                        BoxShadow(
                          color: Colors.black.withOpacity(0.05),
                          blurRadius: 15,
                          offset: const Offset(0, 5),
                        ),
                      ],
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Interested?',
                          style: TextStyle(
                            color: Colors.grey[600],
                            fontSize: 14,
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                        const SizedBox(height: 8),
                        Row(
                          children: [
                            Container(
                              padding: const EdgeInsets.all(10),
                              decoration: BoxDecoration(
                                color: darkGreen.withOpacity(0.1),
                                borderRadius: BorderRadius.circular(10),
                              ),
                              child: Icon(Icons.phone_in_talk, color: darkGreen),
                            ),
                            const SizedBox(width: 16),
                             Expanded(
                               child: Column(
                                 crossAxisAlignment: CrossAxisAlignment.start,
                                 children: [
                                   Text(
                                     'Contact Seller',
                                     style: TextStyle(
                                       fontWeight: FontWeight.bold,
                                       fontSize: 16,
                                       color: Colors.black87,
                                     ),
                                   ),
                                   Text(
                                      contact.isNotEmpty ? contact : 'No contact info',
                                      style: TextStyle(
                                        color: Colors.grey[600],
                                        fontSize: 14,
                                      ),
                                   ),
                                 ],
                               ),
                             ),
                             if (contact.isNotEmpty)
                               ElevatedButton(
                                 onPressed: () {
                                   // Action to call or message
                                 },
                                 style: ElevatedButton.styleFrom(
                                   backgroundColor: darkGreen,
                                   foregroundColor: Colors.white,
                                   shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
                                   padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 0),
                                   elevation: 0,
                                 ),
                                 child: const Text('Call'),
                               ),
                          ],
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 40),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildPlaceholderImage() {
    return Container(
      color: Colors.grey[200],
      child: const Center(
        child: Icon(Icons.image_not_supported, size: 64, color: Colors.grey),
      ),
    );
  }

  Widget _buildFeatureItem(IconData icon, String text) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Icon(icon, size: 20, color: const Color(0xFFC5A059)), // Gold color icon
        const SizedBox(width: 12),
        Expanded(
          child: Text(
            text,
            style: TextStyle(
              fontSize: 14,
              color: Colors.grey[700],
              height: 1.4,
            ),
          ),
        ),
      ],
    );
  }
}
