import 'dart:io';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_storage/firebase_storage.dart';
import 'package:flutter/foundation.dart';

enum Gender { male, female }

class AlumniBatch {
  final String id;
  final int year;
  final String name;
  final String? logoAssetPath;
  final String? educationType;
  final int? selectedYear;
  final String? description;
  final String? createdBy;
  final DateTime? createdAt;
  final DateTime? updatedAt;
  final int memberCount;
  final bool isActive;

  const AlumniBatch({
    required this.id,
    required this.year,
    required this.name,
    this.logoAssetPath,
    this.educationType,
    this.selectedYear,
    this.description,
    this.createdBy,
    this.createdAt,
    this.updatedAt,
    this.memberCount = 0,
    this.isActive = true,
  });
}

class AlumniMember {
  final String id;
  final String name;
  final String registrationNumber;
  final String batchId;
  final Gender gender;
  final String? photoAssetPath;
  final String bloodGroup;
  final int sslcYear;
  final int plusTwoYear;
  final int collegeYear;
  final bool privilegeCardActive;
  final DateTime? privilegeValidUntil;
  final String mobileNumber;

  const AlumniMember({
    required this.id,
    required this.name,
    required this.registrationNumber,
    required this.batchId,
    required this.gender,
    required this.photoAssetPath,
    required this.bloodGroup,
    required this.sslcYear,
    required this.plusTwoYear,
    required this.collegeYear,
    required this.privilegeCardActive,
    required this.privilegeValidUntil,
    required this.mobileNumber,
  });
}

class AlumniProvider extends ChangeNotifier {
  String get currentUserBatchId => 'panthers';

  List<AlumniBatch> _batches = [];
  bool _isLoading = false;

  int _toInt(dynamic value, {int defaultValue = 0}) {
    if (value == null) return defaultValue;
    if (value is int) return value;
    if (value is num) return value.toInt();
    if (value is String) return int.tryParse(value.trim()) ?? defaultValue;
    return defaultValue;
  }

  List<AlumniBatch> get batches => _batches;
  bool get isLoading => _isLoading;

  // Fetch batches from Firebase
  Future<void> fetchBatches() async {
    _isLoading = true;
    notifyListeners();

    try {
      final firestore = FirebaseFirestore.instance;
      final snapshot = await firestore.collection('batches').get();

      final firebaseBatches = snapshot.docs.map((doc) {
        final data = doc.data() as Map<String, dynamic>;
        return AlumniBatch(
          id: (data['id'] as String?) ?? doc.id,
          year: _toInt(data['year']),
          name: (data['name'] as String?) ?? '',
          logoAssetPath: data['logoUrl'] as String?,
          educationType: data['educationType'] as String?,
          selectedYear: data['selectedYear'] == null
              ? null
              : _toInt(data['selectedYear'], defaultValue: 0),
          description: data['description'] as String?,
          createdBy: data['createdBy'] as String?,
          createdAt: (data['createdAt'] as Timestamp?)?.toDate(),
          updatedAt: (data['updatedAt'] as Timestamp?)?.toDate(),
          memberCount: _toInt(data['memberCount']),
          isActive: data['isActive'] as bool? ?? true,
        );
      }).toList();

      _batches = firebaseBatches;
      _batches.sort((a, b) => a.year.compareTo(b.year));
    } catch (e) {
      // ignore
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  final List<AlumniMember> _members = [
    AlumniMember(
      id: 'p1',
      name: 'Abdul Lathief Ali Mohamed',
      registrationNumber: 'ICAQ/0001',
      batchId: 'panthers',
      gender: Gender.male,
      photoAssetPath: null,
      bloodGroup: 'O+',
      sslcYear: 1999,
      plusTwoYear: 2001,
      collegeYear: 2005,
      privilegeCardActive: true,
      privilegeValidUntil: DateTime(2025, 12, 31),
      mobileNumber: '+9745036789',
    ),
    AlumniMember(
      id: 'p2',
      name: 'Fathimath Nishad',
      registrationNumber: 'ICAQ/0002',
      batchId: 'panthers',
      gender: Gender.male,
      photoAssetPath: null,
      bloodGroup: 'A+',
      sslcYear: 1999,
      plusTwoYear: 2001,
      collegeYear: 2005,
      privilegeCardActive: true,
      privilegeValidUntil: DateTime(2025, 12, 31),
      mobileNumber: '+9745036790',
    ),
    AlumniMember(
      id: 'p3',
      name: 'Aisha Khan',
      registrationNumber: 'ICAQ/0003',
      batchId: 'panthers',
      gender: Gender.female,
      photoAssetPath: null,
      bloodGroup: 'B+',
      sslcYear: 1999,
      plusTwoYear: 2001,
      collegeYear: 2005,
      privilegeCardActive: false,
      privilegeValidUntil: null,
      mobileNumber: '+9745036791',
    ),
    AlumniMember(
      id: 'p4',
      name: 'Mohammed Rizwan',
      registrationNumber: 'ICAQ/0004',
      batchId: 'millennium',
      gender: Gender.male,
      photoAssetPath: null,
      bloodGroup: 'O+',
      sslcYear: 2000,
      plusTwoYear: 2002,
      collegeYear: 2005,
      privilegeCardActive: true,
      privilegeValidUntil: DateTime(2025, 12, 31),
      mobileNumber: '+9745036792',
    ),
    AlumniMember(
      id: 'p5',
      name: 'Sara Ahmed',
      registrationNumber: 'ICAQ/0005',
      batchId: 'chiasma',
      gender: Gender.female,
      photoAssetPath: null,
      bloodGroup: 'AB+',
      sslcYear: 2001,
      plusTwoYear: 2003,
      collegeYear: 2006,
      privilegeCardActive: true,
      privilegeValidUntil: DateTime(2025, 12, 31),
      mobileNumber: '+9745036793',
    ),
    AlumniMember(
      id: 'p6',
      name: 'Khalid Ibrahim',
      registrationNumber: 'ICAQ/0006',
      batchId: 'boomerangs',
      gender: Gender.male,
      photoAssetPath: null,
      bloodGroup: 'A+',
      sslcYear: 2002,
      plusTwoYear: 2004,
      collegeYear: 2007,
      privilegeCardActive: false,
      privilegeValidUntil: null,
      mobileNumber: '+9745036794',
    ),
  ];

  List<AlumniMember> get members => _members;

  AlumniMember? getMemberById(String id) {
    try {
      return _members.firstWhere((member) => member.id == id);
    } catch (e) {
      return null;
    }
  }

  AlumniMember? getMemberByRegistrationNumber(String registrationNumber) {
    try {
      return _members.firstWhere(
          (member) => member.registrationNumber == registrationNumber);
    } catch (e) {
      return null;
    }
  }

  List<AlumniMember> getMembersByBatch(String batchId) {
    return _members.where((member) => member.batchId == batchId).toList();
  }

  List<AlumniMember> getMembersForBatch(String batchId) {
    return _members.where((member) => member.batchId == batchId).toList();
  }

  AlumniBatch? getBatchById(String id) {
    try {
      return _batches.firstWhere((batch) => batch.id == id);
    } catch (e) {
      return null;
    }
  }

  // Aliases for compatibility
  AlumniMember? memberById(String id) => getMemberById(id);
  AlumniBatch? batchById(String id) => getBatchById(id);
  List<AlumniMember> membersForBatch(String batchId) =>
      getMembersForBatch(batchId);

  Map<String, int> registrationsByBatch() {
    final Map<String, int> counts = {};
    for (final member in _members) {
      counts[member.batchId] = (counts[member.batchId] ?? 0) + 1;
    }
    return counts;
  }

  List<AlumniMember> searchMembers(String query) {
    final q = query.trim().toLowerCase();
    if (q.isEmpty) return const [];

    return _members.where((m) {
      return m.name.toLowerCase().contains(q) ||
          m.registrationNumber.toLowerCase().contains(q) ||
          m.mobileNumber.toLowerCase().contains(q);
    }).toList()
      ..sort((a, b) => a.name.toLowerCase().compareTo(b.name.toLowerCase()));
  }

  Future<void> createBatch({
    required String name,
    required int year,
    required String educationType,
    required int selectedYear,
    String? description,
    File? logoFile,
  }) async {
    final firestore = FirebaseFirestore.instance;
    final storage = FirebaseStorage.instance;
    final auth = FirebaseAuth.instance;

    // Check authentication
    final currentUser = auth.currentUser;
    if (currentUser == null) {
      throw Exception('User must be logged in to create a batch');
    }

    // Generate a unique ID from name (lowercase, no spaces)
    final id = name
        .toLowerCase()
        .replaceAll(' ', '_')
        .replaceAll(RegExp(r'[^a-z0-9_]'), '');

    // Check if batch already exists in Firestore
    final batchDoc = await firestore.collection('batches').doc(id).get();
    if (batchDoc.exists) {
      throw Exception('Batch with similar name already exists');
    }

    // Upload logo to Firebase Storage if provided
    String? logoUrl;
    if (logoFile != null) {
      try {
        final storageRef = storage.ref().child('batch_logos/$id.jpg');
        await storageRef.putFile(logoFile);
        logoUrl = await storageRef.getDownloadURL();
      } catch (e) {
        throw Exception('Failed to upload logo: $e');
      }
    }

    // Create batch document in Firestore with full schema
    final batchData = {
      'id': id,
      'name': name,
      'year': year,
      'educationType': educationType,
      'selectedYear': selectedYear,
      'description': description ?? '',
      'logoUrl': logoUrl ?? '',
      'createdBy': currentUser.uid,
      'createdAt': FieldValue.serverTimestamp(),
      'updatedAt': FieldValue.serverTimestamp(),
      'memberCount': 0,
      'isActive': true,
    };

    await firestore.collection('batches').doc(id).set(batchData);

    // Add to local list for immediate UI update
    final newBatch = AlumniBatch(
      id: id,
      year: year,
      name: name,
      logoAssetPath: logoUrl,
      educationType: educationType,
      selectedYear: selectedYear,
      description: description,
      createdBy: currentUser.uid,
      createdAt: DateTime.now(),
      updatedAt: DateTime.now(),
      memberCount: 0,
      isActive: true,
    );

    _batches.add(newBatch);
    notifyListeners();
  }
}
