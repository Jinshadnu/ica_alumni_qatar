import 'dart:io';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_storage/firebase_storage.dart';
import 'package:flutter/foundation.dart';

class SouqProvider extends ChangeNotifier {
  final FirebaseFirestore _firestore;
  final FirebaseStorage _storage;
  final FirebaseAuth _auth;

  SouqProvider({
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

  Future<void> createSouqItem({
    required String souqName,
    required String itemType,
    required String details,
    required String status,
    required String contactDetails,
    String? logoPath,
    List<String>? posterImagePaths,
    String? imagePath,
  }) async {
    _setError(null);
    _setLoading(true);

    try {
      final user = _auth.currentUser;
      final uid = user?.uid;
      final sellerName = user?.displayName;

      final now = FieldValue.serverTimestamp();
      final docRef = _firestore.collection('souq_items').doc();

      String? logoUrl;
      if (logoPath != null && logoPath.trim().isNotEmpty) {
        logoUrl = await _uploadLogo(
          itemId: docRef.id,
          file: File(logoPath),
        );
      }

      final paths = (posterImagePaths ?? [])
          .where((p) => p.trim().isNotEmpty)
          .take(3)
          .toList(growable: false);
      final List<String> posterUrls = [];
      for (int i = 0; i < paths.length; i++) {
        final url = await _uploadPoster(
          itemId: docRef.id,
          index: i,
          file: File(paths[i]),
        );
        posterUrls.add(url);
      }

      String? imageUrl;
      if (imagePath != null && imagePath.trim().isNotEmpty) {
        imageUrl = await _uploadItemImage(
          itemId: docRef.id,
          file: File(imagePath),
        );
      }

      await docRef.set({
        'id': docRef.id,
        'souqName': souqName,
        'itemType': itemType,
        'details': details,
        'status': status,
        'contactDetails': contactDetails,
        'logoUrl': logoUrl,
        'posterUrls': posterUrls,
        'imageUrl': imageUrl,
        'createdBy': uid,
        'sellerName': sellerName,
        'createdAt': now,
        'updatedAt': now,
      }, SetOptions(merge: true));
    } catch (e) {
      _setError(e.toString());
      rethrow;
    } finally {
      _setLoading(false);
    }
  }

  Future<String> _uploadItemImage({
    required String itemId,
    required File file,
  }) async {
    final ref = _storage.ref().child('souq/items/$itemId/image.jpg');
    await ref.putFile(
      file,
      SettableMetadata(contentType: 'image/jpeg'),
    );
    return ref.getDownloadURL();
  }

  Future<String> _uploadLogo({
    required String itemId,
    required File file,
  }) async {
    final ref = _storage.ref().child('souq/items/$itemId/logo.jpg');
    await ref.putFile(
      file,
      SettableMetadata(contentType: 'image/jpeg'),
    );
    return ref.getDownloadURL();
  }

  Future<String> _uploadPoster({
    required String itemId,
    required int index,
    required File file,
  }) async {
    final ref = _storage.ref().child('souq/items/$itemId/posters/$index.jpg');
    await ref.putFile(
      file,
      SettableMetadata(contentType: 'image/jpeg'),
    );
    return ref.getDownloadURL();
  }
}
