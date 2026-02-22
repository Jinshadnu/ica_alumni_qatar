import 'dart:async';
import 'package:flutter/material.dart';

class AutoScrollingMemberCarousel extends StatefulWidget {
  final List<Widget> children;
  final double height;

  const AutoScrollingMemberCarousel({
    super.key,
    required this.children,
    this.height = 180,
  });

  @override
  State<AutoScrollingMemberCarousel> createState() => _AutoScrollingMemberCarouselState();
}

class _AutoScrollingMemberCarouselState extends State<AutoScrollingMemberCarousel> {
  late PageController _pageController;
  int _currentPage = 0;
  Timer? _timer;

  @override
  void initState() {
    super.initState();
    _pageController = PageController(viewportFraction: 0.45); // Show multiple items
    _startAutoScroll();
  }

  @override
  void dispose() {
    _timer?.cancel();
    _pageController.dispose();
    super.dispose();
  }

  void _startAutoScroll() {
    _timer = Timer.periodic(const Duration(seconds: 3), (Timer timer) {
      if (_currentPage < widget.children.length - 1) {
        _currentPage++;
      } else {
        _currentPage = 0;
      }

      if (_pageController.hasClients) {
        _pageController.animateToPage(
          _currentPage,
          duration: const Duration(milliseconds: 350),
          curve: Curves.easeIn,
        );
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: widget.height,
      child: PageView.builder(
        controller: _pageController,
        padEnds: false, // Start from left
        itemCount: widget.children.length,
        onPageChanged: (int index) {
          setState(() {
            _currentPage = index;
          });
        },
        itemBuilder: (context, index) {
          return Padding(
            padding: const EdgeInsets.only(left: 16.0), // Spacing between items
            child: widget.children[index],
          );
        },
      ),
    );
  }
}
