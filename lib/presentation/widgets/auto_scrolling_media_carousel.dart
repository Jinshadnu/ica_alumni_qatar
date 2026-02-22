import 'dart:async';
import 'package:flutter/material.dart';

class MediaCarouselItem {
  final String title;
  final String imageUrl;
  final String? videoUrl; // Optional for future
  final String? linkUrl; // Optional for future
  final bool isVideo;

  const MediaCarouselItem({
    required this.title,
    required this.imageUrl,
    this.videoUrl,
    this.linkUrl,
    this.isVideo = false, 
  });
}

class AutoScrollingMediaCarousel extends StatefulWidget {
  final List<MediaCarouselItem> items;
  final Duration interval;
  final double height;
  final Function(MediaCarouselItem)? onTap;

  const AutoScrollingMediaCarousel({
    super.key,
    required this.items,
    this.interval = const Duration(seconds: 3),
    this.height = 200,
    this.onTap,
  });

  @override
  State<AutoScrollingMediaCarousel> createState() =>
      _AutoScrollingMediaCarouselState();
}

class _AutoScrollingMediaCarouselState
    extends State<AutoScrollingMediaCarousel> {
  late final PageController _controller;
  Timer? _timer;
  int _index = 0;

  @override
  void initState() {
    super.initState();
    _controller = PageController(viewportFraction: 0.92);
    _startAutoScroll();
  }

  void _startAutoScroll() {
    _timer?.cancel();
    _timer = Timer.periodic(widget.interval, (_) {
      if (!mounted || widget.items.length <= 1) return;
      _index = (_index + 1) % widget.items.length;
      if (_controller.hasClients) {
        _controller.animateToPage(
          _index,
          duration: const Duration(milliseconds: 450),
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
    if (widget.items.isEmpty) {
      return SizedBox(
        height: widget.height,
        child: const Center(child: Text('No media available')),
      );
    }

    return Column(
      children: [
        SizedBox(
          height: widget.height,
          child: PageView.builder(
            controller: _controller,
            itemCount: widget.items.length,
            onPageChanged: (i) {
                setState(() => _index = i);
            },
            itemBuilder: (context, i) {
              final item = widget.items[i];
              // Calculate scale
              // Since we don't have real index in onPageChanged for strict check in builder loop (which can go infinite if we wanted), 
              // but here we use simple 0..N, so i == _index works.
              
              final isCurrent = i == _index;
              return Transform.scale(
                scale: isCurrent ? 1.0 : 0.95,
                child: GestureDetector(
                  onTap: () => widget.onTap?.call(item),
                  child: Container(
                    margin: const EdgeInsets.symmetric(horizontal: 5),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(20),
                      boxShadow: [
                        BoxShadow(
                          color: Colors.black.withOpacity(0.1),
                          blurRadius: 10,
                          offset: const Offset(0, 5),
                        )
                      ],
                    ),
                    child: ClipRRect(
                      borderRadius: BorderRadius.circular(20),
                      child: Stack(
                        fit: StackFit.expand,
                        children: [
                          Image.network(
                            item.imageUrl,
                            fit: BoxFit.cover,
                            errorBuilder: (context, error, stackTrace) =>
                                Container(
                              color: Colors.grey[200],
                              child: const Icon(Icons.broken_image,
                                  color: Colors.grey),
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
                                  Colors.black.withOpacity(0.7),
                                ],
                                stops: const [0.6, 1.0],
                              ),
                            ),
                          ),
                          // Title
                          Positioned(
                            left: 16,
                            right: 16,
                            bottom: 16,
                            child: item.title.isNotEmpty
                                ? Text(
                                    item.title,
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                    style: const TextStyle(
                                      color: Colors.white,
                                      fontSize: 16,
                                      fontWeight: FontWeight.bold,
                                      shadows: [
                                        Shadow(
                                            color: Colors.black45,
                                            blurRadius: 2,
                                            offset: Offset(0, 1))
                                      ],
                                    ),
                                  )
                                : const SizedBox.shrink(),
                          ),
                          // Play Icon if video
                          if (item.isVideo)
                            const Center(
                              child: Icon(
                                Icons.play_circle_fill,
                                color: Colors.white,
                                size: 50,
                              ),
                            ),
                        ],
                      ),
                    ),
                  ),
                ),
              );
            },
          ),
        ),
        const SizedBox(height: 12),
        // Dots
        if (widget.items.length > 1)
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: List.generate(widget.items.length, (index) {
              final isActive = index == _index;
              return AnimatedContainer(
                duration: const Duration(milliseconds: 300),
                margin: const EdgeInsets.symmetric(horizontal: 4),
                height: 8,
                width: isActive ? 24 : 8,
                decoration: BoxDecoration(
                  color: isActive
                      ? const Color(0xFF0D3B36)
                      : Colors.grey.withOpacity(0.4),
                  borderRadius: BorderRadius.circular(4),
                ),
              );
            }),
          ),
      ],
    );
  }
}
