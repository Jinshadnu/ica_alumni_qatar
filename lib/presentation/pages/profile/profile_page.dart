import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import 'edit_profile_page.dart';
import 'security_page.dart';
import 'settings_page.dart';

import '../../providers/auth_provider.dart';
import '../../routes/app_routes.dart';

class ProfilePage extends StatelessWidget {
  const ProfilePage({super.key});

  @override
  Widget build(BuildContext context) {
    // Dark green color from the design (approximate)
    const darkGreen = Color(0xFF0D3B36);

    final auth = context.watch<AuthProvider>();
    final uid = auth.currentUser?.uid;

    return Scaffold(
      backgroundColor: darkGreen,
      appBar: AppBar(
        backgroundColor: darkGreen,
        elevation: 0,
        automaticallyImplyLeading: false, // Custom leading
        title: Row(
          children: [
            Image.asset(
              'assets/images/ica_logo.jpg',
              height: 30,
              width: 30,
              errorBuilder: (context, error, stackTrace) => const Icon(
                  Icons.verified_user,
                  color: Colors.white,
                  size: 30),
            ),
            const SizedBox(width: 8),
            IconButton(
              icon: const Icon(Icons.arrow_back, color: Colors.white),
              onPressed: () => Navigator.of(context).pop(),
              padding: EdgeInsets.zero,
              constraints: const BoxConstraints(),
            ),
            Expanded(
              child: Text(
                'Profile',
                textAlign: TextAlign.center,
                style: const TextStyle(
                  color: Colors.white,
                  fontWeight: FontWeight.w500,
                  fontSize: 18,
                ),
              ),
            ),
            // Spacer to balance the leading width (Logo + Arrow approx 30+8+24 = 62)
            const SizedBox(width: 60),
          ],
        ),
        centerTitle: false, // We handle centering manually in Row
        actions: [
          IconButton(
            icon: const Icon(Icons.menu, color: Colors.white),
            onPressed: () {},
          ),
          Padding(
            padding: const EdgeInsets.only(right: 16.0),
            child: IconButton(
              icon: const Icon(Icons.notifications_none, color: Colors.white),
              onPressed: () {},
            ),
          ),
        ],
      ),
      body: Stack(
        alignment: Alignment.topCenter,
        children: [
          // White Container
          Container(
            margin: const EdgeInsets.only(top: 80),
            decoration: const BoxDecoration(
              color: Color(0xFFF9F9F9), // Slightly off-white/greyish for bg
              borderRadius: BorderRadius.only(
                topLeft: Radius.circular(30),
                topRight: Radius.circular(30),
              ),
            ),
            child: Column(
              children: [
                const SizedBox(height: 70), // Space for profile image
                if (uid == null)
                  Text(
                    auth.currentUser?.displayName ?? '',
                    style: const TextStyle(
                      fontSize: 20,
                      fontWeight: FontWeight.bold,
                      color: Colors.black87,
                    ),
                  )
                else
                  StreamBuilder<DocumentSnapshot<Map<String, dynamic>>>(
                    stream: FirebaseFirestore.instance
                        .collection('users')
                        .doc(uid)
                        .snapshots(),
                    builder: (context, snapshot) {
                      final data = snapshot.data?.data();
                      final fromDb = (data?['name'] as String?)?.trim();
                      final fromAuth = auth.currentUser?.displayName?.trim();
                      final name = (fromDb != null && fromDb.isNotEmpty)
                          ? fromDb
                          : (fromAuth ?? '');

                      return Text(
                        name,
                        style: const TextStyle(
                          fontSize: 20,
                          fontWeight: FontWeight.bold,
                          color: Colors.black87,
                        ),
                      );
                    },
                  ),
                const SizedBox(height: 4),
                const Text(
                  'REG:- ICAAQ/0001',
                  style: TextStyle(
                    fontSize: 14,
                    color: Colors.grey,
                    fontWeight: FontWeight.w500,
                  ),
                ),
                const SizedBox(height: 30),
                Expanded(
                  child: ListView(
                    padding: const EdgeInsets.symmetric(horizontal: 24),
                    children: [
                      _buildProfileItem(Icons.person_outline, 'Edit Profile',
                          () {
                        Navigator.of(context).push(
                          MaterialPageRoute(
                            builder: (context) => const EditProfilePage(),
                          ),
                        );
                      }),
                      _buildProfileItem(Icons.security_outlined, 'Security',
                          () {
                        Navigator.of(context).push(
                          MaterialPageRoute(
                            builder: (context) => const SecurityPage(),
                          ),
                        );
                      }),
                      _buildProfileItem(Icons.settings_outlined, 'Setting', () {
                        Navigator.of(context).push(
                          MaterialPageRoute(
                            builder: (context) => const SettingsPage(),
                          ),
                        );
                      }),
                      _buildProfileItem(Icons.help_outline, 'Help', () {}),
                      _buildProfileItem(Icons.logout, 'Logout', () async {
                        try {
                          await context.read<AuthProvider>().signOut();
                        } catch (_) {
                          // If signOut fails, still continue navigation.
                        }
                        if (!context.mounted) return;
                        Navigator.of(context).pushNamedAndRemoveUntil(
                          AppRoutes.login,
                          (route) => false,
                        );
                      }),
                    ],
                  ),
                ),
              ],
            ),
          ),
          // Profile Image
          Positioned(
            top: 20,
            child: Container(
              padding: const EdgeInsets.all(4),
              decoration: const BoxDecoration(
                color: Colors.white,
                shape: BoxShape.circle,
              ),
              child: const CircleAvatar(
                radius: 50,
                backgroundColor: Colors.grey,
                // Replace with actual image asset or network image
                // backgroundImage: AssetImage('assets/images/user.png'),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildProfileItem(IconData icon, String title, VoidCallback onTap) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 24),
      child: InkWell(
        onTap: onTap,
        child: Row(
          children: [
            Icon(icon, size: 28, color: Colors.grey[700]),
            const SizedBox(width: 20),
            Text(
              title,
              style: TextStyle(
                fontSize: 16,
                color: Colors.grey[800],
                fontWeight: FontWeight.w500,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
