import 'dart:io';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_storage/firebase_storage.dart';
import 'package:flutter/foundation.dart';

class CareerProvider extends ChangeNotifier {
  final FirebaseFirestore _firestore;
  final FirebaseStorage _storage;
  final FirebaseAuth _auth;

  CareerProvider({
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

  Future<void> createVacancy({
    required String jobTitle,
    required String jobSummary,
    required String email,
    required String contact,
    String? posterImagePath,
  }) async {
    return _createJobPost(
      type: 'vacant',
      jobTitle: jobTitle,
      jobSummary: jobSummary,
      email: email,
      contact: contact,
      posterImagePath: posterImagePath,
    );
  }

  Future<void> createWanted({
    required String jobTitle,
    required String jobSummary,
    required String email,
    required String contact,
    String? batch,
    String? totalExperience,
    String? cvLink,
    String? posterImagePath,
  }) async {
    return _createJobPost(
      type: 'wanted',
      jobTitle: jobTitle,
      jobSummary: jobSummary,
      email: email,
      contact: contact,
      batch: batch,
      totalExperience: totalExperience,
      cvLink: cvLink,
      posterImagePath: posterImagePath,
    );
  }

  Future<void> _createJobPost({
    required String type,
    required String jobTitle,
    required String jobSummary,
    required String email,
    required String contact,
    String? batch,
    String? totalExperience,
    String? cvLink,
    String? posterImagePath,
  }) async {
    _setError(null);
    _setLoading(true);

    try {
      final uid = _auth.currentUser?.uid;

      String? posterUrl;
      if (posterImagePath != null && posterImagePath.trim().isNotEmpty) {
        posterUrl = await _uploadVacancyPoster(file: File(posterImagePath));
      }

      final now = FieldValue.serverTimestamp();
      final docRef = _firestore.collection('job_vacancies').doc();

      await docRef.set({
        'id': docRef.id,
        'type': type,
        'jobTitle': jobTitle,
        'jobSummary': jobSummary,
        'email': email,
        'contact': contact,
        'batch': batch,
        'totalExperience': totalExperience,
        'cvLink': cvLink,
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

  Future<String> _uploadVacancyPoster({required File file}) async {
    final filename = DateTime.now().millisecondsSinceEpoch.toString();
    final ref = _storage.ref().child('career/vacancies/posters/$filename.jpg');
    await ref.putFile(
      file,
      SettableMetadata(contentType: 'image/jpeg'),
    );
    return ref.getDownloadURL();
  }
}
