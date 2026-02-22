import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:image_picker/image_picker.dart';
import 'dart:io';

import '../../routes/app_routes.dart'; // Ensure this import exists or use Navigator.pop
import '../../providers/auth_provider.dart';

class CreateAccountPage extends StatefulWidget {
  const CreateAccountPage({super.key});

  @override
  State<CreateAccountPage> createState() => _CreateAccountPageState();
}

class _CreateAccountPageState extends State<CreateAccountPage> {
  final _formKey = GlobalKey<FormState>();
  final TextEditingController _nameController = TextEditingController();
  final TextEditingController _emailController = TextEditingController();
  final TextEditingController _mobileController = TextEditingController();
  final TextEditingController _usernameController = TextEditingController();
  final TextEditingController _qidController = TextEditingController();
  final TextEditingController _passwordController = TextEditingController();
  final TextEditingController _confirmController = TextEditingController();

  final ImagePicker _imagePicker = ImagePicker();
  String? _profileImagePath;

  bool _obscurePassword = true;
  bool _obscureConfirm = true;
  bool _termsAccepted = false;

  Future<void> _onSignUp() async {
    if (!_formKey.currentState!.validate()) return;

    if (_passwordController.text.trim() != _confirmController.text.trim()) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Passwords do not match.')),
      );
      return;
    }

    if (!_termsAccepted) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Please accept the terms & conditions.')),
      );
      return;
    }

    try {
      final educationLevels = _selectedEducationLevels;
      final mainBatchType = _mainBatchType;
      final mainBatchYear = _mainBatchYear;

      final lastClassAttended = _lastClassAttended;
      final leavingYear =
          (lastClassAttended == 'Others') ? _othersYear?.toString() : null;

      final derivedBatchName = (lastClassAttended == 'Others')
          ? (_batchNameFromMainBatch(_othersYear) ?? '')
          : (_batchNameFromMainBatch(mainBatchYear) ?? '');

      await context.read<AuthProvider>().createAccount(
            name: _nameController.text.trim(),
            email: _emailController.text.trim(),
            mobile: _mobileController.text.trim(),
            username: _usernameController.text.trim(),
            qid: _qidController.text.trim(),
            password: _passwordController.text,
            educationLevel: educationLevels.isEmpty
                ? ''
                : educationLevels.map((e) => e).join(', '),
            lastClassAttended: lastClassAttended,
            leavingYear: leavingYear,
            batchName: derivedBatchName,
            profileImagePath: _profileImagePath,
            sslcYear: _sslcYear,
            plusTwoYear: _plusTwoYear,
            collegeYear: _collegeYear,
            mainBatchType: mainBatchType,
            mainBatchYear: mainBatchYear,
          );

      if (!mounted) return;
      Navigator.of(context)
          .pushNamedAndRemoveUntil(AppRoutes.dashboard, (route) => false);
    } catch (e) {
      if (!mounted) return;
      final message = context.read<AuthProvider>().errorMessage ?? e.toString();
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(message)),
      );
    }
  }

  // Dropdown values
  int? _sslcYear;
  int? _plusTwoYear;
  int? _collegeYear;
  String? _lastClassAttended;
  int? _othersYear;
  String? _mainBatchType;
  int? _mainBatchYear;

  List<String> get _selectedEducationLevels {
    final levels = <String>[];
    if (_sslcYear != null) levels.add('SSLC');
    if (_plusTwoYear != null) levels.add('Plus Two');
    if (_collegeYear != null) levels.add('College');
    return levels;
  }

  void _recalculateMainBatch() {
    String? nextType;
    int? nextYear;

    if (_sslcYear != null) {
      nextType = 'SSLC';
      nextYear = _sslcYear;
    } else if (_plusTwoYear != null) {
      nextType = 'Plus Two';
      nextYear = _plusTwoYear;
    } else if (_collegeYear != null) {
      nextType = 'College';
      nextYear = _collegeYear;
    } else if (_lastClassAttended == 'Others' && _othersYear != null) {
      nextType = 'Others';
      nextYear = _othersYear;
    }

    _mainBatchType = nextType;
    _mainBatchYear = nextYear;
  }

  String? _batchNameFromMainBatch(int? year) {
    if (year == null) return null;
    const names = <int, String>{
      1986: '1986 Veterans',
      1987: '1987 Veterans',
      1988: '1988 Veterans',
      1989: '1989 Veterans',
      1990: '1990 Veterans',
      1991: '1991 Veterans',
      1992: '1992 Veterans',
      1993: '1993 Bellbottoms',
      1994: 'Batch 1994',
      1995: '1995 Biswingers',
      1996: 'Batch 1996',
      1997: 'Batch 1997',
      1998: '1998 Riders',
      1999: '1999 Panthers',
      2000: '2000 Batch Millennium',
      2001: '2001 Chiasma',
      2002: '2002 Boomerangs',
      2003: '2003 Dare devils',
      2004: '2004 Amity',
      2005: '2005 Stonkers',
      2006: '2006 Zealots',
      2007: '2007 Comradez',
      2008: '2008 Martyrz',
      2009: '2009 Nikamachi',
      2010: '2010 Bigz',
      2011: '2011 Borgadix',
      2012: '2012 Marmaduke',
      2013: '2013 Feodx',
      2014: '2014 Kemothi',
      2015: '2015 Dekentenz',
      2016: '2016 Bokarchiox',
      2017: '2017 Kibera Marzanioz',
      2018: '2018 Aramiyakx',
      2019: 'Batch 2019',
      2020: 'Batch 2020',
      2021: 'Batch 2021',
    };
    return names[year] ?? 'Batch $year';
  }

  Future<void> _pickProfileImage(ImageSource source) async {
    final picked = await _imagePicker.pickImage(
      source: source,
      imageQuality: 85,
      maxWidth: 1024,
    );

    if (picked == null) return;
    setState(() => _profileImagePath = picked.path);
  }

  void _showImageSourceSheet() {
    showModalBottomSheet(
      context: context,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(16)),
      ),
      builder: (context) {
        return SafeArea(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              ListTile(
                leading: const Icon(Icons.photo_camera),
                title: const Text('Take photo'),
                onTap: () async {
                  Navigator.of(context).pop();
                  await _pickProfileImage(ImageSource.camera);
                },
              ),
              ListTile(
                leading: const Icon(Icons.photo_library),
                title: const Text('Choose from gallery'),
                onTap: () async {
                  Navigator.of(context).pop();
                  await _pickProfileImage(ImageSource.gallery);
                },
              ),
              if (_profileImagePath != null)
                ListTile(
                  leading: const Icon(Icons.delete_outline),
                  title: const Text('Remove'),
                  onTap: () {
                    Navigator.of(context).pop();
                    setState(() => _profileImagePath = null);
                  },
                ),
            ],
          ),
        );
      },
    );
  }

  @override
  void dispose() {
    _nameController.dispose();
    _emailController.dispose();
    _mobileController.dispose();
    _usernameController.dispose();
    _qidController.dispose();
    _passwordController.dispose();
    _confirmController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    const darkGreen = Color(0xFF0D3B36);
    final isLoading = context.watch<AuthProvider>().isLoading;

    return Scaffold(
      backgroundColor: darkGreen,
      appBar: AppBar(
        backgroundColor: darkGreen,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: Colors.white),
          onPressed: () => Navigator.of(context).pop(),
        ),
        centerTitle: true,
        title: const Text(
          'Create Account',
          style: TextStyle(
            color: Colors.white,
            fontWeight: FontWeight.bold,
            fontSize: 20,
          ),
        ),
      ),
      body: Column(
        children: [
          const SizedBox(height: 20),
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
              child: SingleChildScrollView(
                padding:
                    const EdgeInsets.symmetric(horizontal: 24, vertical: 32),
                child: Form(
                  key: _formKey,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      // Profile Image
                      Center(
                        child: Column(
                          children: [
                            InkWell(
                              onTap: isLoading ? null : _showImageSourceSheet,
                              borderRadius: BorderRadius.circular(60),
                              child: Stack(
                                children: [
                                  Container(
                                    width: 100,
                                    height: 100,
                                    decoration: const BoxDecoration(
                                      color: darkGreen,
                                      shape: BoxShape.circle,
                                    ),
                                    child: ClipOval(
                                      child: _profileImagePath == null
                                          ? const Icon(
                                              Icons.person_outline,
                                              size: 50,
                                              color: Colors.white,
                                            )
                                          : Image.file(
                                              File(_profileImagePath!),
                                              fit: BoxFit.cover,
                                              width: 100,
                                              height: 100,
                                            ),
                                    ),
                                  ),
                                  Positioned(
                                    bottom: 0,
                                    left: 0,
                                    child: Container(
                                      padding: const EdgeInsets.all(4),
                                      decoration: BoxDecoration(
                                        color: Colors.white,
                                        shape: BoxShape.circle,
                                        border: Border.all(
                                            color: Colors.grey.shade300),
                                      ),
                                      child: const Icon(
                                        Icons.add,
                                        size: 16,
                                        color: Colors.black,
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                            ),
                            const SizedBox(height: 8),
                            const Text(
                              'Profile Image',
                              style:
                                  TextStyle(color: Colors.grey, fontSize: 12),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(height: 30),

                      // Basic Info Fields
                      _buildTextField(
                        controller: _nameController,
                        label: 'Name',
                        icon: Icons.person_outline,
                      ),
                      const SizedBox(height: 16),
                      _buildTextField(
                        controller: _emailController,
                        label: 'Email',
                        keyboardType: TextInputType.emailAddress,
                        icon: Icons.email_outlined,
                      ),
                      const SizedBox(height: 16),
                      _buildTextField(
                        controller: _mobileController,
                        label: 'Mobile',
                        keyboardType: TextInputType.phone,
                        icon: Icons.phone_android,
                      ),
                      const SizedBox(height: 16),
                      _buildTextField(
                        controller: _usernameController,
                        label: 'Username',
                        icon: Icons.alternate_email,
                      ),
                      const SizedBox(height: 16),
                      _buildTextField(
                        controller: _qidController,
                        label: 'QID',
                        icon: Icons.badge_outlined,
                      ),
                      const SizedBox(height: 16),

                      // Passwords
                      TextFormField(
                        controller: _passwordController,
                        obscureText: _obscurePassword,
                        decoration: InputDecoration(
                          labelText: 'Password',
                          hintText: 'Enter your password',
                          hintStyle: TextStyle(
                              color: Colors.grey.shade400, fontSize: 13),
                          labelStyle: TextStyle(color: Colors.grey.shade600),
                          floatingLabelStyle: const TextStyle(color: darkGreen),
                          filled: true,
                          fillColor: Colors.grey.shade50,
                          border: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(12),
                            borderSide: BorderSide.none,
                          ),
                          enabledBorder: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(12),
                            borderSide: BorderSide.none,
                          ),
                          focusedBorder: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(12),
                            borderSide:
                                const BorderSide(color: darkGreen, width: 1.5),
                          ),
                          prefixIcon: Icon(Icons.lock_outline,
                              color: Colors.grey.shade600),
                          suffixIcon: IconButton(
                            icon: Icon(
                                _obscurePassword
                                    ? Icons.visibility_off
                                    : Icons.visibility,
                                color: Colors.grey.shade600),
                            onPressed: () => setState(
                                () => _obscurePassword = !_obscurePassword),
                          ),
                          contentPadding: const EdgeInsets.symmetric(
                              horizontal: 16, vertical: 16),
                        ),
                      ),
                      const SizedBox(height: 16),
                      TextFormField(
                        controller: _confirmController,
                        obscureText: _obscureConfirm,
                        decoration: InputDecoration(
                          labelText: 'Re Enter Password',
                          hintText: 'Confirm your password',
                          hintStyle: TextStyle(
                              color: Colors.grey.shade400, fontSize: 13),
                          labelStyle: TextStyle(color: Colors.grey.shade600),
                          floatingLabelStyle: const TextStyle(color: darkGreen),
                          filled: true,
                          fillColor: Colors.grey.shade50,
                          border: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(12),
                            borderSide: BorderSide.none,
                          ),
                          enabledBorder: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(12),
                            borderSide: BorderSide.none,
                          ),
                          focusedBorder: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(12),
                            borderSide:
                                const BorderSide(color: darkGreen, width: 1.5),
                          ),
                          prefixIcon: Icon(Icons.lock_outline,
                              color: Colors.grey.shade600),
                          suffixIcon: IconButton(
                            icon: Icon(
                                _obscureConfirm
                                    ? Icons.visibility_off
                                    : Icons.visibility,
                                color: Colors.grey.shade600),
                            onPressed: () => setState(
                                () => _obscureConfirm = !_obscureConfirm),
                          ),
                          contentPadding: const EdgeInsets.symmetric(
                              horizontal: 16, vertical: 16),
                        ),
                      ),

                      const SizedBox(height: 30),

                      // Batch Details Section
                      const Text(
                        'Batch Details',
                        style: TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.bold,
                          color: Colors.black87,
                        ),
                      ),
                      const SizedBox(height: 16),

                      // Last Class Attended Dropdown
                      DropdownButtonFormField<String>(
                        value: _lastClassAttended,
                        isExpanded: true,
                        decoration: InputDecoration(
                          labelText: 'Last Class Attended at the Institution',
                          labelStyle: TextStyle(color: Colors.grey.shade600),
                          floatingLabelStyle: const TextStyle(color: darkGreen),
                          filled: true,
                          fillColor: Colors.grey.shade50,
                          border: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(12),
                            borderSide: BorderSide.none,
                          ),
                          enabledBorder: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(12),
                            borderSide: BorderSide.none,
                          ),
                          focusedBorder: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(12),
                            borderSide:
                                const BorderSide(color: darkGreen, width: 1.5),
                          ),
                          contentPadding: const EdgeInsets.symmetric(
                            horizontal: 16,
                            vertical: 12,
                          ),
                        ),
                        items: const ['SSLC', 'Plus Two', 'College', 'Others']
                            .map(
                              (v) => DropdownMenuItem<String>(
                                value: v,
                                child: Text(v),
                              ),
                            )
                            .toList(),
                        onChanged: (v) {
                          setState(() {
                            _lastClassAttended = v;
                            if (_lastClassAttended != 'Others') {
                              _othersYear = null;
                            }
                            _recalculateMainBatch();
                          });
                        },
                      ),

                      const SizedBox(height: 16),

                      LayoutBuilder(
                        builder: (context, constraints) {
                          final startYear = 1986;
                          final currentYear = DateTime.now().year;
                          final years = List<int>.generate(
                            (currentYear - startYear) + 1,
                            (index) => startYear + index,
                          ).reversed.toList();

                          InputDecoration buildDecoration(
                            String label, {
                            Widget? suffixIcon,
                          }) {
                            return InputDecoration(
                              labelText: label,
                              labelStyle:
                                  TextStyle(color: Colors.grey.shade600),
                              floatingLabelStyle:
                                  const TextStyle(color: darkGreen),
                              filled: true,
                              fillColor: Colors.grey.shade50,
                              border: OutlineInputBorder(
                                borderRadius: BorderRadius.circular(12),
                                borderSide: BorderSide.none,
                              ),
                              enabledBorder: OutlineInputBorder(
                                borderRadius: BorderRadius.circular(12),
                                borderSide: BorderSide.none,
                              ),
                              focusedBorder: OutlineInputBorder(
                                borderRadius: BorderRadius.circular(12),
                                borderSide: const BorderSide(
                                    color: darkGreen, width: 1.5),
                              ),
                              suffixIcon: suffixIcon,
                              contentPadding: const EdgeInsets.symmetric(
                                horizontal: 16,
                                vertical: 12,
                              ),
                            );
                          }

                          DropdownButtonFormField<int> buildYearDropdown({
                            required String label,
                            required int? value,
                            required ValueChanged<int?> onChanged,
                          }) {
                            return DropdownButtonFormField<int>(
                              value: value,
                              isExpanded: true,
                              decoration: buildDecoration(
                                label,
                                suffixIcon: value == null
                                    ? null
                                    : IconButton(
                                        onPressed: () {
                                          setState(() {
                                            onChanged(null);
                                            _recalculateMainBatch();
                                          });
                                        },
                                        icon: const Icon(Icons.clear),
                                        tooltip: 'Clear',
                                      ),
                              ),
                              items: years
                                  .map(
                                    (y) => DropdownMenuItem<int>(
                                      value: y,
                                      child: Text(y.toString()),
                                    ),
                                  )
                                  .toList(),
                              onChanged: (v) {
                                onChanged(v);
                                setState(() {
                                  _recalculateMainBatch();
                                });
                              },
                            );
                          }

                          return Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              buildYearDropdown(
                                label: 'SSLC (10th) - Year',
                                value: _sslcYear,
                                onChanged: (v) => _sslcYear = v,
                              ),
                              const SizedBox(height: 16),
                              buildYearDropdown(
                                label: 'Plus Two (12th) - Year',
                                value: _plusTwoYear,
                                onChanged: (v) => _plusTwoYear = v,
                              ),
                              const SizedBox(height: 16),
                              buildYearDropdown(
                                label: 'College - Year',
                                value: _collegeYear,
                                onChanged: (v) => _collegeYear = v,
                              ),
                              if (_lastClassAttended == 'Others') ...[
                                const SizedBox(height: 24),
                                const Text(
                                  'Others',
                                  style: TextStyle(
                                    fontSize: 16,
                                    fontWeight: FontWeight.bold,
                                    color: Colors.black87,
                                  ),
                                ),
                                const SizedBox(height: 12),
                                buildYearDropdown(
                                  label: 'Year of Leaving the Institution',
                                  value: _othersYear,
                                  onChanged: (v) => _othersYear = v,
                                ),
                                const SizedBox(height: 12),
                                if (_othersYear != null)
                                  Text(
                                    'Batch Name: ${_batchNameFromMainBatch(_othersYear) ?? ''}',
                                    style: const TextStyle(
                                      fontSize: 13,
                                      fontWeight: FontWeight.w600,
                                      color: Colors.black87,
                                    ),
                                  ),
                              ],
                              const SizedBox(height: 16),
                              if (_mainBatchType != null &&
                                  _mainBatchYear != null)
                                Text(
                                  'Main Batch: $_mainBatchType ($_mainBatchYear) - ${_batchNameFromMainBatch(_mainBatchYear) ?? ''}',
                                  style: const TextStyle(
                                    fontSize: 13,
                                    fontWeight: FontWeight.w600,
                                    color: Colors.black87,
                                  ),
                                ),
                            ],
                          );
                        },
                      ),

                      const SizedBox(height: 24),
                      Divider(color: Colors.grey.shade300),
                      const SizedBox(height: 16),

                      // Terms
                      Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          SizedBox(
                            width: 24,
                            height: 24,
                            child: Checkbox(
                              value: _termsAccepted,
                              activeColor: darkGreen,
                              shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(4)),
                              onChanged: (val) =>
                                  setState(() => _termsAccepted = val ?? false),
                            ),
                          ),
                          const SizedBox(width: 12),
                          const Expanded(
                            child: Text(
                              'I confirm that the information provided is accurate and I agree to the terms and conditions of this app.',
                              style: TextStyle(
                                  color: Colors.grey,
                                  fontSize: 12,
                                  height: 1.4),
                            ),
                          ),
                        ],
                      ),

                      const SizedBox(height: 24),

                      // Sign Up Button -> Large Pill Button for better CTA
                      InkWell(
                        onTap: isLoading ? null : _onSignUp,
                        borderRadius: BorderRadius.circular(30),
                        child: Container(
                          width: double.infinity,
                          padding: const EdgeInsets.symmetric(vertical: 16),
                          decoration: BoxDecoration(
                              color: isLoading
                                  ? darkGreen.withOpacity(0.6)
                                  : darkGreen,
                              borderRadius: BorderRadius.circular(30),
                              boxShadow: [
                                BoxShadow(
                                  color: darkGreen.withOpacity(0.3),
                                  blurRadius: 8,
                                  offset: const Offset(0, 4),
                                ),
                              ]),
                          child: isLoading
                              ? const Center(
                                  child: SizedBox(
                                    width: 22,
                                    height: 22,
                                    child: CircularProgressIndicator(
                                      strokeWidth: 2,
                                      valueColor:
                                          AlwaysStoppedAnimation(Colors.white),
                                    ),
                                  ),
                                )
                              : Row(
                                  mainAxisAlignment: MainAxisAlignment.center,
                                  children: const [
                                    Text(
                                      'Sign Up',
                                      style: TextStyle(
                                        fontSize: 18,
                                        fontWeight: FontWeight.bold,
                                        color: Colors.white,
                                      ),
                                    ),
                                    SizedBox(width: 8),
                                    Icon(Icons.arrow_forward,
                                        size: 20, color: Colors.white),
                                  ],
                                ),
                        ),
                      ),

                      const SizedBox(height: 20),

                      // Already have account
                      Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            const Text("Already have an account? ",
                                style: TextStyle(
                                    fontSize: 12, color: Colors.grey)),
                            GestureDetector(
                              onTap: () => Navigator.of(context).pop(),
                              child: const Text("Log In",
                                  style: TextStyle(
                                      fontSize: 12,
                                      color: darkGreen,
                                      fontWeight: FontWeight.bold)),
                            ),
                          ]),
                      const SizedBox(height: 30),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildTextField({
    required TextEditingController controller,
    required String label,
    required IconData icon,
    TextInputType? keyboardType,
  }) {
    const darkGreen = Color(0xFF0D3B36);
    return TextFormField(
      controller: controller,
      keyboardType: keyboardType,
      style: const TextStyle(fontWeight: FontWeight.w500),
      decoration: InputDecoration(
        labelText: label,
        labelStyle: TextStyle(color: Colors.grey.shade600),
        floatingLabelStyle: const TextStyle(color: darkGreen),
        hintText: 'Enter your ${label.toLowerCase()}',
        hintStyle: TextStyle(color: Colors.grey.shade400, fontSize: 13),
        filled: true,
        fillColor: Colors.grey.shade50,
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: BorderSide.none,
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: BorderSide.none,
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: const BorderSide(color: darkGreen, width: 1.5),
        ),
        prefixIcon: Icon(icon, color: Colors.grey.shade600),
        contentPadding:
            const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
      ),
    );
  }
}
