import 'dart:async';
import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../routes/app_routes.dart';
import '../../widgets/app_drawer.dart';
import '../../widgets/auto_scrolling_media_carousel.dart';

class EventsTabPage extends StatefulWidget {
  const EventsTabPage({super.key});

  @override
  State<EventsTabPage> createState() => _EventsTabPageState();
}

class _EventsTabPageState extends State<EventsTabPage> {
  int _selectedTabIndex = 0; // 0 for Events, 1 for Media

  @override
  void initState() {
    super.initState();
  }

  @override
  void dispose() {
    super.dispose();
  }



  Future<void> _openLink(String url) async {
    final uri = Uri.tryParse(url);
    if (uri == null) return;
    await launchUrl(uri, mode: LaunchMode.externalApplication);
  }

  @override
  Widget build(BuildContext context) {
    const darkGreen = Color(0xFF0D3B36);
    const goldColor = Color(0xFFC5A059);

    return Scaffold(
      backgroundColor: const Color(0xFFF9FAFB), // Softer background
      drawer: const AppDrawer(),
      appBar: AppBar(
        backgroundColor: darkGreen,
        elevation: 0,
        centerTitle: true,
        title: Text(
          _selectedTabIndex == 0 ? 'Events' : 'Media',
          style:
              const TextStyle(color: Colors.white, fontWeight: FontWeight.bold),
        ),
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: Colors.white),
          onPressed: () => Navigator.of(context).pop(),
        ),
        actions: [
          Builder(
            builder: (context) => IconButton(
              icon: const Icon(Icons.menu, color: Colors.white),
              onPressed: () {
                Scaffold.of(context).openDrawer();
              },
            ),
          ),
          IconButton(
              icon: const Icon(Icons.notifications_none, color: Colors.white),
              onPressed: () {}),
        ],
      ),
      body: Column(
        children: [
          // Header Background Extension
          Container(
            height: 30,
            decoration: const BoxDecoration(
              color: darkGreen,
              borderRadius: BorderRadius.only(
                bottomLeft: Radius.circular(30),
                bottomRight: Radius.circular(30),
              ),
            ),
          ),
          
          const SizedBox(height: 16),
          // Custom Tab Toggle
          Container(
            margin: const EdgeInsets.symmetric(horizontal: 40),
            height: 50,
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(25),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withOpacity(0.05),
                  blurRadius: 10,
                  offset: const Offset(0, 4),
                ),
              ],
            ),
            child: Stack(
              children: [
                // Animated Background
                AnimatedAlign(
                  alignment: _selectedTabIndex == 0 
                      ? Alignment.centerRight // Swapped: 0->Events (Right in UI?) No, 0 is Events, 1 is Media. 
                      // Wait, previously: Media(1), Events(0) in row. 
                      // Use simpler logic: 
                      // If 0 (Events) is selected, align to where "Events" text is. 
                      // If 1 (Media) is selected, align to where "Media" text is.
                      // Let's stick to standard order: [Media] [Events] as per previous code?
                      // Previous code: `_buildTab('Media', 1), _buildTab('Events', 0)`
                      // So 1 is Left, 0 is Right.
                      : Alignment.centerLeft, 
                  duration: const Duration(milliseconds: 250),
                  curve: Curves.easeInOut,
                  child: Container(
                    width: MediaQuery.of(context).size.width * 0.4, // Approx half of container width
                    margin: const EdgeInsets.all(4),
                    decoration: BoxDecoration(
                      color: darkGreen,
                      borderRadius: BorderRadius.circular(21),
                    ),
                  ),
                ),
                Row(
                  children: [
                    _buildTab('Media', 1),
                    _buildTab('Events', 0),
                  ],
                ),
              ],
            ),
          ),

          const SizedBox(height: 24),

          // Content
          Expanded(
            child: _selectedTabIndex == 0
                ? _buildEventsContent()
                : _buildMediaContent(),
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton(
        backgroundColor: darkGreen, // Gold for action
        foregroundColor: Colors.white,
        elevation: 4,
        onPressed: () {
          if (_selectedTabIndex == 0) {
            Navigator.of(context).pushNamed(AppRoutes.addEvent);
          } else {
            Navigator.of(context).pushNamed(AppRoutes.addMedia);
          }
        },
        child: const Icon(Icons.add, size: 28),
      ),
    );
  }

  Widget _buildTab(String title, int index) {
    final isSelected = _selectedTabIndex == index;
    return Expanded(
      child: GestureDetector(
        onTap: () {
          setState(() {
            _selectedTabIndex = index;
          });
        },
        child: Container(
          color: Colors.transparent, // Hit test
          alignment: Alignment.center,
          child: AnimatedDefaultTextStyle(
            duration: const Duration(milliseconds: 250),
            style: TextStyle(
              color: isSelected ? Colors.white : Colors.grey[600],
              fontWeight: FontWeight.bold,
              fontSize: 15,
            ),
            child: Text(title),
          ),
        ),
      ),
    );
  }

  Widget _buildMediaContent() {
    return Container(
      width: double.infinity,
      color: const Color(0xFFF9FAFB),
      child: StreamBuilder<QuerySnapshot<Map<String, dynamic>>>(
        stream: FirebaseFirestore.instance
            .collection('media')
            .orderBy('createdAt', descending: true)
            .limit(50)
            .snapshots(),
        builder: (context, snapshot) {
          if (snapshot.hasError) {
            return const Center(child: Text('Failed to load media.'));
          }
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }

          final docs = snapshot.data?.docs ?? [];
          final photos = docs.where((d) {
            final data = d.data();
            final type = data['type'] as String?;
            final photoUrl = data['photoUrl'] as String?;
            return (type == 'photo') ||
                (photoUrl != null && photoUrl.trim().isNotEmpty);
          }).map((d) {
             final data = d.data();
             final url = (data['photoUrl'] as String?) ?? (data['mediaUrl'] as String?) ?? '';
             final title = (data['title'] as String?) ?? '';
             return MediaCarouselItem(title: title, imageUrl: url);
          }).where((i) => i.imageUrl.isNotEmpty).toList();

          final videos = docs.where((d) {
            final data = d.data();
            final type = data['type'] as String?;
            final videoUrl = data['videoUrl'] as String?;
            return (type == 'video') ||
                (videoUrl != null && videoUrl.trim().isNotEmpty);
          }).map((d) {
             final data = d.data();
             final thumb = data['photoUrl'] as String?; // Video thumbnail
             final videoUrl = (data['videoUrl'] as String?) ?? (data['mediaUrl'] as String?) ?? '';
             final title = (data['title'] as String?) ?? '';
             return MediaCarouselItem(
               title: title, 
               imageUrl: thumb ?? 'https://via.placeholder.com/400x200.png?text=Video', 
               videoUrl: videoUrl,
               isVideo: true,
             );
          }).toList();

          final links = docs.where((d) {
            final data = d.data();
            final type = data['type'] as String?;
            final linkUrl = data['linkUrl'] as String?;
            return (type == 'link') ||
                (linkUrl != null && linkUrl.trim().isNotEmpty);
          }).toList();

          return SingleChildScrollView(
            physics: const ClampingScrollPhysics(),
            padding: const EdgeInsets.only(top: 10, bottom: 80),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                if (photos.isNotEmpty) ...[
                   _buildSectionTitle('Latest Photos'),
                   const SizedBox(height: 16),
                   AutoScrollingMediaCarousel(
                     items: photos,
                     height: 280,
                   ),
                   const SizedBox(height: 30),
                ],
                
                if (videos.isNotEmpty) ...[
                  _buildSectionTitle('Videos'),
                  const SizedBox(height: 16),
                  AutoScrollingMediaCarousel(
                    items: videos,
                    height: 250,
                    onTap: (item) {
                      if (item.videoUrl != null && item.videoUrl!.isNotEmpty) {
                        _openLink(item.videoUrl!);
                      }
                    },
                  ),
                   const SizedBox(height: 30),
                ],

                if (links.isNotEmpty) ...[
                  _buildSectionTitle('External Links'),
                  const SizedBox(height: 16),
                 _AutoScrollingLinksList(docs: links),
                ],
                
                if (photos.isEmpty && videos.isEmpty && links.isEmpty)
                   const Center(
                     child: Padding(
                       padding: EdgeInsets.only(top: 100),
                       child: Text("No media available yet.", style: TextStyle(color: Colors.grey)),
                     ),
                   ),
              ],
            ),
          );
        },
      ),
    );
  }

  Widget _buildSectionTitle(String title) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 24),
      child: Row(
        children: [
          Container(width: 4, height: 24, color: const Color(0xFFC5A059), margin: const EdgeInsets.only(right: 8)),
          Text(
            title,
            style: const TextStyle(
              fontSize: 20,
              fontWeight: FontWeight.bold,
              color: Color(0xFF0D3B36),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildLink(String platform, String url) {
    // Unused helper, replaced by _AutoScrollingLinksList
    return const SizedBox.shrink();
  }

  Widget _buildEventsContent() {
    return StreamBuilder<QuerySnapshot<Map<String, dynamic>>>(
      stream: FirebaseFirestore.instance
          .collection('events')
          .orderBy('eventDate', descending: false)
          .limit(50)
          .snapshots(),
      builder: (context, snapshot) {
        if (snapshot.hasError) {
          return const Center(child: Text('Failed to load events.'));
        }
        if (snapshot.connectionState == ConnectionState.waiting) {
          return const Center(child: CircularProgressIndicator());
        }

        final docs = snapshot.data?.docs ?? [];
        if (docs.isEmpty) {
          return Center(
             child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: const [
                   Icon(Icons.event_busy, size: 64, color: Colors.grey),
                   SizedBox(height: 16),
                   Text('No upcoming events.', style: TextStyle(color: Colors.grey)),
                ],
             ),
          );
        }

        return _AutoScrollingEventsList(docs: docs);
      },
    );
  }
}

class _AutoScrollingEventsList extends StatefulWidget {
  final List<QueryDocumentSnapshot<Map<String, dynamic>>> docs;

  const _AutoScrollingEventsList({required this.docs});

  @override
  State<_AutoScrollingEventsList> createState() =>
      _AutoScrollingEventsListState();
}

class _AutoScrollingEventsListState extends State<_AutoScrollingEventsList> {
  late PageController _pageController;
  int _currentPage = 0;
  Timer? _timer;
  bool _isAutoScrolling = true;

  @override
  void initState() {
    super.initState();
    _pageController = PageController(viewportFraction: 0.85);
    _startAutoScroll();
  }

  @override
  void dispose() {
    _timer?.cancel();
    _pageController.dispose();
    super.dispose();
  }

  void _startAutoScroll() {
    _timer?.cancel();
    _timer = Timer.periodic(const Duration(seconds: 4), (timer) {
      if (!mounted || !_isAutoScrolling || widget.docs.length <= 1) return;
      
      final nextIndex = (_currentPage + 1) % widget.docs.length;
      if (_pageController.hasClients) {
        _pageController.animateToPage(
          nextIndex,
          duration: const Duration(milliseconds: 600),
          curve: Curves.fastOutSlowIn,
        );
      }
    });
  }

  void _pauseAutoScroll() {
    setState(() => _isAutoScrolling = false);
    _timer?.cancel();
  }

  void _resumeAutoScroll() {
    setState(() => _isAutoScrolling = true);
    _startAutoScroll();
  }

  @override
  Widget build(BuildContext context) {
    final selectedIndex = _currentPage % widget.docs.length;
    final selectedDoc = widget.docs[selectedIndex].data();

    // Extract details
    final title = (selectedDoc['title'] as String?) ?? 'Untitled Event';
    final description = (selectedDoc['description'] as String?) ?? 'No description available.';
    final venue = (selectedDoc['venue'] as String?) ?? 'TBA';
    final status = (selectedDoc['status'] as String?) ?? 'Upcoming';
    
    // Date formatting
    final ts = selectedDoc['eventDate'];
    final DateTime? date = ts is Timestamp ? ts.toDate() : null;
    final String dateStr = date != null ? "${date.day}/${date.month}/${date.year}" : "Date TBA";
    final String timeStr = date != null ? "${date.hour}:${date.minute.toString().padLeft(2, '0')}" : "Time TBA";


    return SingleChildScrollView(
      child: Column(
        children: [
          const SizedBox(height: 10),
          // Carousel
          SizedBox(
            height: 400, // Taller for better visual
            child: PageView.builder(
              controller: _pageController,
              itemCount: widget.docs.length,
              onPageChanged: (int index) {
                setState(() {
                  _currentPage = index;
                });
              },
              itemBuilder: (context, index) {
                final data = widget.docs[index].data();
                final posterUrl = data['posterUrl'] as String?;
                
                final isCurrent = index == _currentPage;
                final double scale = isCurrent ? 1.0 : 0.9;
                final double opacity = isCurrent ? 1.0 : 0.6;

                return TweenAnimationBuilder(
                  duration: const Duration(milliseconds: 350),
                  tween: Tween<double>(begin: scale, end: scale),
                  builder: (context, double value, child) {
                    return Transform.scale(
                      scale: value,
                      child: Opacity(
                        opacity: opacity,
                        child: child,
                      ),
                    );
                  },
                  child: Container(
                    margin: const EdgeInsets.symmetric(horizontal: 0),
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(20),
                      boxShadow: [
                        BoxShadow(
                          color: Colors.black.withOpacity(0.2),
                          blurRadius: 15,
                          offset: const Offset(0, 8),
                        )
                      ],
                    ),
                    child: ClipRRect(
                      borderRadius: BorderRadius.circular(20),
                      child: Stack(
                        fit: StackFit.expand,
                        children: [
                          posterUrl == null || posterUrl.trim().isEmpty
                              ? Container(
                                  color: Colors.grey[800],
                                  child: const Center(child: Icon(Icons.event, size: 80, color: Colors.white24)),
                                )
                              : Image.network(
                                  posterUrl,
                                  fit: BoxFit.cover,
                                  errorBuilder: (_, __, ___) => Container(
                                    color: Colors.grey[800],
                                    child: const Center(child: Icon(Icons.broken_image, size: 50, color: Colors.white24)),
                                  ),
                                ),
                          
                          // Gradient Overlay
                          Container(
                            decoration: BoxDecoration(
                              gradient: LinearGradient(
                                begin: Alignment.topCenter,
                                end: Alignment.bottomCenter,
                                colors: [
                                  Colors.transparent,
                                  Colors.black.withOpacity(0.2),
                                  Colors.black.withOpacity(0.8),
                                ],
                                stops: const [0.6, 0.8, 1.0],
                              ),
                            ),
                          ),
                          
                          // Title Overlay on Card
                          if (isCurrent)
                          Positioned(
                            bottom: 20,
                            left: 20,
                            right: 20,
                            child: Column(
                               crossAxisAlignment: CrossAxisAlignment.start,
                               children: [
                                 Text(
                                   title,
                                   maxLines: 2,
                                   overflow: TextOverflow.ellipsis,
                                   style: const TextStyle(
                                     color: Colors.white,
                                     fontSize: 22,
                                     fontWeight: FontWeight.bold,
                                     shadows: [Shadow(color: Colors.black, blurRadius: 4)],
                                   ),
                                 ),
                                 const SizedBox(height: 4),
                                 Row(
                                   children: [
                                      const Icon(Icons.calendar_today, color: Color(0xFFC5A059), size: 14),
                                      const SizedBox(width: 6),
                                      Text(
                                        dateStr,
                                        style: const TextStyle(color: Colors.white70, fontSize: 14),
                                      ),
                                   ],
                                 ),
                               ],
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                );
              },
            ),
          ),
          
          const SizedBox(height: 24),

          // Indicators
          if (widget.docs.length > 1)
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: List.generate(widget.docs.length, (index) {
                final isActive = index == _currentPage;
                return AnimatedContainer(
                  duration: const Duration(milliseconds: 300),
                  margin: const EdgeInsets.symmetric(horizontal: 4),
                  height: 6,
                  width: isActive ? 30 : 6,
                  decoration: BoxDecoration(
                    color: isActive ? const Color(0xFF0D3B36) : Colors.grey[300],
                    borderRadius: BorderRadius.circular(3),
                  ),
                );
              }),
            ),

          const SizedBox(height: 32),

          // Detail Card
          Container(
             margin: const EdgeInsets.symmetric(horizontal: 20),
             padding: const EdgeInsets.all(24),
             decoration: BoxDecoration(
               color: Colors.white,
               borderRadius: BorderRadius.circular(20),
               boxShadow: [
                 BoxShadow(
                   color: Colors.black.withOpacity(0.05),
                   blurRadius: 20,
                   offset: const Offset(0, 5),
                 ),
               ],
             ),
             child: Column(
               crossAxisAlignment: CrossAxisAlignment.start,
               children: [
                 Row(
                   children: [
                      Container(
                        padding: const EdgeInsets.all(10),
                        decoration: BoxDecoration(
                          color: const Color(0xFF0D3B36).withOpacity(0.1),
                          shape: BoxShape.circle,
                        ),
                        child: const Icon(Icons.info_outline, color: Color(0xFF0D3B36)),
                      ),
                      const SizedBox(width: 16),
                      const Text(
                        "Event Details",
                        style: TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.bold,
                          color: Color(0xFF0D3B36),
                        ),
                      ),
                      const Spacer(),
                      // Status Chip
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                        decoration: BoxDecoration(
                          color: Colors.green.withOpacity(0.1),
                          borderRadius: BorderRadius.circular(20),
                        ),
                        child: Text(
                          status,
                          style: TextStyle(color: Colors.green[700], fontWeight: FontWeight.bold, fontSize: 12),
                        ),
                      ),
                   ],
                 ),
                 const SizedBox(height: 24),
                 
                 _buildDetailRow(Icons.description, "About", description),
                 const SizedBox(height: 20),
                 Divider(color: Colors.grey[100]),
                 const SizedBox(height: 20),
                 
                 Row(
                   children: [
                      Expanded(child: _buildDetailRow(Icons.calendar_month, "Date", dateStr)),
                      Expanded(child: _buildDetailRow(Icons.access_time, "Time", timeStr)),
                   ],
                 ),
                 const SizedBox(height: 20),
                 _buildDetailRow(Icons.location_on, "Venue", venue),
               ],
             ),
          ),
          
          const SizedBox(height: 40),
        ],
      ),
    );
  }

  Widget _buildDetailRow(IconData icon, String label, String value) {
     return Row(
       crossAxisAlignment: CrossAxisAlignment.start,
       children: [
          Icon(icon, size: 20, color: Colors.grey[400]),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  label,
                  style: TextStyle(
                    color: Colors.grey[500],
                    fontSize: 12,
                    fontWeight: FontWeight.w500,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  value,
                  style: const TextStyle(
                    color: Color(0xFF2D3333),
                    fontSize: 15,
                    height: 1.4,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ],
            ),
          ),
       ],
     );
  }
}

class _AutoScrollingLinksList extends StatefulWidget {
  final List<QueryDocumentSnapshot<Map<String, dynamic>>> docs;

  const _AutoScrollingLinksList({required this.docs});

  @override
  State<_AutoScrollingLinksList> createState() => _AutoScrollingLinksListState();
}

class _AutoScrollingLinksListState extends State<_AutoScrollingLinksList> {
  late PageController _controller;
  int _currentPage = 0;
  Timer? _timer;

  @override
  void initState() {
    super.initState();
    _controller = PageController(viewportFraction: 0.9);
    _startAutoScroll();
  }

  void _startAutoScroll() {
    _timer?.cancel();
    _timer = Timer.periodic(const Duration(seconds: 5), (timer) {
      if (!mounted || widget.docs.length <= 1) return;
      
      final nextIndex = (_currentPage + 1) % widget.docs.length;
      if (_controller.hasClients) {
        _controller.animateToPage(
          nextIndex,
          duration: const Duration(milliseconds: 600),
          curve: Curves.easeInOut,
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

  Future<void> _openLink(String url) async {
    final uri = Uri.tryParse(url);
    if (uri == null) return;
    await launchUrl(uri, mode: LaunchMode.externalApplication);
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        SizedBox(
          height: 120,
          child: PageView.builder(
            controller: _controller,
            itemCount: widget.docs.length,
            onPageChanged: (i) => setState(() => _currentPage = i),
            itemBuilder: (context, index) {
              final data = widget.docs[index].data();
              final title = (data['title'] as String?) ?? 'Link';
              final url = ((data['linkUrl'] as String?) ?? (data['mediaUrl'] as String?)) ?? '';
              
              final isCurrent = index == _currentPage;
              final scale = isCurrent ? 1.0 : 0.92;

              return TweenAnimationBuilder(
                duration: const Duration(milliseconds: 350),
                tween: Tween<double>(begin: scale, end: scale),
                builder: (context, double value, child) {
                  return Transform.scale(
                    scale: value,
                    child: child,
                  );
                },
                child: InkWell(
                  onTap: url.trim().isEmpty ? null : () => _openLink(url),
                  child: Container(
                    margin: const EdgeInsets.symmetric(horizontal: 5),
                    padding: const EdgeInsets.all(16),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(16),
                      border: Border.all(color: Colors.grey.shade200),
                      boxShadow: [
                        BoxShadow(
                          color: Colors.black.withOpacity(0.05),
                          blurRadius: 10,
                          offset: const Offset(0, 4),
                        ),
                      ],
                    ),
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          title,
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                          style: const TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.bold,
                            color: Color(0xFF0D3B36),
                          ),
                        ),
                        const SizedBox(height: 8),
                        Text(
                          url,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: const TextStyle(
                            fontSize: 13,
                            color: Colors.blueGrey,
                            decoration: TextDecoration.underline,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              );
            },
          ),
        ),
        const SizedBox(height: 12),
        if (widget.docs.length > 1)
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: List.generate(widget.docs.length, (index) {
              final isActive = index == _currentPage;
              return AnimatedContainer(
                duration: const Duration(milliseconds: 300),
                margin: const EdgeInsets.symmetric(horizontal: 4),
                height: 8,
                width: isActive ? 24 : 8,
                decoration: BoxDecoration(
                  color: isActive ? const Color(0xFF0D3B36) : Colors.grey.withOpacity(0.4),
                  borderRadius: BorderRadius.circular(4),
                ),
              );
            }),
          ),
      ],
    );
  }
}
