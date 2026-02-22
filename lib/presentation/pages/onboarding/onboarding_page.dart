import 'package:flutter/material.dart';
import '../../routes/app_routes.dart';

class OnboardingPage extends StatefulWidget {
  const OnboardingPage({super.key});

  @override
  State<OnboardingPage> createState() => _OnboardingPageState();
}

class _OnboardingPageState extends State<OnboardingPage> {
  final PageController _pageController = PageController();
  int _currentPage = 0;
  final Color _darkGreen = const Color(0xFF0D3B36);

  final List<Map<String, String>> _onboardingData = [
    {
      "title": "WELCOME\nTO\nICA ALUMNI QATAR",
      "text":
          "Access to this application is restricted to\nICA Alumni\nmembers currently residing in Qatar.",
      "image": "assets/images/logo_transparent.png",
    },
    {
      "title": "Are You Ready To\nTo Connect With\nICA Alumni Qatar?",
      "text": "",
      "image":
          "assets/images/onboarding_image.png", // Using logo as placeholder for illustration
    },
  ];

  void _onNext() {
    if (_currentPage < _onboardingData.length - 1) {
      _pageController.nextPage(
        duration: const Duration(milliseconds: 300),
        curve: Curves.easeInOut,
      );
    } else {
      Navigator.of(context).pushReplacementNamed(AppRoutes.authChoice);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: _darkGreen,
      body: SafeArea(
        bottom:
            false, // Allow white container to go to bottom edge if needed, but SafeArea usually good.
        // Design shows white card going to bottom.
        child: Column(
          children: [
            // Top Section (Image and Skip)
            Expanded(
              flex: 5,
              child: Stack(
                children: [
                  Center(
                    child: Padding(
                      padding: const EdgeInsets.all(40.0),
                      child: Image.asset(
                        _onboardingData[_currentPage]['image']!,
                        errorBuilder: (context, error, stackTrace) =>
                            const Icon(Icons.school,
                                size: 80, color: Colors.white),
                        fit: BoxFit.contain,
                      ),
                    ),
                  ),
                  Positioned(
                    top: 10,
                    right: 20,
                    child: TextButton(
                      onPressed: () => Navigator.of(context)
                          .pushReplacementNamed(AppRoutes.authChoice),
                      child: const Text(
                        'Skip',
                        style: TextStyle(
                          color: Colors.white,
                          fontSize: 16,
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),

            // Bottom Section (White Card)
            Expanded(
              flex: 5,
              child: Container(
                width: double.infinity,
                decoration: const BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.only(
                    topLeft: Radius.circular(30),
                    topRight: Radius.circular(30),
                  ),
                ),
                padding: const EdgeInsets.fromLTRB(32, 40, 32, 20),
                child: Column(
                  children: [
                    // Page Content
                    Expanded(
                      child: PageView.builder(
                        controller: _pageController,
                        onPageChanged: (value) =>
                            setState(() => _currentPage = value),
                        itemCount: _onboardingData.length,
                        itemBuilder: (context, index) {
                          final item = _onboardingData[index];
                          return SingleChildScrollView(
                            child: Column(
                              children: [
                                Text(
                                  item['title']!,
                                  textAlign: TextAlign.center,
                                  style: TextStyle(
                                    color: Colors.grey[800],
                                    fontSize: 26,
                                    fontWeight: FontWeight.bold,
                                    height: 1.3,
                                    letterSpacing: 0.5,
                                  ),
                                ),
                                if (item['text']!.isNotEmpty) ...[
                                  const SizedBox(height: 24),
                                  Text(
                                    item['text']!,
                                    textAlign: TextAlign.center,
                                    style: TextStyle(
                                      color: Colors.grey[600],
                                      fontSize: 15,
                                      height: 1.5,
                                    ),
                                  ),
                                ]
                              ],
                            ),
                          );
                        },
                      ),
                    ),

                    // Controls
                    Column(
                      children: [
                        SizedBox(
                          width: double.infinity,
                          height: 50,
                          child: ElevatedButton(
                            onPressed: _onNext,
                            style: ElevatedButton.styleFrom(
                              backgroundColor: _darkGreen,
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(25),
                              ),
                              elevation: 2,
                            ),
                            child: Text(
                              _currentPage == _onboardingData.length - 1
                                  ? "Get Started"
                                  : "Next",
                              style: const TextStyle(
                                color: Colors.white,
                                fontSize: 18,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                          ),
                        ),
                        const SizedBox(height: 24),
                        Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: List.generate(
                            _onboardingData.length,
                            (index) => AnimatedContainer(
                              duration: const Duration(milliseconds: 300),
                              margin: const EdgeInsets.symmetric(horizontal: 5),
                              width: _currentPage == index
                                  ? 24
                                  : 10, // elongated when active
                              height: 10,
                              decoration: BoxDecoration(
                                shape: _currentPage == index
                                    ? BoxShape.rectangle
                                    : BoxShape.circle,
                                borderRadius: _currentPage == index
                                    ? BorderRadius.circular(5)
                                    : null,
                                color: _currentPage == index
                                    ? _darkGreen
                                    : Colors.grey.shade300,
                              ),
                            ),
                          ),
                        ),
                        const SizedBox(height: 10),
                      ],
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
