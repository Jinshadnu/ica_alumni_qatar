import 'dart:io';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:provider/provider.dart';

import '../../providers/auth_provider.dart';

class EditProfilePage extends StatefulWidget {
  const EditProfilePage({super.key});

  @override
  State<EditProfilePage> createState() => _EditProfilePageState();
}

class _EditProfilePageState extends State<EditProfilePage> {
  final _formKey = GlobalKey<FormState>();
  bool _initialized = false;

  final TextEditingController _nameController = TextEditingController();
  final TextEditingController _emailController = TextEditingController();
  final TextEditingController _mobileController = TextEditingController();
  final TextEditingController _usernameController = TextEditingController();
  final TextEditingController _qidController = TextEditingController();
  final TextEditingController _bloodGroupController = TextEditingController();
  final TextEditingController _whatsappController = TextEditingController();

  final TextEditingController _keralaHomeController = TextEditingController();
  final TextEditingController _keralaPlaceController = TextEditingController();
  final TextEditingController _keralaDistrictController =
      TextEditingController();

  final TextEditingController _qatarLocationController =
      TextEditingController();
  final TextEditingController _companyController = TextEditingController();
  final TextEditingController _designationController = TextEditingController();

  final ImagePicker _picker = ImagePicker();
  String? _profileImagePath;

  @override
  void dispose() {
    _nameController.dispose();
    _emailController.dispose();
    _mobileController.dispose();
    _usernameController.dispose();
    _qidController.dispose();
    _bloodGroupController.dispose();
    _whatsappController.dispose();
    _keralaHomeController.dispose();
    _keralaPlaceController.dispose();
    _keralaDistrictController.dispose();
    _qatarLocationController.dispose();
    _companyController.dispose();
    _designationController.dispose();
    super.dispose();
  }

  Future<void> _pickProfileImage() async {
    final picked = await _picker.pickImage(
      source: ImageSource.gallery,
      imageQuality: 85,
      maxWidth: 1600,
    );
    if (picked == null) return;
    setState(() => _profileImagePath = picked.path);
  }

  @override
  Widget build(BuildContext context) {
    const darkGreen = Color(0xFF0D3B36);
    final auth = context.watch<AuthProvider>();
    final uid = auth.currentUser?.uid;
    final isLoading = auth.isLoading;

    if (uid == null) {
      return const Scaffold(
        body: Center(child: Text('Please login again.')),
      );
    }

    return Scaffold(
      backgroundColor: darkGreen,
      appBar: AppBar(
        backgroundColor: darkGreen,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: Colors.white),
          onPressed: () => Navigator.of(context).pop(),
        ),
        title: Row(
          mainAxisSize: MainAxisSize.min,
          children: const [
            Text(
              'Profile',
              style: TextStyle(
                color: Colors.white,
                fontWeight: FontWeight.bold,
                fontSize: 20,
              ),
            ),
            SizedBox(width: 8),
            Icon(Icons.edit, color: Colors.white, size: 18),
          ],
        ),
        centerTitle: true,
        actions: [
          IconButton(
            icon: const Icon(Icons.notifications_none, color: Colors.white),
            onPressed: () {},
          ),
        ],
      ),
      body: Stack(
        children: [
          // White Container
          Container(
            margin: const EdgeInsets.only(top: 80),
            padding: const EdgeInsets.fromLTRB(
                24, 60, 24, 24), // Top padding for image overlap
            decoration: const BoxDecoration(
              color: Color(0xFFF9F9F9),
              borderRadius: BorderRadius.only(
                topLeft: Radius.circular(30),
                topRight: Radius.circular(30),
              ),
            ),
            child: StreamBuilder<DocumentSnapshot<Map<String, dynamic>>>(
              stream: FirebaseFirestore.instance
                  .collection('users')
                  .doc(uid)
                  .snapshots(),
              builder: (context, snapshot) {
                if (snapshot.hasError) {
                  return const Center(child: Text('Failed to load profile.'));
                }
                if (snapshot.connectionState == ConnectionState.waiting) {
                  return const Center(child: CircularProgressIndicator());
                }

                final data = snapshot.data?.data() ?? <String, dynamic>{};
                final photoUrl = (data['photoUrl'] as String?) ?? '';

                if (!_initialized) {
                  _nameController.text = (data['name'] as String?) ?? '';
                  _emailController.text = (data['email'] as String?) ?? '';
                  _mobileController.text = (data['mobile'] as String?) ?? '';
                  _usernameController.text =
                      (data['username'] as String?) ?? '';
                  _qidController.text = (data['qid'] as String?) ?? '';
                  _bloodGroupController.text =
                      (data['bloodGroup'] as String?) ?? '';
                  _whatsappController.text =
                      (data['whatsapp'] as String?) ?? '';
                  _keralaHomeController.text =
                      (data['keralaHome'] as String?) ?? '';
                  _keralaPlaceController.text =
                      (data['keralaPlace'] as String?) ?? '';
                  _keralaDistrictController.text =
                      (data['keralaDistrict'] as String?) ?? '';
                  _qatarLocationController.text =
                      (data['qatarLocation'] as String?) ?? '';
                  _companyController.text = (data['company'] as String?) ?? '';
                  _designationController.text =
                      (data['designation'] as String?) ?? '';
                  _initialized = true;
                }

                return Column(
                  children: [
                    Expanded(
                      child: SingleChildScrollView(
                        physics: const BouncingScrollPhysics(),
                        child: Form(
                          key: _formKey,
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              _buildReadOnlyField('Reg No: ICAAQ/0001'),
                              const SizedBox(height: 16),
                              _buildTextField('Name',
                                  controller: _nameController, validator: (v) {
                                if (v == null || v.trim().isEmpty) {
                                  return 'Name is required.';
                                }
                                return null;
                              }),
                              _buildTextField(
                                'Email',
                                controller: _emailController,
                                enabled: false,
                              ),
                              _buildTextField(
                                'Mobile',
                                controller: _mobileController,
                              ),
                              _buildTextField(
                                'User Name',
                                controller: _usernameController,
                              ),
                              _buildTextField(
                                'QID',
                                controller: _qidController,
                              ),
                              _buildTextField(
                                'Blood Group',
                                controller: _bloodGroupController,
                              ),
                              _buildTextField(
                                'Whatsapp',
                                controller: _whatsappController,
                              ),
                              const SizedBox(height: 24),
                              _buildSectionHeader('Address In Kerala'),
                              _buildTextField(
                                'Home',
                                controller: _keralaHomeController,
                              ),
                              _buildTextField(
                                'Place',
                                controller: _keralaPlaceController,
                              ),
                              _buildTextField(
                                'District',
                                controller: _keralaDistrictController,
                              ),
                              const SizedBox(height: 24),
                              _buildTextField(
                                'Where Do live in Qatar',
                                controller: _qatarLocationController,
                              ),
                              const SizedBox(height: 24),
                              _buildSectionHeader('Job'),
                              _buildTextField(
                                'Company Name',
                                controller: _companyController,
                              ),
                              _buildTextField(
                                'Designation',
                                controller: _designationController,
                              ),
                              const SizedBox(height: 32),
                              Center(
                                child: ElevatedButton(
                                  onPressed: isLoading
                                      ? null
                                      : () async {
                                          FocusScope.of(context).unfocus();
                                          if (!_formKey.currentState!
                                              .validate()) {
                                            return;
                                          }

                                          final updates = <String, dynamic>{
                                            'name': _nameController.text.trim(),
                                            'mobile':
                                                _mobileController.text.trim(),
                                            'username':
                                                _usernameController.text.trim(),
                                            'qid': _qidController.text.trim(),
                                            'bloodGroup': _bloodGroupController
                                                .text
                                                .trim(),
                                            'whatsapp':
                                                _whatsappController.text.trim(),
                                            'keralaHome': _keralaHomeController
                                                .text
                                                .trim(),
                                            'keralaPlace':
                                                _keralaPlaceController.text
                                                    .trim(),
                                            'keralaDistrict':
                                                _keralaDistrictController.text
                                                    .trim(),
                                            'qatarLocation':
                                                _qatarLocationController.text
                                                    .trim(),
                                            'company':
                                                _companyController.text.trim(),
                                            'designation':
                                                _designationController.text
                                                    .trim(),
                                          };

                                          try {
                                            await context
                                                .read<AuthProvider>()
                                                .updateProfile(
                                                  updates: updates,
                                                  profileImagePath:
                                                      _profileImagePath,
                                                );
                                            if (!mounted) return;
                                            ScaffoldMessenger.of(context)
                                                .showSnackBar(
                                              const SnackBar(
                                                  content: Text(
                                                      'Profile updated successfully.')),
                                            );
                                            setState(
                                                () => _profileImagePath = null);
                                          } catch (e) {
                                            if (!mounted) return;
                                            final msg = context
                                                    .read<AuthProvider>()
                                                    .errorMessage ??
                                                e.toString();
                                            ScaffoldMessenger.of(context)
                                                .showSnackBar(
                                              SnackBar(content: Text(msg)),
                                            );
                                          }
                                        },
                                  style: ElevatedButton.styleFrom(
                                    backgroundColor: darkGreen,
                                    padding: const EdgeInsets.symmetric(
                                        horizontal: 48, vertical: 12),
                                    shape: RoundedRectangleBorder(
                                      borderRadius: BorderRadius.circular(25),
                                    ),
                                  ),
                                  child: isLoading
                                      ? const SizedBox(
                                          width: 20,
                                          height: 20,
                                          child: CircularProgressIndicator(
                                            strokeWidth: 2,
                                            valueColor: AlwaysStoppedAnimation(
                                                Colors.white),
                                          ),
                                        )
                                      : const Text(
                                          'Update Profile',
                                          style: TextStyle(
                                            color: Colors.white,
                                            fontWeight: FontWeight.bold,
                                            fontSize: 16,
                                          ),
                                        ),
                                ),
                              ),
                              const SizedBox(height: 20),
                            ],
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(height: 0),
                  ],
                );
              },
            ),
          ),

          // Profile Image Overlay
          Positioned(
            top: 20,
            left: 0,
            right: 0,
            child: Center(
              child: Column(
                children: [
                  Stack(
                    alignment: Alignment.bottomLeft,
                    children: [
                      Container(
                        padding: const EdgeInsets.all(4),
                        decoration: const BoxDecoration(
                          color: Colors.white,
                          shape: BoxShape.circle,
                        ),
                        child: CircleAvatar(
                          radius: 50,
                          backgroundColor: darkGreen,
                          backgroundImage: _profileImagePath != null
                              ? FileImage(File(_profileImagePath!))
                              : null,
                          child: _profileImagePath == null
                              ? StreamBuilder<
                                  DocumentSnapshot<Map<String, dynamic>>>(
                                  stream: FirebaseFirestore.instance
                                      .collection('users')
                                      .doc(uid)
                                      .snapshots(),
                                  builder: (context, snapshot) {
                                    final data = snapshot.data?.data() ??
                                        <String, dynamic>{};
                                    final photoUrl =
                                        (data['photoUrl'] as String?) ?? '';
                                    if (photoUrl.trim().isEmpty) {
                                      return const Icon(Icons.person,
                                          size: 50, color: Colors.white);
                                    }
                                    return ClipOval(
                                      child: Image.network(
                                        photoUrl,
                                        width: 100,
                                        height: 100,
                                        fit: BoxFit.cover,
                                        errorBuilder:
                                            (context, error, stackTrace) {
                                          return const Icon(Icons.person,
                                              size: 50, color: Colors.white);
                                        },
                                      ),
                                    );
                                  },
                                )
                              : null,
                        ),
                      ),
                      Positioned(
                        bottom: 0,
                        left: 0,
                        child: Container(
                          padding: const EdgeInsets.all(4),
                          decoration: const BoxDecoration(
                            color: Colors.white,
                            shape: BoxShape.circle,
                          ),
                          child: InkWell(
                            onTap: isLoading ? null : _pickProfileImage,
                            child: const Icon(Icons.add_circle,
                                color: Colors.black87, size: 24),
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 8),
                  const Text(
                    'Profile Image',
                    style: TextStyle(
                      color: Colors
                          .black54, // The text is on top of the white container background visually?
                      // Wait, margin top 80. Image is top 20 + radius 50*2 + padding... = ~130 height total.
                      // Text is below image. So text is at ~150-160.
                      // Container starts at 80. So text is ON the white container.
                      // So black/grey text is correct.
                      fontSize: 12,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildTextField(
    String label, {
    required TextEditingController controller,
    bool enabled = true,
    String? Function(String?)? validator,
  }) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 16),
      child: TextFormField(
        controller: controller,
        enabled: enabled,
        validator: validator,
        style: const TextStyle(
          fontSize: 15,
          fontWeight: FontWeight.w500,
          color: Colors.black87,
        ),
        decoration: InputDecoration(
          labelText: label,
          labelStyle: TextStyle(
            color: Colors.grey.shade600,
            fontSize: 14,
          ),
          filled: true,
          fillColor: Colors.grey.shade50,
          contentPadding:
              const EdgeInsets.symmetric(vertical: 16, horizontal: 20),
          border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(12),
            borderSide: BorderSide(color: Colors.grey.shade200),
          ),
          enabledBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(12),
            borderSide: BorderSide(color: Colors.grey.shade200),
          ),
          focusedBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(12),
            borderSide: const BorderSide(color: Color(0xFF0D3B36), width: 1.5),
          ),
        ),
      ),
    );
  }

  Widget _buildReadOnlyField(String text) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(vertical: 16, horizontal: 20),
      decoration: BoxDecoration(
        color: Colors.grey.shade100,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: Colors.grey.shade200),
      ),
      child: Text(
        text,
        style: TextStyle(
          fontSize: 15,
          color: Colors.grey.shade700,
          fontWeight: FontWeight.w500,
        ),
      ),
    );
  }

  Widget _buildSectionHeader(String title) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            title,
            style: const TextStyle(
              fontSize: 14,
              fontWeight: FontWeight.w600,
              color: Colors.black45, // Slightly muted header
              decoration: TextDecoration.underline,
            ),
          ),
        ],
      ),
    );
  }
}
