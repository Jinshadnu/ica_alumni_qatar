import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:provider/provider.dart';
import 'dart:io';

import '../../providers/career_provider.dart';

class AddJobVacancyPage extends StatefulWidget {
  const AddJobVacancyPage({super.key});

  @override
  State<AddJobVacancyPage> createState() => _AddJobVacancyPageState();
}

class _AddJobVacancyPageState extends State<AddJobVacancyPage> {
  final _formKey = GlobalKey<FormState>();

  final TextEditingController _jobTitleController = TextEditingController();
  final TextEditingController _jobSummaryController = TextEditingController();
  final TextEditingController _emailController = TextEditingController();
  final TextEditingController _contactController = TextEditingController();
  final TextEditingController _batchController = TextEditingController();
  final TextEditingController _totalExperienceController =
      TextEditingController();

  final ImagePicker _imagePicker = ImagePicker();
  String? _posterImagePath;

  String _postType = 'vacant';

  @override
  void dispose() {
    _jobTitleController.dispose();
    _jobSummaryController.dispose();
    _emailController.dispose();
    _contactController.dispose();
    _batchController.dispose();
    _totalExperienceController.dispose();
    super.dispose();
  }

  Future<void> _pickPoster() async {
    final picked = await _imagePicker.pickImage(
      source: ImageSource.gallery,
      imageQuality: 85,
      maxWidth: 1600,
    );
    if (picked == null) return;
    setState(() => _posterImagePath = picked.path);
  }

  Future<void> _onSubmit() async {
    if (!_formKey.currentState!.validate()) return;

    try {
      final provider = context.read<CareerProvider>();
      if (_postType == 'wanted') {
        await provider.createWanted(
          jobTitle: _jobTitleController.text.trim(),
          jobSummary: _jobSummaryController.text.trim(),
          email: _emailController.text.trim(),
          contact: _contactController.text.trim(),
          batch: _batchController.text.trim().isEmpty
              ? null
              : _batchController.text.trim(),
          totalExperience: _totalExperienceController.text.trim().isEmpty
              ? null
              : _totalExperienceController.text.trim(),
          posterImagePath: _posterImagePath,
        );
      } else {
        await provider.createVacancy(
          jobTitle: _jobTitleController.text.trim(),
          jobSummary: _jobSummaryController.text.trim(),
          email: _emailController.text.trim(),
          contact: _contactController.text.trim(),
          posterImagePath: _posterImagePath,
        );
      }

      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Job vacancy saved successfully.')),
      );
      Navigator.of(context).maybePop();
    } catch (e) {
      if (!mounted) return;
      final message =
          context.read<CareerProvider>().errorMessage ?? e.toString();
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(message)),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    const darkGreen = Color(0xFF0D3B36);
    final isLoading = context.watch<CareerProvider>().isLoading;

    return Scaffold(
      backgroundColor: darkGreen,
      appBar: AppBar(
        backgroundColor: darkGreen,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: Colors.white),
          onPressed: () => Navigator.of(context).pop(),
        ),
        title: const Text(
          'Post a Job',
          style: TextStyle(
            color: Colors.white,
            fontWeight: FontWeight.bold,
            fontSize: 20,
          ),
        ),
        centerTitle: true,
        actions: [
          IconButton(
            icon: const Icon(Icons.notifications_none, color: Colors.white),
            onPressed: () {},
          ),
        ],
      ),
      body: Container(
        width: double.infinity,
        margin: const EdgeInsets.only(top: 20),
        padding: const EdgeInsets.fromLTRB(24, 24, 24, 0),
        decoration: const BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.only(
            topLeft: Radius.circular(30),
            topRight: Radius.circular(30),
          ),
        ),
        child: Column(
          children: [
            Expanded(
              child: SingleChildScrollView(
                physics: const BouncingScrollPhysics(),
                child: Form(
                  key: _formKey,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      // Post Type Toggle
                      Container(
                        padding: const EdgeInsets.all(4),
                        decoration: BoxDecoration(
                          color: Colors.grey.shade100,
                          borderRadius: BorderRadius.circular(16),
                          border: Border.all(color: Colors.grey.shade200),
                        ),
                        child: Row(
                          children: [
                            Expanded(
                              child: _TypeButton(
                                title: 'Vacant',
                                isSelected: _postType == 'vacant',
                                onTap: () => setState(() => _postType = 'vacant'),
                              ),
                            ),
                            Expanded(
                              child: _TypeButton(
                                title: 'Wanted',
                                isSelected: _postType == 'wanted',
                                onTap: () => setState(() => _postType = 'wanted'),
                              ),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(height: 24),

                      // Poster Upload
                      Center(
                        child: GestureDetector(
                          onTap: isLoading ? null : _pickPoster,
                          child: Container(
                            width: double.infinity,
                            height: 200,
                            decoration: BoxDecoration(
                              color: Colors.grey.shade50,
                              borderRadius: BorderRadius.circular(16),
                              border: Border.all(
                                color: Colors.grey.shade300,
                                style: BorderStyle.none,
                              ), // We'll use a custom painter for dashed border if needed,
                              // but standard border is cleaner for now or DottedBorder package if available.
                              // Let's stick to a clean solid border with dashed effect simulation not available without package.
                              // Using a subtle border.
                            ),
                            child: _posterImagePath != null
                                ? ClipRRect(
                                    borderRadius: BorderRadius.circular(16),
                                    child: Image.file(
                                      File(_posterImagePath!),
                                      fit: BoxFit.cover,
                                    ),
                                  )
                                : Column(
                                    mainAxisAlignment: MainAxisAlignment.center,
                                    children: [
                                      Icon(Icons.add_photo_alternate_outlined,
                                          size: 48,
                                          color: darkGreen.withOpacity(0.5)),
                                      const SizedBox(height: 8),
                                      Text(
                                        'Upload Position Poster',
                                        style: TextStyle(
                                          color: darkGreen.withOpacity(0.7),
                                          fontWeight: FontWeight.w600,
                                        ),
                                      ),
                                      const SizedBox(height: 4),
                                      Text(
                                        'PNG, JPG up to 5MB',
                                        style: TextStyle(
                                          color: Colors.grey.shade500,
                                          fontSize: 12,
                                        ),
                                      ),
                                    ],
                                  ),
                          ),
                        ),
                      ),
                      const SizedBox(height: 24),

                      const Text(
                        'Job Details',
                        style: TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.bold,
                          color: Colors.black87,
                        ),
                      ),
                      const SizedBox(height: 16),

                      _buildTextField(
                        label: 'Job Title',
                        controller: _jobTitleController,
                        hint: 'e.g. Senior Flutter Developer',
                        validator: (v) => v?.trim().isEmpty == true
                            ? 'Job title is required'
                            : null,
                      ),
                      const SizedBox(height: 16),
                      if (_postType == 'wanted') ...[
                        Row(
                          children: [
                            Expanded(
                              child: _buildTextField(
                                label: 'Batch',
                                controller: _batchController,
                                hint: 'e.g. 2018',
                              ),
                            ),
                            const SizedBox(width: 16),
                            Expanded(
                              child: _buildTextField(
                                label: 'Experience',
                                controller: _totalExperienceController,
                                hint: 'e.g. 4 Years',
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 16),
                      ],

                      _buildTextField(
                        label: 'Job Summary',
                        controller: _jobSummaryController,
                        maxLines: 4,
                        hint:
                            'Describe the role, responsibilities, and requirements...',
                        validator: (v) => v?.trim().isEmpty == true
                            ? 'Job summary is required'
                            : null,
                      ),
                      const SizedBox(height: 24),

                      const Text(
                        'Contact Information',
                        style: TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.bold,
                          color: Colors.black87,
                        ),
                      ),
                      const SizedBox(height: 16),

                      _buildTextField(
                        label: 'Email Address',
                        controller: _emailController,
                        hint: 'contact@company.com',
                        keyboardType: TextInputType.emailAddress,
                        validator: (v) => v?.trim().isEmpty == true
                            ? 'Email is required'
                            : null,
                      ),
                      const SizedBox(height: 16),
                      _buildTextField(
                        label: 'Phone Number',
                        controller: _contactController,
                        hint: '+974 1234 5678',
                        keyboardType: TextInputType.phone,
                        validator: (v) => v?.trim().isEmpty == true
                            ? 'Contact number is required'
                            : null,
                      ),

                      const SizedBox(height: 32),
                    ],
                  ),
                ),
              ),
            ),
            Container(
              padding: const EdgeInsets.symmetric(vertical: 24),
              decoration: BoxDecoration(
                color: Colors.white,
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withOpacity(0.05),
                    blurRadius: 10,
                    offset: const Offset(0, -5),
                  ),
                ],
              ),
              child: SizedBox(
                width: double.infinity,
                height: 54,
                child: ElevatedButton(
                  onPressed: isLoading ? null : _onSubmit,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: darkGreen,
                    elevation: 0,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(16),
                    ),
                  ),
                  child: isLoading
                      ? const SizedBox(
                          width: 24,
                          height: 24,
                          child: CircularProgressIndicator(
                            strokeWidth: 2.5,
                            valueColor: AlwaysStoppedAnimation(Colors.white),
                          ),
                        )
                      : Text(
                          _postType == 'vacant'
                              ? 'Post Vacancy'
                              : 'Post Job Request',
                          style: const TextStyle(
                            color: Colors.white,
                            fontWeight: FontWeight.bold,
                            fontSize: 16,
                            letterSpacing: 0.5,
                          ),
                        ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildTextField({
    required String label,
    required TextEditingController controller,
    int maxLines = 1,
    String? hint,
    String? Function(String?)? validator,
    TextInputType? keyboardType,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: TextStyle(
            fontSize: 14,
            fontWeight: FontWeight.w600,
            color: Colors.grey.shade700,
          ),
        ),
        const SizedBox(height: 8),
        TextFormField(
          controller: controller,
          maxLines: maxLines,
          validator: validator,
          keyboardType: keyboardType,
          style: const TextStyle(
            fontSize: 15,
            fontWeight: FontWeight.w500,
            color: Colors.black87,
          ),
          decoration: InputDecoration(
            hintText: hint,
            hintStyle: TextStyle(
              color: Colors.grey.shade400,
              fontSize: 14,
              fontWeight: FontWeight.w400,
            ),
            filled: true,
            fillColor: Colors.grey.shade50,
            contentPadding:
                const EdgeInsets.symmetric(vertical: 14, horizontal: 16),
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(12),
              borderSide: BorderSide(color: Colors.grey.shade300),
            ),
            enabledBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(12),
              borderSide: BorderSide(color: Colors.grey.shade300),
            ),
            focusedBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(12),
              borderSide:
                  const BorderSide(color: Color(0xFF0D3B36), width: 1.5),
            ),
            errorBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(12),
              borderSide: BorderSide(color: Colors.red.shade300),
            ),
          ),
        ),
      ],
    );
  }
}

class _TypeButton extends StatelessWidget {
  final String title;
  final bool isSelected;
  final VoidCallback onTap;

  const _TypeButton({
    required this.title,
    required this.isSelected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 12),
        decoration: BoxDecoration(
          color: isSelected ? Colors.white : Colors.transparent,
          borderRadius: BorderRadius.circular(12),
          boxShadow: isSelected
              ? [
                  BoxShadow(
                    color: Colors.black.withOpacity(0.08),
                    blurRadius: 4,
                    offset: const Offset(0, 2),
                  )
                ]
              : null,
        ),
        child: Text(
          title,
          textAlign: TextAlign.center,
          style: TextStyle(
            color: isSelected ? const Color(0xFF0D3B36) : Colors.grey.shade600,
            fontWeight: isSelected ? FontWeight.bold : FontWeight.w600,
            fontSize: 15,
          ),
        ),
      ),
    );
  }
}
