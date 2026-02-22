import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';


import '../../routes/app_routes.dart';

class MediaScreen extends StatefulWidget {
  const MediaScreen({super.key});

  @override
  State<MediaScreen> createState() => _MediaScreenState();
}

class _MediaScreenState extends State<MediaScreen> {
  @override
  Widget build(BuildContext context) {
    // Gradient colors
    const Color color1 = Color(0xFF0D3B36);
    const Color color2 = Color(0xFF165C53);

    return Scaffold(
      backgroundColor: const Color(0xFFF9F9F9),
      body: Stack(
        children: [
          // 1. Gradient Header Background
          Container(
            height: 180,
            decoration: const BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
                colors: [color1, color2],
              ),
            ),
          ),

          // 2. Custom App Bar Content
          Positioned(
            top: 0,
            left: 0,
            right: 0,
            child: AppBar(
              backgroundColor: Colors.transparent,
              elevation: 0,
              centerTitle: true,
              leading: IconButton(
                icon: const Icon(Icons.arrow_back, color: Colors.white),
                onPressed: () => Navigator.of(context).pop(),
              ),
              title: const Text(
                'Media Gallery',
                style: TextStyle(
                  color: Colors.white,
                  fontWeight: FontWeight.bold,
                  fontSize: 20,
                ),
              ),
              actions: [
                IconButton(
                  icon:
                      const Icon(Icons.notifications_none, color: Colors.white),
                  onPressed: () {},
                ),
                IconButton(
                  icon: const Icon(Icons.filter_list, color: Colors.white),
                  onPressed: () {
                    // Placeholder for future filter functionality
                  },
                ),
              ],
            ),
          ),

          // 3. Main Content Area
          Container(
            margin: const EdgeInsets.only(top: 120),
            padding: const EdgeInsets.only(top: 20),
            decoration: const BoxDecoration(
              color: Color(0xFFF9F9F9),
              borderRadius: BorderRadius.only(
                topLeft: Radius.circular(30),
                topRight: Radius.circular(30),
              ),
            ),
            child: StreamBuilder<QuerySnapshot<Map<String, dynamic>>>(
              stream: FirebaseFirestore.instance
                  .collection('media')
                  .orderBy('createdAt', descending: true)
                  .limit(50)
                  .snapshots(),
              builder: (context, snapshot) {
                if (snapshot.hasError) {
                  return Center(
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        const Icon(Icons.error_outline,
                            color: Colors.red, size: 48),
                        const SizedBox(height: 16),
                        Text('Failed to load media',
                            style: TextStyle(color: Colors.grey[700])),
                      ],
                    ),
                  );
                }
                if (snapshot.connectionState == ConnectionState.waiting) {
                  return const Center(child: CircularProgressIndicator());
                }

                final docs = snapshot.data?.docs ?? [];
                if (docs.isEmpty) {
                  return Center(
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(Icons.perm_media_outlined,
                            size: 64, color: Colors.grey[300]),
                        const SizedBox(height: 16),
                        Text(
                          'No media uploads yet',
                          style: TextStyle(
                            fontSize: 16,
                            color: Colors.grey[500],
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                      ],
                    ),
                  );
                }

                return ListView.builder(
                  padding: const EdgeInsets.fromLTRB(16, 0, 16, 80),
                  itemCount: docs.length,
                  itemBuilder: (context, index) {
                    return _buildMediaCard(docs[index].data());
                  },
                );
              },
            ),
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton.extended(
        backgroundColor: color1,
        foregroundColor: Colors.white,
        elevation: 4,
        onPressed: () {
          Navigator.of(context).pushNamed(AppRoutes.addMedia);
        },
        icon: const Icon(Icons.add_photo_alternate_outlined),
        label: const Text('Add Media'),
      ),
    );
  }

  Widget _buildMediaCard(Map<String, dynamic> data) {
    final title = (data['title'] as String?) ?? 'Untitled';
    final description = (data['description'] as String?) ?? '';
    final legacyType = (data['type'] as String?);
    final legacyUrl = (data['mediaUrl'] as String?);

    final photoUrl = (data['photoUrl'] as String?);
    final videoUrl = (data['videoUrl'] as String?);
    final linkUrl = (data['linkUrl'] as String?);
    // Timestamp handling could be added here if needed

    final previewType = (photoUrl != null && photoUrl.trim().isNotEmpty)
        ? 'photo'
        : (videoUrl != null && videoUrl.trim().isNotEmpty)
            ? 'video'
            : (linkUrl != null && linkUrl.trim().isNotEmpty)
                ? 'link'
                : (legacyType ?? 'photo');

    final previewUrl = (previewType == 'photo')
        ? (photoUrl ?? legacyUrl ?? '')
        : (previewType == 'video')
            ? (videoUrl ?? legacyUrl ?? '')
            : (previewType == 'link')
                ? (linkUrl ?? legacyUrl ?? '')
                : (legacyUrl ?? '');

    IconData typeIcon;
    Color typeColor;
    String typeLabel;

    switch (previewType) {
      case 'video':
        typeIcon = Icons.play_circle_fill;
        typeColor = Colors.redAccent;
        typeLabel = 'Video';
        break;
      case 'link':
        typeIcon = Icons.link;
        typeColor = Colors.blueAccent;
        typeLabel = 'Link';
        break;
      case 'photo':
      default:
        typeIcon = Icons.image;
        typeColor = const Color(0xFF0D3B36);
        typeLabel = 'Photo';
        break;
    }

    return Container(
      margin: const EdgeInsets.only(bottom: 20),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.06),
            blurRadius: 15,
            offset: const Offset(0, 5),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // 1. Media Preview Area
          Stack(
            children: [
              ClipRRect(
                borderRadius:
                    const BorderRadius.vertical(top: Radius.circular(20)),
                child: _buildPreviewWidget(previewType, previewUrl),
              ),
              // Type Badge
              Positioned(
                top: 12,
                right: 12,
                child: Container(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                  decoration: BoxDecoration(
                    color: Colors.black.withOpacity(0.6),
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(typeIcon, color: Colors.white, size: 14),
                      const SizedBox(width: 6),
                      Text(
                        typeLabel,
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 12,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),

          // 2. Content Details
          Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: const TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                    color: Colors.black87,
                    height: 1.2,
                  ),
                ),
                if (description.isNotEmpty) ...[
                  const SizedBox(height: 8),
                  Text(
                    description,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      fontSize: 14,
                      color: Colors.grey[600],
                      height: 1.4,
                    ),
                  ),
                ],
                const SizedBox(height: 16),
                Row(
                  children: [
                    Container(
                      padding: const EdgeInsets.symmetric(
                          horizontal: 12, vertical: 6),
                      decoration: BoxDecoration(
                        color: typeColor.withOpacity(0.1),
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: Text(
                        'View $typeLabel',
                        style: TextStyle(
                          color: typeColor,
                          fontWeight: FontWeight.w600,
                          fontSize: 12,
                        ),
                      ),
                    ),
                    const Spacer(),
                    Icon(Icons.arrow_forward,
                        size: 20, color: Colors.grey[400]),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildPreviewWidget(String type, String url) {
    const double height = 220;
    if (type == 'photo' && url.isNotEmpty) {
      return Image.network(
        url,
        height: height,
        width: double.infinity,
        fit: BoxFit.cover,
        errorBuilder: (context, error, stackTrace) {
          return Container(
            height: height,
            color: Colors.grey[200],
            child: Center(
                child: Icon(Icons.broken_image_outlined,
                    color: Colors.grey[400], size: 50)),
          );
        },
        loadingBuilder: (context, child, loadingProgress) {
          if (loadingProgress == null) return child;
          return Container(
            height: height,
            color: Colors.grey[100],
            child: Center(
              child: CircularProgressIndicator(
                value: loadingProgress.expectedTotalBytes != null
                    ? loadingProgress.cumulativeBytesLoaded /
                        loadingProgress.expectedTotalBytes!
                    : null,
                strokeWidth: 2,
              ),
            ),
          );
        },
      );
    } else if (type == 'video') {
      return Container(
        height: height,
        width: double.infinity,
        color: Colors.black87,
        child: Center(
          child: Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: Colors.white.withOpacity(0.2),
            ),
            child: const Icon(Icons.play_arrow_rounded,
                color: Colors.white, size: 50),
          ),
        ),
      );
    } else {
      // Link or Default
      return Container(
        height: height,
        width: double.infinity,
        decoration: BoxDecoration(
          color: Colors.indigo.shade50,
          image: const DecorationImage(
            image: AssetImage('assets/images/ica_logo.jpg'), // Fallback
            fit: BoxFit.cover,
            opacity: 0.1,
          ),
        ),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.link_rounded, color: Colors.indigo.shade300, size: 60),
            const SizedBox(height: 12),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 32),
              child: Text(
                url.isNotEmpty ? url : 'External Link',
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                textAlign: TextAlign.center,
                style: TextStyle(
                  color: Colors.indigo.shade400,
                  fontWeight: FontWeight.w500,
                ),
              ),
            ),
          ],
        ),
      );
    }
  }
}
