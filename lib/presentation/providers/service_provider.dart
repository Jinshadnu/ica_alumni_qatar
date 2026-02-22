import 'dart:io';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_storage/firebase_storage.dart';
import 'package:flutter/foundation.dart';

class ServiceProvider extends ChangeNotifier {
  final FirebaseFirestore _firestore;
  final FirebaseStorage _storage;
  final FirebaseAuth _auth;

  ServiceProvider({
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

  Future<void> createService({
    required String companyName,
    required String details,
    required String contactDetails,
    required String googleLink,
    String? logoPath,
  }) async {
    _setError(null);
    _setLoading(true);

    try {
      final uid = _auth.currentUser?.uid;
      final now = FieldValue.serverTimestamp();
      final docRef = _firestore.collection('services').doc();

      String? logoUrl;
      if (logoPath != null && logoPath.trim().isNotEmpty) {
        logoUrl = await _uploadLogo(
          serviceId: docRef.id,
          file: File(logoPath),
        );
      }

      await docRef.set({
        'id': docRef.id,
        'companyName': companyName,
        'details': details,
        'contactDetails': contactDetails,
        'googleLink': googleLink,
        'logoUrl': logoUrl,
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

  Future<String> _uploadLogo({
    required String serviceId,
    required File file,
  }) async {
    final ref = _storage.ref().child('services/$serviceId/logo.jpg');
    await ref.putFile(
      file,
      SettableMetadata(contentType: 'image/jpeg'),
    );
    return ref.getDownloadURL();
  }
}
