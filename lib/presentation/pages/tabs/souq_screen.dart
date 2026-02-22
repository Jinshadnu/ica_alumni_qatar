import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

import '../../routes/app_routes.dart';

class SouqScreen extends StatefulWidget {
  const SouqScreen({super.key});

  @override
  State<SouqScreen> createState() => _SouqScreenState();
}

class _SouqScreenState extends State<SouqScreen> {
  // Toggle state
  bool _isSouqSelected = true;

  @override
  Widget build(BuildContext context) {
    const darkGreen = Color(0xFF0D3B36);

    return Scaffold(
      backgroundColor: const Color(0xFFF9FAFB),
      appBar: AppBar(
        backgroundColor: darkGreen,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.menu, color: Colors.white),
          // We assume this is a top-level screen from Drawer,
          // OR if pushed from drawer, it might show back arrow.
          // The design shows menu icon, meaning it might replace main content or just reuse custom header.
          // For now, let's stick to standard AppBar with Menu or Back depending on navigation context.
          // Design shows Menu icon.
          onPressed: () {},
        ),
        title: const Text(
          'Souq',
          style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold),
        ),
        centerTitle: true,
        actions: [
          IconButton(
            icon: const Icon(Icons.notifications_none, color: Colors.white),
            onPressed: () {},
          ),
        ],
      ),
      body: Column(
        children: [
          // Header Toggle Switch
          Container(
            height: 60,
            decoration: const BoxDecoration(
              color: darkGreen,
              borderRadius: BorderRadius.only(
                bottomLeft: Radius.circular(30),
                bottomRight: Radius.circular(30),
              ),
            ),
            child: Center(
              child: Container(
                width: 250,
                height: 40,
                margin: const EdgeInsets.only(bottom: 10),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(20),
                ),
                child: Stack(
                  children: [
                    // Animated Toggle Background
                    AnimatedAlign(
                      duration: const Duration(milliseconds: 200),
                      alignment: _isSouqSelected
                          ? Alignment.centerLeft
                          : Alignment.centerRight,
                      child: Container(
                        width: 125,
                        height: 40,
                        decoration: BoxDecoration(
                            color: Colors
                                .white, // Actually background is white, selector is... maybe underlined or just text color?
                            // Design shows: White pill, with "Souq" selected having a green underline or just text.
                            // Actually looking closer at image:
                            // It looks like a TabBar style.
                            // Let's simplified version:
                            borderRadius: BorderRadius.circular(20),
                            border: Border.all(
                                color: Colors.white, width: 2) // Fake border
                            ),
                      ),
                    ),

                    // Text items
                    Row(
                      children: [
                        Expanded(
                          child: GestureDetector(
                            onTap: () => setState(() => _isSouqSelected = true),
                            child: Container(
                              alignment: Alignment.center,
                              decoration: BoxDecoration(
                                color: _isSouqSelected
                                    ? Colors.white
                                    : Colors.transparent,
                                borderRadius: BorderRadius.circular(20),
                              ),
                              child: Text(
                                'Souq',
                                style: TextStyle(
                                  color:
                                      _isSouqSelected ? darkGreen : Colors.grey,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                            ),
                          ),
                        ),
                        Expanded(
                          child: GestureDetector(
                            onTap: () {
                              // Navigate to Services
                              Navigator.of(context)
                                  .pushReplacementNamed(AppRoutes.services);
                            },
                            child: Container(
                              alignment: Alignment.center,
                              decoration: BoxDecoration(
                                color: !_isSouqSelected
                                    ? Colors.white
                                    : Colors.transparent,
                                borderRadius: BorderRadius.circular(20),
                              ),
                              child: Text(
                                'Services',
                                style: TextStyle(
                                  color: !_isSouqSelected
                                      ? darkGreen
                                      : Colors.green[100], // dim text
                                  fontWeight: _isSouqSelected
                                      ? FontWeight.normal
                                      : FontWeight.bold,
                                ),
                              ),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ),
          ),

          const SizedBox(height: 10),

          // List Content
          Expanded(
            child: _isSouqSelected
                ? _buildSouqList()
                : const Center(child: Text('Services Component Placeholder')),
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: () {
          Navigator.of(context).pushNamed(AppRoutes.addSouqItem);
        },
        backgroundColor: darkGreen,
        child: const Icon(Icons.add, color: Colors.white),
      ),
    );
  }

  Widget _buildSouqList() {
    return StreamBuilder<QuerySnapshot<Map<String, dynamic>>>(
      stream: FirebaseFirestore.instance
          .collection('souq_items')
          .orderBy('createdAt', descending: true)
          .limit(50)
          .snapshots(),
      builder: (context, snapshot) {
        if (snapshot.hasError) {
          return Center(
            child: Text(
              'Failed to load items.\n${snapshot.error}',
              textAlign: TextAlign.center,
            ),
          );
        }
        if (snapshot.connectionState == ConnectionState.waiting) {
          return const Center(child: CircularProgressIndicator());
        }

        final docs = snapshot.data?.docs ?? [];
        if (docs.isEmpty) {
          return const Center(child: Text('No items yet.'));
        }

        return ListView.separated(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 20),
          itemCount: docs.length,
          separatorBuilder: (context, index) => const SizedBox(height: 16),
          itemBuilder: (context, index) {
            final data = docs[index].data();
            final souqName = (data['souqName'] as String?) ?? '';
            final item = (data['itemType'] as String?) ?? '';
            final details = (data['details'] as String?) ?? '';
            final status = (data['status'] as String?) ?? '';
            final imageUrl = (data['imageUrl'] as String?);
            final logoUrl = (data['logoUrl'] as String?);
            final posterUrls = (data['posterUrls'] as List?)
                    ?.whereType<String>()
                    .where((u) => u.trim().isNotEmpty)
                    .take(3)
                    .toList() ??
                const <String>[];
            final contact = (data['contactDetails'] as String?) ?? '';
            final name = (data['sellerName'] as String?) ?? '';
            final ts = data['createdAt'];
            final createdAt = ts is Timestamp ? ts.toDate() : null;

            final thumbUrl = (logoUrl != null && logoUrl.trim().isNotEmpty)
                ? logoUrl
                : (imageUrl != null && imageUrl.trim().isNotEmpty)
                    ? imageUrl
                    : posterUrls.isNotEmpty
                        ? posterUrls.first
                        : null;

            return _buildItemCard(
              name,
              souqName,
              item,
              details,
              status,
              contact,
              thumbUrl,
              logoUrl: logoUrl,
              posterUrls: posterUrls,
              imageUrl: imageUrl,
              createdAt: createdAt,
            );
          },
        );
      },
    );
  }

  Widget _buildItemCard(
    String name,
    String souqName,
    String itemType,
    String details,
    String status,
    String contact,
    String? thumbnailUrl, {
    required String? logoUrl,
    required List<String> posterUrls,
    required String? imageUrl,
    required DateTime? createdAt,
  }) {
    final isSold = status.toLowerCase() == 'sold';
    final isReserved = status.toLowerCase() == 'reserved';

    Color statusColor = const Color(0xFF0D3B36);
    Color statusBg = const Color(0xFFE0F2F1);

    if (isSold) {
      statusColor = Colors.red;
      statusBg = Colors.red.shade50;
    } else if (isReserved) {
      statusColor = Colors.orange.shade800;
      statusBg = Colors.orange.shade50;
    }

    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.05),
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Material(
        color: Colors.transparent,
        borderRadius: BorderRadius.circular(16),
        child: InkWell(
          onTap: () {
            Navigator.of(context).pushNamed(AppRoutes.souqDetails, arguments: {
              'name': name,
              'souqName': souqName,
              'item': itemType,
              'details': details,
              'status': status,
              'contact': contact,
              'imageUrl': imageUrl,
              'logoUrl': logoUrl,
              'posterUrls': posterUrls,
              'thumbnailUrl': thumbnailUrl,
            });
          },
          borderRadius: BorderRadius.circular(16),
          child: Padding(
            padding: const EdgeInsets.all(12),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Image Section with improved styling
                Hero(
                  tag: thumbnailUrl ??
                      'souq_item_${DateTime.now().millisecondsSinceEpoch}',
                  child: Container(
                    width: 100,
                    height: 100,
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(12),
                      color: Colors.grey.shade100,
                      image: (thumbnailUrl != null &&
                              thumbnailUrl.trim().isNotEmpty)
                          ? DecorationImage(
                              image: NetworkImage(thumbnailUrl),
                              fit: BoxFit.cover,
                            )
                          : null,
                      boxShadow: [
                        BoxShadow(
                          color: Colors.black.withOpacity(0.05),
                          blurRadius: 4,
                          offset: const Offset(0, 2),
                        ),
                      ],
                    ),
                    child: (thumbnailUrl == null || thumbnailUrl.trim().isEmpty)
                        ? Icon(Icons.storefront_outlined,
                            color: Colors.grey.shade400, size: 40)
                        : null,
                  ),
                ),
                const SizedBox(width: 16),

                // Content Section
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      // Header: Souq Name & Status
                      Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Expanded(
                            child: Text(
                              souqName.isNotEmpty ? souqName : 'Untitled Item',
                              style: const TextStyle(
                                fontWeight: FontWeight.bold,
                                fontSize: 16,
                                color: Color(0xFF0D3B36),
                              ),
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                            ),
                          ),
                          if (status.isNotEmpty)
                            Container(
                              padding: const EdgeInsets.symmetric(
                                  horizontal: 8, vertical: 4),
                              margin: const EdgeInsets.only(left: 8),
                              decoration: BoxDecoration(
                                color: statusBg,
                                borderRadius: BorderRadius.circular(6),
                              ),
                              child: Text(
                                status,
                                style: TextStyle(
                                  color: statusColor,
                                  fontSize: 10,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                            ),
                        ],
                      ),

                      const SizedBox(height: 4),

                      // Item Type
                      if (itemType.isNotEmpty)
                        Container(
                          padding: const EdgeInsets.symmetric(
                              horizontal: 6, vertical: 2),
                          margin: const EdgeInsets.only(bottom: 6),
                          decoration: BoxDecoration(
                            color: Colors.grey.shade100,
                            borderRadius: BorderRadius.circular(4),
                          ),
                          child: Text(
                            itemType,
                            style: TextStyle(
                              fontSize: 10,
                              color: Colors.grey.shade700,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ),

                      // Details
                      Text(
                        details.isNotEmpty ? details : 'No details available.',
                        style: TextStyle(
                          fontSize: 13,
                          color: Colors.grey.shade600,
                          height: 1.3,
                        ),
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                      ),

                      const SizedBox(height: 12),

                      // Footer: Seller Name & Date
                      Row(
                        children: [
                          Icon(Icons.person_outline_rounded,
                              size: 14, color: Colors.grey.shade400),
                          const SizedBox(width: 4),
                          Expanded(
                            child: Text(
                              name.isNotEmpty ? name : 'Unknown',
                              style: TextStyle(
                                fontSize: 12,
                                color: Colors.grey.shade500,
                                fontWeight: FontWeight.w500,
                              ),
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                            ),
                          ),
                          if (createdAt != null) ...[
                            const SizedBox(width: 8),
                            Text(
                              '${createdAt.day}/${createdAt.month}/${createdAt.year}',
                              style: TextStyle(
                                fontSize: 11,
                                color: Colors.grey.shade400,
                              ),
                            ),
                          ],
                        ],
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildBottomNavBar(BuildContext context) {
    return Container(
      margin: const EdgeInsets.only(left: 16, right: 16, bottom: 24),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(24),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.08), // Softer shadow
            blurRadius: 15,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(24),
        child: BottomNavigationBar(
          currentIndex: 2, // Default Home
          type: BottomNavigationBarType.fixed,
          backgroundColor: Colors.white,
          elevation: 0,
          selectedItemColor: const Color(0xFF0D3B36),
          unselectedItemColor: const Color(0xFF9E9E9E), // Classic Grey
          showUnselectedLabels: true,
          selectedLabelStyle:
              const TextStyle(fontWeight: FontWeight.bold, fontSize: 12),
          unselectedLabelStyle:
              const TextStyle(fontWeight: FontWeight.w500, fontSize: 10),
          items: const [
            BottomNavigationBarItem(
              icon: Icon(Icons.grid_view_rounded),
              label: 'Batch',
            ),
            BottomNavigationBarItem(
              icon: Icon(Icons.calendar_today_rounded),
              label: 'Event',
            ),
            BottomNavigationBarItem(
              icon: Icon(Icons.home_rounded),
              label: 'Home',
            ),
            BottomNavigationBarItem(
              icon: Icon(Icons.credit_card_rounded),
              label: 'Card',
            ),
            BottomNavigationBarItem(
              icon: Icon(Icons.chat_bubble_outline_rounded),
              label: 'Chat',
            ),
          ],
          onTap: (index) {
            // Placeholder nav logic
          },
        ),
      ),
    );
  }
}
