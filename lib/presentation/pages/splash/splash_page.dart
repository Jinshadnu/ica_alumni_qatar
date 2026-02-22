import 'dart:async';

import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';

import '../../routes/app_routes.dart';
import '../../providers/auth_provider.dart' as app_auth;

class SplashPage extends StatefulWidget {
  const SplashPage({super.key});

  @override
  State<SplashPage> createState() => _SplashPageState();
}

class _SplashPageState extends State<SplashPage>
    with SingleTickerProviderStateMixin {
  Timer? _timer;
  late final AnimationController _controller;
  late final Animation<double> _fade;
  late final Animation<double> _scale;
  late final Animation<Offset> _slide;

  @override
  void initState() {
    super.initState();

    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 800),
    );
    final curve =
        CurvedAnimation(parent: _controller, curve: Curves.easeOutCubic);
    _fade = Tween<double>(begin: 0, end: 1).animate(curve);
    _scale = Tween<double>(begin: 0.92, end: 1).animate(curve);
    _slide = Tween<Offset>(begin: const Offset(0, 0.08), end: Offset.zero)
        .animate(curve);
    _controller.forward();

    _timer = Timer(const Duration(seconds: 3), () async {
      if (!mounted) return;

      final hasSession = await app_auth.AuthProvider.hasSession();
      final user = FirebaseAuth.instance.currentUser;

      if (!mounted) return;

      if (hasSession && user != null) {
        Navigator.of(context).pushReplacementNamed(AppRoutes.dashboard);
        return;
      }

      Navigator.of(context).pushReplacementNamed(AppRoutes.onboarding);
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
    const darkGreen = Color(0xFF0D3B36);

    return Scaffold(
      backgroundColor: darkGreen,
      body: SafeArea(
        child: Center(
          child: Padding(
            padding: const EdgeInsets.all(24),
            child: FadeTransition(
              opacity: _fade,
              child: SlideTransition(
                position: _slide,
                child: ScaleTransition(
                  scale: _scale,
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      // Logo
                      Image.asset(
                        'assets/images/logo_transparent.png',
                        width: 200,
                        height: 200,
                        fit: BoxFit.contain,
                        errorBuilder: (context, error, stackTrace) {
                          return Icon(
                            Icons.school,
                            size: 80,
                            color: Colors.white.withOpacity(0.8),
                          );
                        },
                      ),
                      const SizedBox(height: 30),

                      const SizedBox(
                        width: 26,
                        height: 26,
                        child: CircularProgressIndicator(
                          strokeWidth: 2.5,
                          valueColor: AlwaysStoppedAnimation(Colors.white),
                        ),
                      ),
                      const SizedBox(height: 12),
                      Text(
                        'Loading...',
                        style: TextStyle(
                          color: Colors.white.withOpacity(0.85),
                          fontWeight: FontWeight.w600,
                          fontSize: 12,
                          letterSpacing: 0.2,
                        ),
                      ),

                      // Main Title
                      // const Text(
                      //   'ICA ALUMNI QATAR',
                      //   style: TextStyle(
                      //     color: Color(0xFF8F9BB3), // Greyish text color from design
                      //     fontSize: 24,
                      //     fontWeight: FontWeight.bold,
                      //     letterSpacing: 1.2,
                      //   ),
                      //   textAlign: TextAlign.center,
                      // ),
                      // const SizedBox(height: 8),

                      // Subtitle
                      // const Text(
                      //   'SCHOOL + PLUS TWO + COLLEGE',
                      //   style: TextStyle(
                      //     color: Color(0xFF6E7A8A), // Darker grey for subtitle
                      //     fontSize: 12,
                      //     fontWeight: FontWeight.w500,
                      //     letterSpacing: 1.0,
                      //   ),
                      //   textAlign: TextAlign.center,
                      // ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
