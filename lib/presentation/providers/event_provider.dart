import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_storage/firebase_storage.dart';
import 'package:flutter/foundation.dart';
import 'dart:io';

class EventProvider extends ChangeNotifier {
  final FirebaseFirestore _firestore;
  final FirebaseStorage _storage;
  final FirebaseAuth _auth;

  EventProvider({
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

  Future<void> createEvent({
    required String title,
    required String description,
    required DateTime date,
    required String venue,
    String? posterImagePath,
  }) async {
    _setError(null);
    _setLoading(true);

    try {
      final uid = _auth.currentUser?.uid;

      String? posterUrl;
      if (posterImagePath != null && posterImagePath.trim().isNotEmpty) {
        posterUrl = await _uploadEventPoster(file: File(posterImagePath));
      }

      final now = FieldValue.serverTimestamp();
      final docRef = _firestore.collection('events').doc();
      await docRef.set({
        'id': docRef.id,
        'title': title,
        'description': description,
        'venue': venue,
        'eventDate': Timestamp.fromDate(date),
        'posterUrl': posterUrl,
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

  Future<String> _uploadEventPoster({required File file}) async {
    final filename = DateTime.now().millisecondsSinceEpoch.toString();
    final ref = _storage.ref().child('events/posters/$filename.jpg');
    await ref.putFile(
      file,
      SettableMetadata(contentType: 'image/jpeg'),
    );
    return ref.getDownloadURL();
  }
}
