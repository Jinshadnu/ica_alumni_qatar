import 'dart:io';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_storage/firebase_storage.dart';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:provider/provider.dart';

import '../../providers/auth_provider.dart' as app_auth;
import '../../routes/app_routes.dart';
import '../../widgets/app_drawer.dart';
import '../profile/edit_profile_page.dart';
import '../profile/security_page.dart';
import '../profile/settings_page.dart';

class ProfileTabPage extends StatefulWidget {
  const ProfileTabPage({super.key});

  @override
  State<ProfileTabPage> createState() => _ProfileTabPageState();
}

class _ProfileTabPageState extends State<ProfileTabPage> {
  final FirebaseAuth _auth = FirebaseAuth.instance;
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;
  final FirebaseStorage _storage = FirebaseStorage.instance;
  final ImagePicker _imagePicker = ImagePicker();

  Stream<DocumentSnapshot<Map<String, dynamic>>>? _userStream;
  String? _currentUid;
  bool _isUploadingImage = false;

  @override
  void initState() {
    super.initState();
    final user = _auth.currentUser;
    if (user != null) {
      _currentUid = user.uid;
      _userStream = _firestore.collection('users').doc(user.uid).snapshots();
    }
  }

  Future<void> _logout() async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Logout'),
        content: const Text('Are you sure you want to logout?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Cancel'),
          ),
          TextButton(
            onPressed: () => Navigator.pop(context, true),
            child: const Text('Logout', style: TextStyle(color: Colors.red)),
          ),
        ],
      ),
    );

    if (confirmed == true && mounted) {
      try {
        await context.read<app_auth.AuthProvider>().signOut();
        if (mounted) {
          Navigator.of(context).pushReplacementNamed(AppRoutes.login);
        }
      } catch (e) {
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(content: Text('Logout failed: \$e')),
          );
        }
      }
    }
  }

  double _completionPercent(Map<String, dynamic> profile) {
    final requiredKeys = <String, String>{
      'name': 'Name',
      'email': 'Email',
      'mobile': 'Mobile',
      'qid': 'QID',
      'bloodGroup': 'Blood Group',
      'whatsapp': 'Whatsapp',
      'keralaHome': 'Kerala Address (Home)',
      'keralaPlace': 'Kerala Address (Place)',
      'keralaDistrict': 'Kerala Address (District)',
      'qatarLocation': 'Qatar Location',
      'company': 'Company Name',
      'designation': 'Designation',
      'photoUrl': 'Profile Image',
    };

    final filled = requiredKeys.keys.where((k) {
      final v = profile[k];
      return v != null && v.toString().trim().isNotEmpty;
    }).length;

    return requiredKeys.isEmpty ? 0 : filled / requiredKeys.length;
  }

  List<String> _missingItems(Map<String, dynamic> profile) {
    final requiredKeys = <String, String>{
      'name': 'Name',
      'email': 'Email',
      'mobile': 'Mobile',
      'qid': 'QID',
      'bloodGroup': 'Blood Group',
      'whatsapp': 'Whatsapp',
      'keralaHome': 'Kerala Address (Home)',
      'keralaPlace': 'Kerala Address (Place)',
      'keralaDistrict': 'Kerala Address (District)',
      'qatarLocation': 'Qatar Location',
      'company': 'Company Name',
      'designation': 'Designation',
      'photoUrl': 'Profile Image',
    };

    return requiredKeys.entries
        .where((e) {
          final v = profile[e.key];
          return v == null || v.toString().trim().isEmpty;
        })
        .map((e) => e.value)
        .toList();
  }

  Future<void> _pickImage() async {
    showModalBottomSheet(
      context: context,
      builder: (context) => SafeArea(
        child: Wrap(
          children: [
            ListTile(
              leading: const Icon(Icons.camera_alt),
              title: const Text('Camera'),
              onTap: () {
                Navigator.pop(context);
                _getImage(ImageSource.camera);
              },
            ),
            ListTile(
              leading: const Icon(Icons.photo_library),
              title: const Text('Gallery'),
              onTap: () {
                Navigator.pop(context);
                _getImage(ImageSource.gallery);
              },
            ),
          ],
        ),
      ),
    );
  }

  Future<void> _getImage(ImageSource source) async {
    try {
      final XFile? pickedFile = await _imagePicker.pickImage(
        source: source,
        maxWidth: 1024,
        maxHeight: 1024,
        imageQuality: 85,
      );

      if (pickedFile == null) return;

      final file = File(pickedFile.path);
      await _uploadProfileImage(file);
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Error picking image: $e')),
        );
      }
    }
  }

  Future<void> _uploadProfileImage(File file) async {
    if (_currentUid == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('User not logged in')),
      );
      return;
    }

    setState(() {
      _isUploadingImage = true;
    });

    try {
      final ref = _storage.ref().child('users/$_currentUid/profile.jpg');

      final metadata = SettableMetadata(
        contentType: 'image/jpeg',
        customMetadata: {'uploadedAt': DateTime.now().toIso8601String()},
      );

      await ref.putFile(file, metadata);
      final downloadUrl = await ref.getDownloadURL();

      await _firestore.collection('users').doc(_currentUid).update({
        'photoUrl': downloadUrl,
        'updatedAt': FieldValue.serverTimestamp(),
      });

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Profile image updated successfully')),
        );
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Failed to upload image: $e')),
        );
      }
    } finally {
      if (mounted) {
        setState(() {
          _isUploadingImage = false;
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    const darkGreen = Color(0xFF0D3B36);

    return StreamBuilder<DocumentSnapshot<Map<String, dynamic>>>(
      stream: _userStream,
      builder: (context, snapshot) {
        final userData = snapshot.data?.data() ?? {};
        final profile = <String, dynamic>{
          'name': userData['name'] ?? 'Unknown',
          'email': userData['email'] ?? '',
          'mobile': userData['mobile'] ?? '',
          'qid': userData['qid'] ?? '',
          'bloodGroup': userData['bloodGroup'] ?? '',
          'whatsapp': userData['whatsapp'] ?? '',
          'keralaHome': userData['keralaHome'] ?? '',
          'keralaPlace': userData['keralaPlace'] ?? '',
          'keralaDistrict': userData['keralaDistrict'] ?? '',
          'qatarLocation': userData['qatarLocation'] ?? '',
          'company': userData['company'] ?? '',
          'designation': userData['designation'] ?? '',
          'photoUrl': userData['photoUrl'] ?? '',
        };

        final percent = _completionPercent(profile);
        final percentLabel = (percent * 100).round();
        final missing = _missingItems(profile);

        return Scaffold(
          backgroundColor: darkGreen,
          drawer: const AppDrawer(),
          appBar: AppBar(
            backgroundColor: darkGreen,
            elevation: 0,
            automaticallyImplyLeading: false,
            title: Row(
              children: [
                Image.asset(
                  'assets/images/ica_logo.jpg',
                  height: 26,
                  width: 26,
                  errorBuilder: (context, error, stackTrace) => const Icon(
                      Icons.verified_user,
                      color: Colors.white,
                      size: 26),
                ),
                const SizedBox(width: 8),
                IconButton(
                  icon: const Icon(Icons.arrow_back, color: Colors.white),
                  onPressed: () => Navigator.of(context).maybePop(),
                  padding: EdgeInsets.zero,
                  constraints: const BoxConstraints(),
                ),
                Expanded(
                  child: Text(
                    'Profile',
                    textAlign: TextAlign.center,
                    style: const TextStyle(
                      color: Colors.white,
                      fontWeight: FontWeight.w600,
                      fontSize: 18,
                    ),
                  ),
                ),
                const SizedBox(width: 34),
              ],
            ),
            actions: [
              IconButton(
                icon: const Icon(Icons.menu, color: Colors.white),
                onPressed: () {
                  Scaffold.of(context).openDrawer();
                },
              ),
              Padding(
                padding: const EdgeInsets.only(right: 12.0),
                child: IconButton(
                  icon:
                      const Icon(Icons.notifications_none, color: Colors.white),
                  onPressed: () {},
                ),
              ),
            ],
          ),
          body: Stack(
            alignment: Alignment.topCenter,
            children: [
              Container(
                margin: const EdgeInsets.only(top: 80),
                decoration: const BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.only(
                    topLeft: Radius.circular(30),
                    topRight: Radius.circular(30),
                  ),
                ),
                child: ListView(
                  padding: const EdgeInsets.fromLTRB(16, 92, 16, 24),
                  children: [
                    // User Name
                    Text(
                      profile['name'] ?? 'Unknown',
                      textAlign: TextAlign.center,
                      style: const TextStyle(
                        fontSize: 22,
                        fontWeight: FontWeight.w800,
                        color: Colors.black87,
                      ),
                    ),
                    const SizedBox(height: 6),
                    // UID Display
                    Text(
                      'UID: ${_currentUid ?? "Not Available"}',
                      textAlign: TextAlign.center,
                      style: const TextStyle(
                        fontSize: 12,
                        color: Colors.grey,
                        fontWeight: FontWeight.w500,
                        letterSpacing: 0.4,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      "QID: ${profile['qid']?.toString().isNotEmpty == true ? profile['qid'] : "Not Available"}",
                      textAlign: TextAlign.center,
                      style: const TextStyle(
                        fontSize: 14,
                        color: Colors.grey,
                        fontWeight: FontWeight.w600,
                        letterSpacing: 0.4,
                      ),
                    ),
                    const SizedBox(height: 18),

                    // Profile completion card
                    Container(
                      padding: const EdgeInsets.all(20),
                      decoration: BoxDecoration(
                        gradient: LinearGradient(
                          begin: Alignment.topLeft,
                          end: Alignment.bottomRight,
                          colors: [
                            Colors.white,
                            const Color(0xFFF8FAF9),
                          ],
                        ),
                        borderRadius: BorderRadius.circular(20),
                        boxShadow: [
                          BoxShadow(
                            color: const Color(0xFF0D3B36).withOpacity(0.08),
                            blurRadius: 20,
                            offset: const Offset(0, 4),
                          ),
                        ],
                        border: Border.all(
                          color: const Color(0xFF0D3B36).withOpacity(0.08),
                          width: 1,
                        ),
                      ),
                      child: Row(
                        children: [
                          Container(
                            width: 90,
                            height: 90,
                            decoration: BoxDecoration(
                              shape: BoxShape.circle,
                              boxShadow: [
                                BoxShadow(
                                  color:
                                      const Color(0xFF0D3B36).withOpacity(0.15),
                                  blurRadius: 15,
                                  offset: const Offset(0, 5),
                                ),
                              ],
                            ),
                            child: CustomPaint(
                              size: const Size(90, 90),
                              painter: _CircularProgressPainter(
                                progress: percent,
                                backgroundColor: const Color(0xFFE8EEEA),
                                progressGradient: const LinearGradient(
                                  colors: [
                                    Color(0xFF1B5E20),
                                    Color(0xFF2E7D32),
                                    Color(0xFF4CAF50),
                                  ],
                                  stops: [0.0, 0.5, 1.0],
                                ),
                                strokeWidth: 10,
                              ),
                              child: Center(
                                child: Container(
                                  padding: const EdgeInsets.all(12),
                                  decoration: BoxDecoration(
                                    color: Colors.white,
                                    shape: BoxShape.circle,
                                    boxShadow: [
                                      BoxShadow(
                                        color: Colors.black.withOpacity(0.05),
                                        blurRadius: 8,
                                        offset: const Offset(0, 2),
                                      ),
                                    ],
                                  ),
                                  child: Column(
                                    mainAxisSize: MainAxisSize.min,
                                    children: [
                                      Text(
                                        '$percentLabel%',
                                        style: const TextStyle(
                                          fontSize: 18,
                                          fontWeight: FontWeight.w900,
                                          color: Color(0xFF1B5E20),
                                          letterSpacing: -0.5,
                                        ),
                                      ),
                                      const Text(
                                        'Done',
                                        style: TextStyle(
                                          fontSize: 9,
                                          fontWeight: FontWeight.w600,
                                          color: Colors.black45,
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                              ),
                            ),
                          ),
                          const SizedBox(width: 20),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Row(
                                  children: [
                                    Container(
                                      padding: const EdgeInsets.symmetric(
                                        horizontal: 10,
                                        vertical: 4,
                                      ),
                                      decoration: BoxDecoration(
                                        color: percent >= 1.0
                                            ? const Color(0xFFE8F5E9)
                                            : const Color(0xFFFFF3E0),
                                        borderRadius: BorderRadius.circular(20),
                                      ),
                                      child: Text(
                                        percent >= 1.0
                                            ? 'Completed'
                                            : 'In Progress',
                                        style: TextStyle(
                                          fontSize: 11,
                                          fontWeight: FontWeight.w700,
                                          color: percent >= 1.0
                                              ? const Color(0xFF2E7D32)
                                              : const Color(0xFFEF6C00),
                                        ),
                                      ),
                                    ),
                                  ],
                                ),
                                const SizedBox(height: 10),
                                const Text(
                                  'Profile Completion',
                                  style: TextStyle(
                                    fontSize: 18,
                                    fontWeight: FontWeight.w800,
                                    color: Color(0xFF0D3B36),
                                    letterSpacing: -0.3,
                                  ),
                                ),
                                const SizedBox(height: 6),
                                Text(
                                  missing.isEmpty
                                      ? "🎉 Excellent! Your profile is fully complete."
                                      : "${missing.length} item${missing.length > 1 ? 's' : ''} remaining to complete your profile",
                                  style: const TextStyle(
                                    color: Colors.black54,
                                    fontWeight: FontWeight.w500,
                                    fontSize: 13,
                                    height: 1.4,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ),

                    const SizedBox(height: 24),

                    _buildProfileItem(Icons.person_outline, 'Edit Profile', () {
                      Navigator.of(context).push(
                        MaterialPageRoute(
                          builder: (context) => const EditProfilePage(),
                        ),
                      );
                    }),
                    _buildProfileItem(Icons.security_outlined, 'Security', () {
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
                    _buildProfileItem(Icons.logout, 'Logout', _logout),
                  ],
                ),
              ),

              // Avatar overlay with camera button
              Positioned(
                top: 20,
                child: GestureDetector(
                  onTap: _isUploadingImage ? null : _pickImage,
                  child: Container(
                    padding: const EdgeInsets.all(4),
                    decoration: const BoxDecoration(
                      color: Colors.white,
                      shape: BoxShape.circle,
                    ),
                    child: Stack(
                      children: [
                        CircleAvatar(
                          radius: 50,
                          backgroundColor: Colors.grey,
                          backgroundImage: (profile['photoUrl'] != null &&
                                  profile['photoUrl']
                                      .toString()
                                      .trim()
                                      .isNotEmpty)
                              ? NetworkImage(profile['photoUrl'].toString())
                              : null,
                          child: (profile['photoUrl'] == null ||
                                  profile['photoUrl'].toString().trim().isEmpty)
                              ? const Icon(Icons.person,
                                  size: 46, color: Colors.white)
                              : null,
                        ),
                        if (_isUploadingImage)
                          Positioned.fill(
                            child: Container(
                              decoration: BoxDecoration(
                                color: Colors.black54,
                                shape: BoxShape.circle,
                              ),
                              child: const Center(
                                child: CircularProgressIndicator(
                                  color: Colors.white,
                                  strokeWidth: 2,
                                ),
                              ),
                            ),
                          ),
                        Positioned(
                          bottom: 0,
                          right: 0,
                          child: Container(
                            padding: const EdgeInsets.all(4),
                            decoration: BoxDecoration(
                              color: const Color(0xFF0D3B36),
                              shape: BoxShape.circle,
                              border: Border.all(color: Colors.white, width: 2),
                            ),
                            child: const Icon(
                              Icons.camera_alt,
                              size: 18,
                              color: Colors.white,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  Widget _buildProfileItem(IconData icon, String title, VoidCallback onTap) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 24),
      child: InkWell(
        onTap: onTap,
        child: Row(
          children: [
            Icon(icon, size: 26, color: Colors.grey[700]),
            const SizedBox(width: 18),
            Text(
              title,
              style: TextStyle(
                fontSize: 16,
                color: Colors.grey[800],
                fontWeight: FontWeight.w600,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _CircularProgressPainter extends CustomPainter {
  final double progress;
  final Color backgroundColor;
  final LinearGradient progressGradient;
  final double strokeWidth;

  _CircularProgressPainter({
    required this.progress,
    required this.backgroundColor,
    required this.progressGradient,
    required this.strokeWidth,
  });

  @override
  void paint(Canvas canvas, Size size) {
    final center = Offset(size.width / 2, size.height / 2);
    final radius = (size.width - strokeWidth) / 2;

    final backgroundPaint = Paint()
      ..color = backgroundColor
      ..strokeWidth = strokeWidth
      ..style = PaintingStyle.stroke
      ..strokeCap = StrokeCap.round;

    canvas.drawCircle(center, radius, backgroundPaint);

    final rect = Rect.fromCircle(center: center, radius: radius);
    final gradientShader = progressGradient.createShader(rect);

    final progressPaint = Paint()
      ..shader = gradientShader
      ..strokeWidth = strokeWidth
      ..style = PaintingStyle.stroke
      ..strokeCap = StrokeCap.round;

    final sweepAngle = 2 * 3.14159 * progress;
    canvas.drawArc(
      rect,
      -3.14159 / 2,
      sweepAngle,
      false,
      progressPaint,
    );
  }

  @override
  bool shouldRepaint(covariant _CircularProgressPainter oldDelegate) {
    return oldDelegate.progress != progress;
  }
}
