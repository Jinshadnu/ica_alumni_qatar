import 'dart:io';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_storage/firebase_storage.dart';
import 'package:flutter/foundation.dart';

class ExcomProvider extends ChangeNotifier {
  final FirebaseFirestore _firestore;
  final FirebaseStorage _storage;
  final FirebaseAuth _auth;

  ExcomProvider({
    FirebaseFirestore? firestore,
    FirebaseStorage? storage,
    FirebaseAuth? auth,
  })  : _firestore = firestore ?? FirebaseFirestore.instance,
        _storage = storage ?? FirebaseStorage.instance,
        _auth = auth ?? FirebaseAuth.instance;

  bool _isLoading = false;
  String? _errorMessage;

  bool get isLoading => _isLoading;
  String? get errorMessage => _errorMessage;

  void _setLoading(bool value) {
    _isLoading = value;
    notifyListeners();
  }

  void _setError(String? message) {
    _errorMessage = message;
    notifyListeners();
  }

  Future<void> createMember({
    required int yearStart,
    required int yearEnd,
    required String name,
    required String designation,
    required String duties,
    String? photoPath,
  }) async {
    _setError(null);
    _setLoading(true);

    try {
      final yearRange = '$yearStart-$yearEnd';
      final uid = _auth.currentUser?.uid;

      final now = FieldValue.serverTimestamp();

      await _firestore.collection('excom').doc(yearRange).set({
        'yearRange': yearRange,
        'yearStart': yearStart,
        'yearEnd': yearEnd,
        'createdBy': uid,
        'updatedAt': now,
        'createdAt': now,
      }, SetOptions(merge: true));

      final memberRef = _firestore
          .collection('excom')
          .doc(yearRange)
          .collection('members')
          .doc();

      String? photoUrl;
      if (photoPath != null && photoPath.trim().isNotEmpty) {
        photoUrl = await _uploadMemberPhoto(
          yearRange: yearRange,
          memberId: memberRef.id,
          file: File(photoPath),
        );
      }

      await memberRef.set({
        'id': memberRef.id,
        'yearRange': yearRange,
        'name': name,
        'designation': designation,
        'duties': duties,
        'photoUrl': photoUrl,
        'createdBy': uid,
        'createdAt': now,
        'updatedAt': now,
        'status': 'published',
      }, SetOptions(merge: true));
    } catch (e) {
      _setError(e.toString());
      rethrow;
    } finally {
      _setLoading(false);
    }
  }

  Future<String> _uploadMemberPhoto({
    required String yearRange,
    required String memberId,
    required File file,
  }) async {
    final ref =
        _storage.ref().child('excom/$yearRange/members/$memberId/photo.jpg');
    await ref.putFile(
      file,
      SettableMetadata(contentType: 'image/jpeg'),
    );
    return ref.getDownloadURL();
  }
}
