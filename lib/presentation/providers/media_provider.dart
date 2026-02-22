import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_storage/firebase_storage.dart';
import 'package:flutter/foundation.dart';
import 'dart:io';

enum MediaType {
  photo,
  video,
  link,
}

class MediaProvider extends ChangeNotifier {
  final FirebaseFirestore _firestore;
  final FirebaseStorage _storage;
  final FirebaseAuth _auth;

  MediaProvider({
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

  Future<void> createMediaBundle({
    required String title,
    String? description,
    String? photoFilePath,
    String? videoFilePath,
    String? linkUrl,
  }) async {
    _setError(null);
    _setLoading(true);

    try {
      final uid = _auth.currentUser?.uid;
      if (uid == null) {
        throw StateError('You must be logged in to add media.');
      }

      final hasPhoto = photoFilePath != null && photoFilePath.trim().isNotEmpty;
      final hasVideo = videoFilePath != null && videoFilePath.trim().isNotEmpty;
      final hasLink = linkUrl != null && linkUrl.trim().isNotEmpty;

      if (!hasPhoto && !hasVideo && !hasLink) {
        throw StateError('Please add at least one item (photo/video/link).');
      }

      final now = FieldValue.serverTimestamp();
      final docRef = _firestore.collection('media').doc();

      String? photoUrl;
      if (hasPhoto) {
        final photoPath = photoFilePath.trim();
        photoUrl = await _uploadMediaFile(
          path: 'media/${docRef.id}/photo.jpg',
          contentType: 'image/jpeg',
          file: File(photoPath),
        );
      }

      String? videoUrl;
      if (hasVideo) {
        final videoPath = videoFilePath.trim();
        videoUrl = await _uploadMediaFile(
          path: 'media/${docRef.id}/video.mp4',
          contentType: 'video/mp4',
          file: File(videoPath),
        );
      }

      final trimmedLink = hasLink ? linkUrl.trim() : null;

      final data = <String, Object?>{
        'id': docRef.id,
        'title': title,
        'createdBy': uid,
        'createdAt': now,
        'updatedAt': now,
      };

      final trimmedDescription = description?.trim();
      if (trimmedDescription != null && trimmedDescription.isNotEmpty) {
        data['description'] = trimmedDescription;
      }
      if (photoUrl != null && photoUrl.trim().isNotEmpty) {
        data['photoUrl'] = photoUrl;
      }
      if (videoUrl != null && videoUrl.trim().isNotEmpty) {
        data['videoUrl'] = videoUrl;
      }
      if (trimmedLink != null && trimmedLink.trim().isNotEmpty) {
        data['linkUrl'] = trimmedLink;
      }

      await docRef.set(data, SetOptions(merge: true));
    } catch (e) {
      _setError(e.toString());
      rethrow;
    } finally {
      _setLoading(false);
    }
  }

  Future<void> createMedia({
    required MediaType type,
    required String title,
    String? description,
    String? linkUrl,
    String? filePath,
  }) async {
    _setError(null);
    _setLoading(true);

    try {
      final uid = _auth.currentUser?.uid;
      if (uid == null) {
        throw StateError('You must be logged in to add media.');
      }

      String? mediaUrl;
      if (type == MediaType.link) {
        mediaUrl = linkUrl;
      } else {
        if (filePath == null || filePath.trim().isEmpty) {
          throw StateError('Please select a file.');
        }
        final filename = DateTime.now().millisecondsSinceEpoch.toString();
        final ext = type == MediaType.video ? 'mp4' : 'jpg';
        final contentType =
            type == MediaType.video ? 'video/mp4' : 'image/jpeg';
        final folder = type == MediaType.video ? 'videos' : 'photos';
        mediaUrl = await _uploadMediaFile(
          path: 'media/$folder/$filename.$ext',
          contentType: contentType,
          file: File(filePath),
        );
      }

      final now = FieldValue.serverTimestamp();
      final docRef = _firestore.collection('media').doc();
      await docRef.set({
        'id': docRef.id,
        'type': type.name,
        'title': title,
        'description': description,
        'mediaUrl': mediaUrl,
        'createdBy': uid,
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

  Future<String> _uploadMediaFile({
    required String path,
    required String contentType,
    required File file,
  }) async {
    final ref = _storage.ref().child(path);

    await ref.putFile(
      file,
      SettableMetadata(contentType: contentType),
    );

    return ref.getDownloadURL();
  }
}
