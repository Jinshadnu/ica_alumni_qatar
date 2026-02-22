import 'package:flutter/material.dart';
import 'dart:async';
import 'package:cloud_firestore/cloud_firestore.dart';
import '../../widgets/privilege_card_widget.dart';

import '../../widgets/auto_scrolling_member_carousel.dart';
import '../../widgets/auto_scrolling_media_carousel.dart';

class HomeTabPage extends StatelessWidget {
  const HomeTabPage({super.key});

  @override
  Widget build(BuildContext context) {
    const darkGreen = Color(0xFF0D3B36);

    return Scaffold(
      backgroundColor: const Color(0xFFF9FAFB),
      appBar: AppBar(
        backgroundColor: darkGreen, // Matches gradient start
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.menu, color: Colors.white),
          onPressed: () {
            Scaffold.of(context).openDrawer();
          },
        ),
        actions: [
          IconButton(
            icon: const Icon(Icons.notifications_none, color: Colors.white),
            onPressed: () {},
          ),
        ],
      ),
      body: SingleChildScrollView(
        child: Column(
          children: [
            // Custom Header Section with Gradient
            Container(
              width: double.infinity,
              padding: const EdgeInsets.only(
                  left: 20, right: 20, top: 0, bottom: 40),
              decoration: const BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                  colors: [
                    Color(0xFF0D3B36), // Dark Green
                    Color(0xFF13534B), // Slightly lighter teal-green
                  ],
                ),
                borderRadius: BorderRadius.only(
                  bottomLeft: Radius.circular(32),
                  bottomRight: Radius.circular(32),
                ),
              ),
              child: Stack(
                clipBehavior: Clip.none,
                children: [
                  // Decorative Background Circle
                  Positioned(
                    right: -50,
                    top: -60,
                    child: Container(
                      width: 150,
                      height: 150,
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        color: Colors.white.withOpacity(0.03),
                      ),
                    ),
                  ),
                   Positioned(
                    left: -40,
                    bottom: -20,
                    child: Container(
                      width: 100,
                      height: 100,
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        color: Colors.white.withOpacity(0.02),
                      ),
                    ),
                  ),
                  
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text(
                        'Welcome Back,',
                        style: TextStyle(
                          color: Colors.white70,
                          fontSize: 14,
                          fontWeight: FontWeight.w500,
                          letterSpacing: 0.3,
                        ),
                      ),
                      const SizedBox(height: 6),
                      const Text(
                        'Abdul Lathief',
                        style: TextStyle(
                          color: Colors.white,
                          fontSize: 26,
                          fontWeight: FontWeight.bold,
                          letterSpacing: 0.5,
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),

            // Privilege Card (Overlapping effect)
            Transform.translate(
              offset: const Offset(0, -30),
              child: const Padding(
                padding: EdgeInsets.symmetric(horizontal: 16.0),
                child: PrivilegeCardWidget(),
              ),
            ),

            // Content
            Transform.translate(
               offset: const Offset(0, -10), // Pull up slightly to reduce gap
               child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Media Section
                  _buildSectionHeader(context, 'Latest Media', onTap: () {
                     // Navigate to Media tab
                  }),
                  const SizedBox(height: 12),
                  StreamBuilder<QuerySnapshot<Map<String, dynamic>>>(
                    stream: FirebaseFirestore.instance
                        .collection('media')
                        .orderBy('createdAt', descending: true)
                        .limit(10)
                        .snapshots(),
                    builder: (context, snapshot) {
                      if (snapshot.hasError) {
                        return const SizedBox(
                          height: 200,
                          child: Center(child: Text('Failed to load media')),
                        );
                      }
                      
                      final docs = snapshot.data?.docs ?? [];
                      final items = docs
                          .map<MediaCarouselItem>((d) {
                            final data = d.data();
                            final title = (data['title'] as String?) ?? '';
                            final photoUrl = (data['photoUrl'] as String?);
                            final legacyType = (data['type'] as String?);
                            final legacyUrl = (data['mediaUrl'] as String?);
                            final url = (photoUrl != null &&
                                    photoUrl.trim().isNotEmpty)
                                ? photoUrl.trim()
                                : (legacyType == 'photo' &&
                                        legacyUrl != null &&
                                        legacyUrl.trim().isNotEmpty)
                                    ? legacyUrl.trim()
                                    : '';
                            return MediaCarouselItem(
                              title: title,
                              imageUrl: url,
                            );
                          })
                          .where((e) => e.imageUrl.trim().isNotEmpty)
                          .toList();

                       if (items.isEmpty) {
                         return const SizedBox(
                           height: 100,
                           child: Center(child: Text('No media available.')),
                         );
                       }

                      return AutoScrollingMediaCarousel(
                        items: items, 
                        height: 260,
                      );
                    },
                  ),
                  const SizedBox(height: 32),

                  // Partners Section
                  _buildSectionHeader(context, 'Partners', onTap: () {
                     // Navigate to Partners list
                  }),
                  const SizedBox(height: 12),
                  StreamBuilder<QuerySnapshot<Map<String, dynamic>>>(
                    stream: FirebaseFirestore.instance
                        .collection('privileges')
                        .orderBy('createdAt', descending: true)
                        .limit(20)
                        .snapshots(),
                    builder: (context, snapshot) {
                      if (snapshot.hasError) {
                        return const SizedBox(
                          height: 200,
                          child: Center(child: Text('Failed to load partners')),
                        );
                      }
                      
                      final docs = snapshot.data?.docs ?? [];
                      final items = docs
                          .map((d) {
                            final data = d.data();
                            final imageUrl =
                                (data['logoUrl'] as String?)?.trim() ?? '';
                            final name =
                                (data['company'] as String?)?.trim() ??
                                    'Partner';
                            return (imageUrl.isEmpty)
                                ? null
                                : _PartnerCarouselItem(
                                    name: name,
                                    imageUrl: imageUrl,
                                  );
                          })
                          .whereType<_PartnerCarouselItem>()
                          .toList();

                      if (items.isEmpty) {
                        return const SizedBox(
                          height: 100,
                          child: Center(child: Text('No partners yet.')),
                        );
                      }

                      return AutoScrollingMemberCarousel(
                        height: 180,
                        children: items
                            .map(
                              (p) => _PartnerNetworkCard(
                                name: p.name,
                                imageUrl: p.imageUrl,
                              ),
                            )
                            .toList(),
                      );
                    },
                  ),
                  const SizedBox(height: 32),

                  // Events Section
                  _buildSectionHeader(context, 'Upcoming Events', onTap: () {
                      // Navigate to Events tab
                  }),
                  const SizedBox(height: 12),
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 0.0),
                    child: StreamBuilder<QuerySnapshot<Map<String, dynamic>>>(
                      stream: FirebaseFirestore.instance
                          .collection('events')
                          .orderBy('createdAt', descending: true)
                          .limit(10)
                          .snapshots(),
                      builder: (context, snapshot) {
                        if (snapshot.hasError) {
                          return const SizedBox(
                            height: 200,
                            child:
                                Center(child: Text('Failed to load events')),
                          );
                        }

                        final docs = snapshot.data?.docs ?? [];
                        final posterUrls = docs
                            .map((d) =>
                                (d.data()['posterUrl'] as String?)?.trim())
                            .where((u) => u != null && u.isNotEmpty)
                            .cast<String>()
                            .toList();

                        if (posterUrls.isEmpty) {
                            return const SizedBox(
                               height: 100,
                               child: Center(child: Text('No events found.')),
                             );
                        }

                        return _AutoScrollingEventAlbum(
                          posterUrls: posterUrls,
                        );
                      },
                    ),
                  ),
                  const SizedBox(height: 60), // Add extra bottom padding
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildSectionHeader(BuildContext context, String title, {VoidCallback? onTap}) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 20.0),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Row(
            children: [
              Container(
                width: 4,
                height: 24,
                decoration: BoxDecoration(
                  color: const Color(0xFFC5A059),
                  borderRadius: BorderRadius.circular(2),
                ),
              ),
              const SizedBox(width: 10),
              Text(
                title,
                style: const TextStyle(
                  color: Color(0xFF0D3B36),
                  fontWeight: FontWeight.bold,
                  fontSize: 18,
                  letterSpacing: 0.3,
                ),
              ),
            ],
          ),
          if (onTap != null)
            InkWell(
              onTap: onTap,
              borderRadius: BorderRadius.circular(12),
              child: Padding(
                padding: const EdgeInsets.all(8.0),
                child: Row(
                  children: const [
                    Text(
                      'View All',
                      style: TextStyle(
                        color: Color(0xFFC5A059), // Gold color
                        fontWeight: FontWeight.w600,
                        fontSize: 12,
                      ),
                    ),
                    SizedBox(width: 4),
                    Icon(
                      Icons.arrow_forward_ios_rounded,
                      size: 12,
                      color: Color(0xFFC5A059),
                    ),
                  ],
                ),
              ),
            ),
        ],
      ),
    );
  }
}

class _PartnerCarouselItem {
  final String name;
  final String imageUrl;

  const _PartnerCarouselItem({
    required this.name,
    required this.imageUrl,
  });
}

class _PartnerNetworkCard extends StatelessWidget {
  final String name;
  final String imageUrl;

  const _PartnerNetworkCard({
    required this.name,
    required this.imageUrl,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 160,
      margin: const EdgeInsets.only(right: 16, bottom: 12),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.06), // Slightly clearer shadow
            blurRadius: 12, // Softer blur
            offset: const Offset(0, 6),
          ),
        ],
        border: Border.all(color: Colors.grey.shade100), // Very subtle border
      ),
      child: Column(
        children: [
          Expanded(
            child: ClipRRect(
               borderRadius: const BorderRadius.vertical(top: Radius.circular(16)),
               child: Center(
                  child: Image.network(
                    imageUrl,
                    fit: BoxFit.cover,
                    width: double.infinity,
                    height: double.infinity,
                    errorBuilder: (context, error, stackTrace) {
                      return Container(
                        alignment: Alignment.center,
                        child: Icon(
                          Icons.store,
                          color: Colors.grey.withOpacity(0.3),
                          size: 40,
                        ),
                      );
                    },
                  ),
                ),
            ),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(8, 8, 8, 16),
            child: Text(
              name,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              textAlign: TextAlign.center,
              style: const TextStyle(
                color: Color(0xFF0D3B36), // Fixed: Dark Green for contrast
                fontWeight: FontWeight.w600,
                fontSize: 13,
                letterSpacing: 0.1,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _AutoScrollingEventAlbum extends StatefulWidget {
  final List<String> posterUrls;
  final Duration interval;

  const _AutoScrollingEventAlbum({
    required this.posterUrls,
    this.interval = const Duration(seconds: 4),
  });

  @override
  State<_AutoScrollingEventAlbum> createState() =>
      _AutoScrollingEventAlbumState();
}

class _AutoScrollingEventAlbumState extends State<_AutoScrollingEventAlbum> {
  late final PageController _controller;
  Timer? _timer;
  int _index = 0;

  @override
  void initState() {
    super.initState();
    _controller = PageController(viewportFraction: 0.75); // Slightly smaller viewport for better peek

    _timer = Timer.periodic(widget.interval, (_) {
      if (!mounted || widget.posterUrls.isEmpty) return;
      _index = (_index + 1) % widget.posterUrls.length;
      if (_controller.hasClients) {
          _controller.animateToPage(
            _index,
            duration: const Duration(milliseconds: 700),
            curve: Curves.easeOutCubic,
          );
      }
    });
  }

  @override
  void dispose() {
    _timer?.cancel();
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    if (widget.posterUrls.isEmpty) {
      return const SizedBox.shrink();
    }

    return SizedBox(
      height: 380,
      child: PageView.builder(
        controller: _controller,
        itemCount: widget.posterUrls.length,
        onPageChanged: (i) => _index = i,
        padEnds: true,
        itemBuilder: (context, i) {
          return AnimatedBuilder(
            animation: _controller,
            builder: (context, child) {
              double t = 0.0;
              if (_controller.position.hasContentDimensions) {
                final page =
                    _controller.page ?? _controller.initialPage.toDouble();
                t = (i - page).abs().clamp(0.0, 1.0);
              }

              final scale = 1.0 - (t * 0.12);
              final opacity = 1.0 - (t * 0.25);
              final translateY = t * 10;

              return Center(
                child: Opacity(
                  opacity: opacity,
                  child: Transform.translate(
                    offset: Offset(0, translateY),
                    child: Transform.scale(
                      scale: scale,
                      child: child,
                    ),
                  ),
                ),
              );
            },
            child: AspectRatio(
              aspectRatio: 0.70,
              child: Container(
                margin: const EdgeInsets.symmetric(horizontal: 10),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(18),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withOpacity(0.15),
                      blurRadius: 20,
                      offset: const Offset(0, 10),
                    ),
                  ],
                ),
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(18),
                  child: Builder(
                    builder: (context) {
                      final url = widget.posterUrls[i];
                      if (url.trim().isEmpty) {
                        return Container(
                          color: Colors.black.withOpacity(0.04),
                          alignment: Alignment.center,
                          child: const Icon(Icons.image_not_supported,
                              color: Colors.black45),
                        );
                      }
                      return Image.network(
                        url,
                        fit: BoxFit.cover,
                        errorBuilder: (context, error, stackTrace) {
                          return Container(
                            color: Colors.black.withOpacity(0.04),
                            alignment: Alignment.center,
                            child: const Icon(Icons.image_not_supported,
                                color: Colors.black45),
                          );
                        },
                      );
                    },
                  ),
                ),
              ),
            ),
          );
        },
      ),
    );
  }
}
