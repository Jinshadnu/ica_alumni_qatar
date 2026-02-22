import 'dart:io';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:provider/provider.dart';

import '../../providers/alumni_provider.dart';

class AddBatchPage extends StatefulWidget {
  const AddBatchPage({super.key});

  @override
  State<AddBatchPage> createState() => _AddBatchPageState();
}

class _AddBatchPageState extends State<AddBatchPage> {
  final _formKey = GlobalKey<FormState>();
  final _nameController = TextEditingController();
  final _descriptionController = TextEditingController();

  // Education type and year selection
  String? _selectedEducationType;
  int? _selectedYear;
  int? _sslcYear;

  File? _logoImage;
  bool _isLoading = false;

  final List<String> _educationTypes = ['SSLC', 'Plus Two', 'College'];

  // Batch mapping based on SSLC year (1986-2021)
  final Map<int, Map<String, dynamic>> _batchMapping = {
    1986: {'plusTwo': null, 'college': null, 'name': '1986 Veterans'},
    1987: {'plusTwo': null, 'college': null, 'name': '1987 Veterans'},
    1988: {'plusTwo': null, 'college': null, 'name': '1988 Veterans'},
    1989: {'plusTwo': null, 'college': null, 'name': '1989 Veterans'},
    1990: {'plusTwo': null, 'college': null, 'name': '1990 Veterans'},
    1991: {'plusTwo': 1993, 'college': null, 'name': '1991 Veterans'},
    1992: {'plusTwo': 1994, 'college': null, 'name': '1992 Veterans'},
    1993: {'plusTwo': 1995, 'college': null, 'name': '1993 Bellbottoms'},
    1994: {'plusTwo': 1996, 'college': null, 'name': 'Batch 1994'},
    1995: {'plusTwo': 1997, 'college': null, 'name': '1995 Biswingers'},
    1996: {'plusTwo': 1998, 'college': null, 'name': 'Batch 1996'},
    1997: {'plusTwo': 1999, 'college': null, 'name': 'Batch 1997'},
    1998: {'plusTwo': 2000, 'college': null, 'name': '1998 Riders'},
    1999: {'plusTwo': 2001, 'college': 2005, 'name': '1999 Panthers'},
    2000: {'plusTwo': 2002, 'college': 2005, 'name': '2000 Batch Millennium'},
    2001: {'plusTwo': 2003, 'college': 2006, 'name': '2001 Chiasma'},
    2002: {'plusTwo': 2004, 'college': 2007, 'name': '2002 Boomerangs'},
    2003: {'plusTwo': 2005, 'college': 2008, 'name': '2003 Dare Devils'},
    2004: {'plusTwo': 2006, 'college': 2009, 'name': '2004 Amity'},
    2005: {'plusTwo': 2007, 'college': 2010, 'name': '2005 Stonkers'},
    2006: {'plusTwo': 2008, 'college': 2011, 'name': '2006 Zealots'},
    2007: {'plusTwo': 2009, 'college': 2012, 'name': '2007 Comradez'},
    2008: {'plusTwo': 2010, 'college': 2013, 'name': '2008 Martyrz'},
    2009: {'plusTwo': 2011, 'college': 2014, 'name': '2009 Nikamachi'},
    2010: {'plusTwo': 2012, 'college': 2015, 'name': '2010 Bigz'},
    2011: {'plusTwo': 2013, 'college': 2016, 'name': '2011 Borgadix'},
    2012: {'plusTwo': 2014, 'college': 2017, 'name': '2012 Marmaduke'},
    2013: {'plusTwo': 2015, 'college': 2018, 'name': '2013 Feodx'},
    2014: {'plusTwo': 2016, 'college': 2019, 'name': '2014 Kemothi'},
    2015: {'plusTwo': 2017, 'college': 2020, 'name': '2015 Dekentenz'},
    2016: {'plusTwo': 2018, 'college': 2021, 'name': '2016 Bokarchiox'},
    2017: {'plusTwo': 2019, 'college': 2022, 'name': '2017 Kibera Marzanioz'},
    2018: {'plusTwo': 2020, 'college': 2023, 'name': '2018 Aramiyakx'},
    2019: {'plusTwo': 2021, 'college': 2024, 'name': 'Batch 2019'},
    2020: {'plusTwo': 2022, 'college': 2025, 'name': 'Batch 2020'},
    2021: {'plusTwo': 2023, 'college': 2026, 'name': 'Batch 2021'},
  };

  List<int> get _sslcYears => _batchMapping.keys.toList()..sort();

  List<int> get _plusTwoYears {
    final years = <int>[];
    for (final entry in _batchMapping.entries) {
      final plusTwo = entry.value['plusTwo'] as int?;
      if (plusTwo != null && !years.contains(plusTwo)) {
        years.add(plusTwo);
      }
    }
    return years..sort();
  }

  List<int> get _collegeYears {
    final years = <int>[];
    for (final entry in _batchMapping.entries) {
      final college = entry.value['college'] as int?;
      if (college != null && !years.contains(college)) {
        years.add(college);
      }
    }
    return years..sort();
  }

  List<int> get _availableYears {
    switch (_selectedEducationType) {
      case 'SSLC':
        return _sslcYears;
      case 'Plus Two':
        return _plusTwoYears;
      case 'College':
        return _collegeYears;
      default:
        return [];
    }
  }

  void _onEducationTypeChanged(String? type) {
    setState(() {
      _selectedEducationType = type;
      _selectedYear = null;
      _sslcYear = null;
    });
  }

  void _onYearChanged(int? year) {
    if (year == null) return;

    setState(() {
      _selectedYear = year;

      // Find the SSLC year based on selected type and year
      if (_selectedEducationType == 'SSLC') {
        _sslcYear = year;
      } else if (_selectedEducationType == 'Plus Two') {
        // Find SSLC year that has this Plus Two year
        for (final entry in _batchMapping.entries) {
          if (entry.value['plusTwo'] == year) {
            _sslcYear = entry.key;
            break;
          }
        }
      } else if (_selectedEducationType == 'College') {
        // Find SSLC year that has this College year
        for (final entry in _batchMapping.entries) {
          if (entry.value['college'] == year) {
            _sslcYear = entry.key;
            break;
          }
        }
      }
    });
  }

  Future<void> _pickLogo() async {
    final picker = ImagePicker();
    final pickedFile = await picker.pickImage(
      source: ImageSource.gallery,
      maxWidth: 512,
      maxHeight: 512,
      imageQuality: 85,
    );

    if (pickedFile != null) {
      setState(() {
        _logoImage = File(pickedFile.path);
      });
    }
  }

  Future<void> _takePhoto() async {
    final picker = ImagePicker();
    final pickedFile = await picker.pickImage(
      source: ImageSource.camera,
      maxWidth: 512,
      maxHeight: 512,
      imageQuality: 85,
    );

    if (pickedFile != null) {
      setState(() {
        _logoImage = File(pickedFile.path);
      });
    }
  }

  void _showImageSourceDialog() {
    showModalBottomSheet(
      context: context,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (context) => SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(20),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Text(
                'Select Batch Logo',
                style: TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 20),
              ListTile(
                leading: Container(
                  padding: const EdgeInsets.all(10),
                  decoration: BoxDecoration(
                    color: const Color(0xFF00332C).withOpacity(0.1),
                    shape: BoxShape.circle,
                  ),
                  child:
                      const Icon(Icons.photo_library, color: Color(0xFF00332C)),
                ),
                title: const Text('Choose from Gallery'),
                onTap: () {
                  Navigator.pop(context);
                  _pickLogo();
                },
              ),
              ListTile(
                leading: Container(
                  padding: const EdgeInsets.all(10),
                  decoration: BoxDecoration(
                    color: const Color(0xFF00332C).withOpacity(0.1),
                    shape: BoxShape.circle,
                  ),
                  child: const Icon(Icons.camera_alt, color: Color(0xFF00332C)),
                ),
                title: const Text('Take a Photo'),
                onTap: () {
                  Navigator.pop(context);
                  _takePhoto();
                },
              ),
              if (_logoImage != null)
                ListTile(
                  leading: Container(
                    padding: const EdgeInsets.all(10),
                    decoration: BoxDecoration(
                      color: Colors.red.withOpacity(0.1),
                      shape: BoxShape.circle,
                    ),
                    child: const Icon(Icons.delete, color: Colors.red),
                  ),
                  title: const Text('Remove Logo',
                      style: TextStyle(color: Colors.red)),
                  onTap: () {
                    Navigator.pop(context);
                    setState(() {
                      _logoImage = null;
                    });
                  },
                ),
            ],
          ),
        ),
      ),
    );
  }

  Future<void> _saveBatch() async {
    if (!_formKey.currentState!.validate()) return;

    if (_selectedEducationType == null || _selectedYear == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Please select Education Type and Year'),
          backgroundColor: Colors.red,
        ),
      );
      return;
    }

    setState(() => _isLoading = true);

    try {
      final provider = context.read<AlumniProvider>();

      await provider.createBatch(
        name: _nameController.text.trim(),
        year: _sslcYear ?? _selectedYear!,
        educationType: _selectedEducationType!,
        selectedYear: _selectedYear!,
        description: _descriptionController.text.trim(),
        logoFile: _logoImage,
      );

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Batch created successfully!'),
            backgroundColor: Color(0xFF1B5E20),
          ),
        );
        Navigator.pop(context);
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Error creating batch: $e'),
            backgroundColor: Colors.red,
          ),
        );
      }
    } finally {
      if (mounted) {
        setState(() => _isLoading = false);
      }
    }
  }

  @override
  void dispose() {
    _nameController.dispose();
    _descriptionController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    const primaryGreen = Color(0xFF00332C);

    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        backgroundColor: primaryGreen,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: Colors.white),
          onPressed: () => Navigator.pop(context),
        ),
        title: const Text(
          'Add New Batch',
          style: TextStyle(
            color: Colors.white,
            fontWeight: FontWeight.bold,
          ),
        ),
        centerTitle: true,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Logo Upload Section
              Center(
                child: Column(
                  children: [
                    GestureDetector(
                      onTap: _showImageSourceDialog,
                      child: Container(
                        width: 120,
                        height: 120,
                        decoration: BoxDecoration(
                          color: const Color(0xFFF5F7FA),
                          borderRadius: BorderRadius.circular(20),
                          border: Border.all(
                            color: const Color(0xFF00332C).withOpacity(0.2),
                            width: 2,
                          ),
                        ),
                        child: _logoImage != null
                            ? ClipRRect(
                                borderRadius: BorderRadius.circular(18),
                                child: Image.file(
                                  _logoImage!,
                                  fit: BoxFit.cover,
                                  width: 120,
                                  height: 120,
                                ),
                              )
                            : Column(
                                mainAxisAlignment: MainAxisAlignment.center,
                                children: [
                                  Icon(
                                    Icons.add_photo_alternate_outlined,
                                    size: 40,
                                    color: const Color(0xFF00332C)
                                        .withOpacity(0.5),
                                  ),
                                  const SizedBox(height: 8),
                                  Text(
                                    'Add Logo',
                                    style: TextStyle(
                                      fontSize: 12,
                                      color: const Color(0xFF00332C)
                                          .withOpacity(0.5),
                                      fontWeight: FontWeight.w500,
                                    ),
                                  ),
                                ],
                              ),
                      ),
                    ),
                    const SizedBox(height: 8),
                    TextButton(
                      onPressed: _showImageSourceDialog,
                      child: Text(
                        _logoImage != null
                            ? 'Change Logo'
                            : 'Upload Batch Logo',
                        style: const TextStyle(
                          color: Color(0xFF00332C),
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                  ],
                ),
              ),

              const SizedBox(height: 24),

              // Education Type Dropdown
              DropdownButtonFormField<String>(
                value: _selectedEducationType,
                decoration: InputDecoration(
                  labelText: 'Education Level',
                  hintText: 'Select Education Level',
                  prefixIcon:
                      const Icon(Icons.school, color: Color(0xFF00332C)),
                  filled: true,
                  fillColor: const Color(0xFFF5F7FA),
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12),
                    borderSide: BorderSide.none,
                  ),
                  focusedBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12),
                    borderSide:
                        const BorderSide(color: Color(0xFF00332C), width: 1.5),
                  ),
                ),
                items: _educationTypes.map((type) {
                  return DropdownMenuItem<String>(
                    value: type,
                    child: Text(type),
                  );
                }).toList(),
                onChanged: _onEducationTypeChanged,
                validator: (value) {
                  if (value == null || value.isEmpty) {
                    return 'Please select education level';
                  }
                  return null;
                },
              ),

              const SizedBox(height: 16),

              // Year Dropdown (dynamic based on education type)
              DropdownButtonFormField<int>(
                value: _selectedYear,
                decoration: InputDecoration(
                  labelText: _selectedEducationType != null
                      ? '$_selectedEducationType Year'
                      : 'Year',
                  hintText: _selectedEducationType != null
                      ? 'Select ${_selectedEducationType!.toLowerCase()} year'
                      : 'Select year',
                  prefixIcon: const Icon(Icons.calendar_today,
                      color: Color(0xFF00332C)),
                  filled: true,
                  fillColor: const Color(0xFFF5F7FA),
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12),
                    borderSide: BorderSide.none,
                  ),
                  focusedBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12),
                    borderSide:
                        const BorderSide(color: Color(0xFF00332C), width: 1.5),
                  ),
                ),
                items: _availableYears.map((year) {
                  return DropdownMenuItem<int>(
                    value: year,
                    child: Text('$year'),
                  );
                }).toList(),
                onChanged:
                    _selectedEducationType != null ? _onYearChanged : null,
                validator: (value) {
                  if (value == null) {
                    return 'Please select year';
                  }
                  return null;
                },
              ),

              SizedBox(height: 16),

              // Batch Name (Manual Entry)
              TextFormField(
                controller: _nameController,
                decoration: InputDecoration(
                  labelText: 'Batch Name',
                  hintText: 'Enter batch name (e.g., 2001 Chiasma)',
                  prefixIcon: const Icon(Icons.group, color: Color(0xFF00332C)),
                  filled: true,
                  fillColor: const Color(0xFFF5F7FA),
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12),
                    borderSide: BorderSide.none,
                  ),
                  focusedBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12),
                    borderSide:
                        const BorderSide(color: Color(0xFF00332C), width: 1.5),
                  ),
                ),
                validator: (value) {
                  if (value == null || value.trim().isEmpty) {
                    return 'Please enter batch name';
                  }
                  return null;
                },
              ),

              const SizedBox(height: 16),

              // Description
              TextFormField(
                controller: _descriptionController,
                maxLines: 3,
                decoration: InputDecoration(
                  labelText: 'Description (Optional)',
                  hintText: 'Enter batch description...',
                  prefixIcon:
                      const Icon(Icons.description, color: Color(0xFF00332C)),
                  filled: true,
                  fillColor: const Color(0xFFF5F7FA),
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12),
                    borderSide: BorderSide.none,
                  ),
                  focusedBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12),
                    borderSide:
                        const BorderSide(color: Color(0xFF00332C), width: 1.5),
                  ),
                  alignLabelWithHint: true,
                ),
              ),

              const SizedBox(height: 32),

              // Save Button
              SizedBox(
                width: double.infinity,
                height: 54,
                child: ElevatedButton(
                  onPressed: _isLoading ? null : _saveBatch,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: const Color(0xFF00332C),
                    foregroundColor: Colors.white,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                    elevation: 2,
                  ),
                  child: _isLoading
                      ? const SizedBox(
                          height: 24,
                          width: 24,
                          child: CircularProgressIndicator(
                            strokeWidth: 2,
                            valueColor:
                                AlwaysStoppedAnimation<Color>(Colors.white),
                          ),
                        )
                      : const Text(
                          'Create Batch',
                          style: TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
