import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_storage/firebase_storage.dart';
import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'dart:io';

class AuthProvider extends ChangeNotifier {
  final FirebaseAuth _auth;
  final FirebaseFirestore _firestore;
  final FirebaseStorage _storage;

  AuthProvider({
    FirebaseAuth? auth,
    FirebaseFirestore? firestore,
    FirebaseStorage? storage,
  })  : _auth = auth ?? FirebaseAuth.instance,
        _firestore = firestore ?? FirebaseFirestore.instance,
        _storage = storage ?? FirebaseStorage.instance;

  bool _isLoading = false;
  String? _errorMessage;

  bool get isLoading => _isLoading;
  String? get errorMessage => _errorMessage;
  User? get currentUser => _auth.currentUser;

  static const _spIsLoggedInKey = 'sp_is_logged_in';
  static const _spUidKey = 'sp_uid';

  Future<void> _persistSession(User user) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool(_spIsLoggedInKey, true);
    await prefs.setString(_spUidKey, user.uid);
  }

  Future<void> clearSession() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove(_spIsLoggedInKey);
    await prefs.remove(_spUidKey);
  }

  static Future<bool> hasSession() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getBool(_spIsLoggedInKey) ?? false;
  }

  void _setLoading(bool value) {
    _isLoading = value;
    notifyListeners();
  }

  void _setError(String? message) {
    _errorMessage = message;
    notifyListeners();
  }

  Future<void> createAccount({
    required String name,
    required String email,
    required String mobile,
    required String username,
    required String qid,
    required String password,
    required String educationLevel,
    required String? lastClassAttended,
    required String? leavingYear,
    required String batchName,
    String? profileImagePath,
    int? sslcYear,
    int? plusTwoYear,
    int? collegeYear,
    String? mainBatchType,
    int? mainBatchYear,
  }) async {
    _setError(null);
    _setLoading(true);

    try {
      final credential = await _auth.createUserWithEmailAndPassword(
        email: email,
        password: password,
      );

      final uid = credential.user?.uid;
      if (uid == null) {
        throw StateError('User creation failed.');
      }

      await credential.user?.updateDisplayName(name);

      String? photoUrl;
      if (profileImagePath != null && profileImagePath.trim().isNotEmpty) {
        photoUrl =
            await _uploadProfileImage(uid: uid, file: File(profileImagePath));
        if (photoUrl != null && photoUrl.trim().isNotEmpty) {
          await credential.user?.updatePhotoURL(photoUrl);
        }
      }

      final now = FieldValue.serverTimestamp();

      final userDocRef = _firestore.collection('users').doc(uid);
      final existingUserDoc = await userDocRef.get();

      if (existingUserDoc.exists) {
        await userDocRef.set({
          'uid': uid,
          'name': name,
          'email': email,
          'mobile': mobile,
          'username': username,
          'qid': qid,
          'educationLevel': educationLevel,
          'lastClassAttended': lastClassAttended,
          'leavingYear': leavingYear,
          'batchName': batchName,
          'sslcYear': sslcYear,
          'plusTwoYear': plusTwoYear,
          'collegeYear': collegeYear,
          'mainBatchType': mainBatchType,
          'mainBatchYear': mainBatchYear,
          'mainBatchKey': (mainBatchType != null && mainBatchYear != null)
              ? '${mainBatchType}_$mainBatchYear'
              : null,
          'photoUrl': photoUrl,
          'updatedAt': now,
        }, SetOptions(merge: true));
      } else {
        await userDocRef.set({
          'uid': uid,
          'name': name,
          'email': email,
          'mobile': mobile,
          'username': username,
          'qid': qid,
          'educationLevel': educationLevel,
          'lastClassAttended': lastClassAttended,
          'leavingYear': leavingYear,
          'batchName': batchName,
          'sslcYear': sslcYear,
          'plusTwoYear': plusTwoYear,
          'collegeYear': collegeYear,
          'mainBatchType': mainBatchType,
          'mainBatchYear': mainBatchYear,
          'mainBatchKey': (mainBatchType != null && mainBatchYear != null)
              ? '${mainBatchType}_$mainBatchYear'
              : null,
          'photoUrl': photoUrl,
          'role': 'member',
          'status': 'pending',
          'createdAt': now,
          'updatedAt': now,
        }, SetOptions(merge: true));
      }

      final normalizedUsername = username.trim().toLowerCase();
      if (normalizedUsername.isNotEmpty) {
        final usernameDocRef =
            _firestore.collection('usernames').doc(normalizedUsername);
        final existingUsernameDoc = await usernameDocRef.get();
        if (!existingUsernameDoc.exists) {
          await usernameDocRef.set({
            'username': normalizedUsername,
            'email': email,
            'uid': uid,
            'createdAt': now,
            'updatedAt': now,
          });
        }
      }

      final user = credential.user;
      if (user != null) {
        await _persistSession(user);
      }
    } on FirebaseAuthException catch (e) {
      _setError(e.message ?? e.code);
      rethrow;
    } catch (e) {
      _setError(e.toString());
      rethrow;
    } finally {
      _setLoading(false);
    }
  }

  Future<String?> _uploadProfileImage({
    required String uid,
    required File file,
  }) async {
    final ref = _storage.ref().child('users/$uid/profile.jpg');
    await ref.putFile(
      file,
      SettableMetadata(contentType: 'image/jpeg'),
    );
    return ref.getDownloadURL();
  }

  Future<void> signIn({
    required String identifier,
    required String password,
  }) async {
    _setError(null);
    _setLoading(true);

    try {
      final trimmed = identifier.trim();
      String email = trimmed;

      if (!trimmed.contains('@')) {
        final normalizedUsername = trimmed.toLowerCase();
        debugPrint(
          'AuthProvider.signIn: resolving username "$trimmed" -> "$normalizedUsername"',
        );
        try {
          // Secure lookup: resolve username via usernames/{username} mapping.
          // This avoids querying the entire users collection (which typically requires list permission).
          final usernameDoc = await _firestore
              .collection('usernames')
              .doc(normalizedUsername)
              .get();

          debugPrint(
            'AuthProvider.signIn: usernames doc exists=${usernameDoc.exists}',
          );

          if (!usernameDoc.exists) {
            throw StateError('No account found for this username.');
          }

          final userData = usernameDoc.data() ?? <String, dynamic>{};
          final resolvedEmail = userData['email'];

          debugPrint(
            'AuthProvider.signIn: resolved email=${resolvedEmail.runtimeType} "$resolvedEmail"',
          );

          if (resolvedEmail is! String || resolvedEmail.trim().isEmpty) {
            throw StateError(
              'User account has no email configured.',
            );
          }

          email = resolvedEmail.trim();
        } on FirebaseException catch (e) {
          if (e.code == 'permission-denied') {
            throw StateError(
              'Login permission denied. Update Firestore rules to allow reading usernames mapping.',
            );
          }
          rethrow;
        }
      }

      await _auth.signInWithEmailAndPassword(
        email: email,
        password: password,
      );

      final user = _auth.currentUser;
      if (user != null) {
        await _persistSession(user);
      }
    } on FirebaseAuthException catch (e) {
      _setError(e.message ?? e.code);
      rethrow;
    } catch (e) {
      _setError(e.toString());
      rethrow;
    } finally {
      _setLoading(false);
    }
  }

  Future<void> signOut() async {
    _setError(null);
    _setLoading(true);
    try {
      await _auth.signOut();
      await clearSession();
    } on FirebaseAuthException catch (e) {
      _setError(e.message ?? e.code);
      rethrow;
    } catch (e) {
      _setError(e.toString());
      rethrow;
    } finally {
      _setLoading(false);
    }
  }

  Future<void> changePassword({
    required String currentPassword,
    required String newPassword,
  }) async {
    _setError(null);
    _setLoading(true);

    final user = _auth.currentUser;
    final uid = user?.uid;

    try {
      if (user == null) {
        throw StateError('No authenticated user. Please login again.');
      }

      final email = user.email;
      if (email == null || email.trim().isEmpty) {
        throw StateError('No email found for this account.');
      }

      final credential =
          EmailAuthProvider.credential(email: email, password: currentPassword);
      await user.reauthenticateWithCredential(credential);

      await user.updatePassword(newPassword);
      await user.reload();

      await _firestore
          .collection('users')
          .doc(uid)
          .collection('security_logs')
          .add({
        'action': 'change_password',
        'success': true,
        'createdAt': FieldValue.serverTimestamp(),
      });
    } on FirebaseAuthException catch (e) {
      if (uid != null) {
        await _firestore
            .collection('users')
            .doc(uid)
            .collection('security_logs')
            .add({
          'action': 'change_password',
          'success': false,
          'errorCode': e.code,
          'createdAt': FieldValue.serverTimestamp(),
        });
      }
      _setError(e.message ?? e.code);
      rethrow;
    } catch (e) {
      if (uid != null) {
        await _firestore
            .collection('users')
            .doc(uid)
            .collection('security_logs')
            .add({
          'action': 'change_password',
          'success': false,
          'error': e.toString(),
          'createdAt': FieldValue.serverTimestamp(),
        });
      }
      _setError(e.toString());
      rethrow;
    } finally {
      _setLoading(false);
    }
  }

  Future<void> updateProfile({
    required Map<String, dynamic> updates,
    String? profileImagePath,
  }) async {
    _setError(null);
    _setLoading(true);

    try {
      final user = _auth.currentUser;
      final uid = user?.uid;
      if (user == null || uid == null) {
        throw StateError('No authenticated user. Please login again.');
      }

      String? photoUrl;
      if (profileImagePath != null && profileImagePath.trim().isNotEmpty) {
        photoUrl =
            await _uploadProfileImage(uid: uid, file: File(profileImagePath));
        if (photoUrl != null && photoUrl.trim().isNotEmpty) {
          await user.updatePhotoURL(photoUrl);
        }
      }

      final name = updates['name'];
      if (name is String && name.trim().isNotEmpty) {
        await user.updateDisplayName(name.trim());
      }

      final merged = <String, dynamic>{...updates};
      if (photoUrl != null && photoUrl.trim().isNotEmpty) {
        merged['photoUrl'] = photoUrl;
      }
      merged['updatedAt'] = FieldValue.serverTimestamp();

      await _firestore
          .collection('users')
          .doc(uid)
          .set(merged, SetOptions(merge: true));

      await user.reload();
    } on FirebaseAuthException catch (e) {
      _setError(e.message ?? e.code);
      rethrow;
    } catch (e) {
      _setError(e.toString());
      rethrow;
    } finally {
      _setLoading(false);
    }
  }
}
