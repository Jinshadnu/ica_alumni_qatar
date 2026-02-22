import 'dart:io';

import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:provider/provider.dart';

import '../../providers/souq_provider.dart';

class AddSouqItemPage extends StatefulWidget {
  const AddSouqItemPage({super.key});

  @override
  State<AddSouqItemPage> createState() => _AddSouqItemPageState();
}

class _AddSouqItemPageState extends State<AddSouqItemPage> {
  // Identify the brand color
  static const Color _darkGreen = Color(0xFF0D3B36);

  String selectedItemType = 'Furniture';
  String selectedStatus = 'Sold';

  final _formKey = GlobalKey<FormState>();
  final TextEditingController _souqNameController = TextEditingController();
  final TextEditingController _detailsController = TextEditingController();
  final TextEditingController _contactController = TextEditingController();

  final ImagePicker _imagePicker = ImagePicker();
  String? _imagePath; // Main Picture
  String? _logoPath; // Logo
  final List<String> _posterImagePaths = []; // Max 3

  @override
  void dispose() {
    _souqNameController.dispose();
    _detailsController.dispose();
    _contactController.dispose();
    super.dispose();
  }

  // --- Pickers ---

  Future<void> _pickImage() async {
    final picked = await _imagePicker.pickImage(
      source: ImageSource.gallery,
      imageQuality: 85,
      maxWidth: 1600,
    );
    if (picked == null) return;
    setState(() => _imagePath = picked.path);
  }

  Future<void> _pickLogo() async {
    final picked = await _imagePicker.pickImage(
      source: ImageSource.gallery,
      imageQuality: 85,
      maxWidth: 800,
    );
    if (picked == null) return;
    setState(() => _logoPath = picked.path);
  }

  Future<void> _pickPosters() async {
    // If we already have 3, don't allow more
    if (_posterImagePaths.length >= 3) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Maximum 3 posters allowed.')),
      );
      return;
    }

    final pickedList = await _imagePicker.pickMultiImage(
      imageQuality: 85,
      maxWidth: 1600,
    );
    
    if (pickedList.isEmpty) return;

    final remainingSlots = 3 - _posterImagePaths.length;
    final toAdd = pickedList.take(remainingSlots).map((e) => e.path).toList();

    setState(() {
      _posterImagePaths.addAll(toAdd);
    });
  }

  void _removePosterAt(int index) {
    setState(() {
      _posterImagePaths.removeAt(index);
    });
  }

  void _removeMainImage() {
    setState(() {
      _imagePath = null;
    });
  }

  void _removeLogo() {
    setState(() {
      _logoPath = null;
    });
  }

  // --- Submit ---

  Future<void> _onSubmit() async {
    if (!_formKey.currentState!.validate()) return;

    // Optional: Hide keyboard
    FocusScope.of(context).unfocus();

    try {
      await context.read<SouqProvider>().createSouqItem(
            souqName: _souqNameController.text.trim(),
            itemType: selectedItemType,
            details: _detailsController.text.trim(),
            status: selectedStatus,
            contactDetails: _contactController.text.trim(),
            logoPath: _logoPath,
            posterImagePaths: _posterImagePaths,
            imagePath: _imagePath,
          );

      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Souq item saved successfully.')),
      );
      Navigator.of(context).maybePop();
    } catch (e) {
      if (!mounted) return;
      final message = context.read<SouqProvider>().errorMessage ?? e.toString();
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Error: $message')),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final isLoading = context.watch<SouqProvider>().isLoading;

    return Scaffold(
      backgroundColor: _darkGreen,
      appBar: AppBar(
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios_new, size: 20),
          onPressed: () => Navigator.of(context).pop(),
        ),
        backgroundColor: _darkGreen,
        elevation: 0,
        centerTitle: true,
        title: const Text(
          'Add Souq Item',
          style: TextStyle(
            color: Colors.white,
            fontWeight: FontWeight.bold,
            fontSize: 18,
          ),
        ),
        foregroundColor: Colors.white,
      ),
      body: Column(
        children: [
          const SizedBox(height: 10),
          Expanded(
            child: Container(
              width: double.infinity,
              decoration: const BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.only(
                  topLeft: Radius.circular(30),
                  topRight: Radius.circular(30),
                ),
              ),
              child: ClipRRect(
                borderRadius: const BorderRadius.only(
                  topLeft: Radius.circular(30),
                  topRight: Radius.circular(30),
                ),
                child: SingleChildScrollView(
                  padding: const EdgeInsets.all(24),
                  physics: const BouncingScrollPhysics(),
                  child: Form(
                    key: _formKey,
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        _buildSectionHeader('Basic Info'),
                        const SizedBox(height: 16),
                        _buildTextField(
                          controller: _souqNameController,
                          label: 'Souq Name',
                          hint: 'Enter the name of the item',
                          icon: Icons.shopping_bag_outlined,
                          validator: (v) => v == null || v.trim().isEmpty
                              ? 'Required'
                              : null,
                        ),
                        const SizedBox(height: 16),
                        Row(
                          children: [
                            Expanded(
                              child: _buildDropdown(
                                label: 'Type',
                                value: selectedItemType,
                                items: ['Furniture', 'Electronics', 'Vehicles', 'Others'],
                                onChanged: (val) {
                                  if (val != null) setState(() => selectedItemType = val);
                                },
                              ),
                            ),
                            const SizedBox(width: 16),
                            Expanded(
                              child: _buildDropdown(
                                label: 'Status',
                                value: selectedStatus,
                                items: ['Sold', 'Available', 'Reserved'],
                                onChanged: (val) {
                                  if (val != null) setState(() => selectedStatus = val);
                                },
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 16),
                        _buildTextField(
                          controller: _contactController,
                          label: 'Contact Details',
                          hint: 'Phone number or email',
                          icon: Icons.contact_phone_outlined,
                           validator: (v) => v == null || v.trim().isEmpty
                              ? 'Required'
                              : null,
                        ),
                        const SizedBox(height: 16),
                        _buildTextField(
                          controller: _detailsController,
                          label: 'Description',
                          hint: 'Provide more details about the item...',
                          icon: Icons.description_outlined,
                          maxLines: 3,
                           validator: (v) => v == null || v.trim().isEmpty
                              ? 'Required'
                              : null,
                        ),

                        const SizedBox(height: 32),
                        _buildSectionHeader('Images'),
                        const SizedBox(height: 16),
                        
                        // Main Image & Logo Row
                        Row(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            // Main Image Picker
                            // Expanded(
                            //   flex: 3,
                            //   child: Column(
                            //     crossAxisAlignment: CrossAxisAlignment.start,
                            //     children: [
                            //       _buildLabel('Main Picture'),
                            //       const SizedBox(height: 8),
                            //       _buildImagePickerBox(
                            //         imagePath: _imagePath,
                            //         onTap: _pickImage,
                            //         onRemove: _removeMainImage,
                            //         height: 140,
                            //         icon: Icons.add_a_photo_outlined,
                            //         label: 'Upload Image',
                            //       ),
                            //     ],
                            //   ),
                            // ),
                            const SizedBox(width: 16),
                            // Logo Picker
                            Expanded(
                              flex: 2,
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.center,
                                children: [
                                  _buildLabel('Logo (Optional)'),
                                  const SizedBox(height: 8),
                                  _buildImagePickerBox(
                                    imagePath: _logoPath,
                                    onTap: _pickLogo,
                                    onRemove: _removeLogo,
                                    height: 140, // Match height
                                    icon: Icons.storefront_outlined,
                                    label: 'Logo',
                                    isCircle: true,
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ),

                        const SizedBox(height: 24),
                        
                        // Posters
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            _buildLabel('Posters (Max 3)'),
                            if (_posterImagePaths.length < 3)
                              TextButton.icon(
                                onPressed: _pickPosters,
                                icon: const Icon(Icons.add_photo_alternate_rounded, size: 18),
                                label: const Text('Add Poster'),
                                style: TextButton.styleFrom(
                                  foregroundColor: _darkGreen,
                                  textStyle: const TextStyle(fontWeight: FontWeight.w600),
                                ),
                              ),
                          ],
                        ),
                        const SizedBox(height: 8),
                        if (_posterImagePaths.isEmpty)
                          Container(
                            height: 80,
                            decoration: BoxDecoration(
                              color: Colors.grey.shade50,
                              borderRadius: BorderRadius.circular(12),
                              border: Border.all(color: Colors.grey.shade300, style: BorderStyle.none),
                            ),
                             child: Center(
                               child: Text(
                                 'No posters selected', 
                                 style: TextStyle(color: Colors.grey.shade400, fontSize: 13),
                               ),
                             ),
                          )
                        else
                          SizedBox(
                            height: 100,
                            child: ListView.separated(
                              scrollDirection: Axis.horizontal,
                              itemCount: _posterImagePaths.length,
                              separatorBuilder: (_, __) => const SizedBox(width: 12),
                              itemBuilder: (context, index) {
                                return Stack(
                                  children: [
                                    Container(
                                      width: 100,
                                      height: 100,
                                      decoration: BoxDecoration(
                                        borderRadius: BorderRadius.circular(8),
                                        border: Border.all(color: Colors.grey.shade300),
                                        image: DecorationImage(
                                          image: FileImage(File(_posterImagePaths[index])),
                                          fit: BoxFit.cover,
                                        ),
                                      ),
                                    ),
                                    Positioned(
                                      top: 4,
                                      right: 4,
                                      child: GestureDetector(
                                        onTap: () => _removePosterAt(index),
                                        child: Container(
                                          padding: const EdgeInsets.all(4),
                                          decoration: const BoxDecoration(
                                            color: Colors.black54,
                                            shape: BoxShape.circle,
                                          ),
                                          child: const Icon(Icons.close, color: Colors.white, size: 14),
                                        ),
                                      ),
                                    ),
                                  ],
                                );
                              },
                            ),
                          ),

                        const SizedBox(height: 48),
                        
                        // Submit Button
                        SizedBox(
                          height: 54,
                          child: ElevatedButton(
                            onPressed: isLoading ? null : _onSubmit,
                            style: ElevatedButton.styleFrom(
                              backgroundColor: _darkGreen,
                              foregroundColor: Colors.white,
                              elevation: 2,
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(12),
                              ),
                            ),
                            child: isLoading
                                ? const SizedBox(
                                    height: 24,
                                    width: 24,
                                    child: CircularProgressIndicator(
                                      strokeWidth: 2.5,
                                      valueColor: AlwaysStoppedAnimation(Colors.white),
                                    ),
                                  )
                                : const Text(
                                    'Submit Item',
                                    style: TextStyle(
                                      fontSize: 16,
                                      fontWeight: FontWeight.bold,
                                      letterSpacing: 0.5,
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
            ),
          ),
        ],
      ),
    );
  }

  // --- Helper Widgets ---

  Widget _buildSectionHeader(String title) {
    return Row(
      children: [
        Container(
          width: 4,
          height: 18,
          decoration: BoxDecoration(
            color: _darkGreen,
            borderRadius: BorderRadius.circular(2),
          ),
        ),
        const SizedBox(width: 8),
        Text(
          title,
          style: const TextStyle(
            fontSize: 18,
            fontWeight: FontWeight.bold,
            color: Colors.black87,
          ),
        ),
      ],
    );
  }

  Widget _buildLabel(String label) {
    return Text(
      label,
      style: const TextStyle(
        fontSize: 14,
        fontWeight: FontWeight.w600,
        color: Colors.black87,
      ),
    );
  }

  Widget _buildTextField({
    required TextEditingController controller,
    required String label,
    required String hint,
    required IconData icon,
    int maxLines = 1,
    String? Function(String?)? validator,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _buildLabel(label),
        const SizedBox(height: 8),
        TextFormField(
          controller: controller,
          maxLines: maxLines,
          validator: validator,
          decoration: InputDecoration(
            hintText: hint,
            hintStyle: TextStyle(color: Colors.grey.shade400, fontSize: 14),
            prefixIcon: Icon(icon, color: Colors.grey.shade600, size: 22),
            filled: true,
            fillColor: Colors.grey.shade50,
            contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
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
              borderSide: const BorderSide(color: _darkGreen, width: 1.5),
            ),
            errorBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(12),
              borderSide: BorderSide(color: Colors.red.shade400),
            ),
          ),
          style: const TextStyle(fontSize: 15),
        ),
      ],
    );
  }

  Widget _buildDropdown({
    required String label,
    required String value,
    required List<String> items,
    required Function(String?) onChanged,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _buildLabel(label),
        const SizedBox(height: 8),
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 12),
          decoration: BoxDecoration(
            color: Colors.grey.shade50,
            borderRadius: BorderRadius.circular(12),
            border: Border.all(color: Colors.grey.shade300),
          ),
          child: DropdownButtonHideUnderline(
            child: DropdownButton<String>(
              value: value,
              isExpanded: true,
              icon: const Icon(Icons.keyboard_arrow_down, color: Colors.grey),
              borderRadius: BorderRadius.circular(12),
              items: items.map((item) {
                return DropdownMenuItem(
                  value: item,
                  child: Text(
                    item,
                    style: const TextStyle(fontSize: 15, color: Colors.black87),
                  ),
                );
              }).toList(),
              onChanged: onChanged,
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildImagePickerBox({
    required String? imagePath,
    required VoidCallback onTap,
    required VoidCallback onRemove,
    required double height,
    required IconData icon,
    required String label,
    bool isCircle = false,
  }) {
    final hasImage = imagePath != null;

    return GestureDetector(
      onTap: onTap,
      child: Stack(
        clipBehavior: Clip.none,
        children: [
          Container(
            height: height,
            width: isCircle ? height : double.infinity,
            decoration: BoxDecoration(
              color: Colors.grey.shade50,
              shape: isCircle ? BoxShape.circle : BoxShape.rectangle,
              borderRadius: isCircle ? null : BorderRadius.circular(14),
              border: hasImage
                  ? Border.all(color: Colors.grey.shade300)
                  : Border.all(
                      color: Colors.grey.shade400,
                      width: 1.5,
                      style: BorderStyle.solid, // Could use dashed via a package, but solid gray is clean too.
                    ),
              image: hasImage
                  ? DecorationImage(
                      image: FileImage(File(imagePath)),
                      fit: BoxFit.cover,
                    )
                  : null,
            ),
            child: hasImage
                ? null
                : Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Icon(icon, color: Colors.grey.shade500, size: 30),
                      const SizedBox(height: 8),
                      Text(
                        label,
                        textAlign: TextAlign.center,
                        style: TextStyle(
                          color: Colors.grey.shade600,
                          fontSize: 12,
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                    ],
                  ),
          ),
          if (hasImage)
            Positioned(
              top: isCircle ? 0 : -8,
              right: isCircle ? 0 : -8,
              child: GestureDetector(
                onTap: onRemove,
                child: Container(
                  padding: const EdgeInsets.all(6),
                  decoration: const BoxDecoration(
                    color: Colors.redAccent,
                    shape: BoxShape.circle,
                    boxShadow: [
                      BoxShadow(
                        color: Colors.black26,
                        blurRadius: 4,
                        offset: Offset(0, 2),
                      )
                    ],
                  ),
                  child: const Icon(Icons.delete_outline, color: Colors.white, size: 16),
                ),
              ),
            ),
        ],
      ),
    );
  }
}
