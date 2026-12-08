import 'dart:async';

import 'package:cloud_firestore/cloud_firestore.dart';

import '../models/image_upload.dart';
import '../models/profile_details.dart';
import 'media_repository.dart';

class ProfileRepository {
  ProfileRepository(this._db, String uid, this._media)
    : _profile = _db.collection('users').doc(uid);

  final FirebaseFirestore _db;
  final DocumentReference<Map<String, dynamic>> _profile;
  final MediaRepository _media;

  Future<ProfileDetails> load() async =>
      ProfileDetails.fromMap((await _profile.get()).data());

  Future<void> saveContactEmail(String email) =>
      _profile.set({'contactEmail': email}, SetOptions(merge: true));

  Future<String> saveAvatar(ImageUpload avatar) async {
    final path = await _media.upload(avatar, avatar: true);
    try {
      final previous = await _db.runTransaction((transaction) async {
        final snapshot = await transaction.get(_profile);
        transaction.set(_profile, {
          'avatarPath': path,
        }, SetOptions(merge: true));
        return snapshot.data()?['avatarPath'] as String?;
      });
      unawaited(_media.discard(previous));
      return path;
    } catch (_) {
      unawaited(_media.discard(path));
      rethrow;
    }
  }
}
