import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/foundation.dart';

class FormProvider extends ChangeNotifier {
  final FirebaseFirestore _firestore;
  final FirebaseAuth _auth;

  FormProvider({FirebaseFirestore? firestore, FirebaseAuth? auth})
      : _firestore = firestore ?? FirebaseFirestore.instance,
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

  Future<void> createForm({
    required String eventName,
    required String title,
    required String linkUrl,
    required DateTime endDate,
  }) async {
    _setError(null);
    _setLoading(true);

    try {
      final uid = _auth.currentUser?.uid;
      final now = FieldValue.serverTimestamp();
      final docRef = _firestore.collection('forms').doc();

      await docRef.set({
        'id': docRef.id,
        'eventName': eventName,
        'title': title,
        'linkUrl': linkUrl,
        'endDate': Timestamp.fromDate(endDate),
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
}
