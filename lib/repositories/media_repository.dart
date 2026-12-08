import 'dart:math';

import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_storage/firebase_storage.dart';
import 'package:sentry_flutter/sentry_flutter.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import '../models/image_upload.dart';

class MediaRepository {
  MediaRepository(this.uid);

  static const backend = String.fromEnvironment(
    'EVENTFUL_STORAGE',
    defaultValue: 'firebase',
  );
  static const bucket = 'eventful-media';
  static const supabaseUrl = String.fromEnvironment('SUPABASE_URL');
  static const supabaseKey = String.fromEnvironment('SUPABASE_PUBLISHABLE_KEY');

  final String uid;

  static Future<void> configure() async {
    if (supabaseUrl.isEmpty || supabaseKey.isEmpty) return;
    await Supabase.initialize(
      url: supabaseUrl,
      publishableKey: supabaseKey,
      accessToken: () async {
        final user = FirebaseAuth.instance.currentUser;
        if (user == null) throw StateError('Спочатку увійдіть у застосунок.');
        final token = await user.getIdTokenResult();
        if (token.claims?['role'] != 'authenticated') {
          throw StateError(
            'Для цього акаунта ще не налаштовано доступ до Supabase Storage.',
          );
        }
        return token.token;
      },
    );
  }

  StorageFileApi get _supabase {
    if (supabaseUrl.isEmpty || supabaseKey.isEmpty) {
      throw StateError('Налаштуйте SUPABASE_URL та SUPABASE_PUBLISHABLE_KEY.');
    }
    return Supabase.instance.client.storage.from(bucket);
  }

  Future<String> upload(ImageUpload file, {required bool avatar}) async {
    if (FirebaseAuth.instance.currentUser?.uid != uid) {
      throw StateError('Сеанс входу змінився. Увійдіть повторно.');
    }
    final random = Random.secure();
    final id = List.generate(
      16,
      (_) => random.nextInt(256).toRadixString(16).padLeft(2, '0'),
    ).join();
    final folder = avatar ? 'avatars' : 'covers';
    final object = 'users/$uid/$folder/$id.${file.extension}';
    switch (backend) {
      case 'firebase':
        await FirebaseStorage.instance
            .ref(object)
            .putData(
              file.bytes,
              SettableMetadata(contentType: file.contentType),
            );
      case 'supabase':
        await _supabase.uploadBinary(
          object,
          file.bytes,
          fileOptions: FileOptions(contentType: file.contentType),
        );
      default:
        throw StateError('Невідоме значення EVENTFUL_STORAGE.');
    }
    return '$backend/$object';
  }

  Future<String> downloadUrl(String path) async {
    final (provider, object) = _ownedObject(path);
    return switch (provider) {
      'firebase' => FirebaseStorage.instance.ref(object).getDownloadURL(),
      _ => _supabase.createSignedUrl(object, 300),
    };
  }

  Future<void> discard(String? path) async {
    if (path == null) return;
    try {
      final (provider, object) = _ownedObject(path);
      if (provider == 'firebase') {
        await FirebaseStorage.instance.ref(object).delete();
      } else {
        await _supabase.remove([object]);
      }
    } catch (error, stack) {
      await Sentry.captureException(error, stackTrace: stack);
    }
  }

  (String, String) _ownedObject(String path) {
    final parts = path.split('/');
    if (FirebaseAuth.instance.currentUser?.uid != uid ||
        parts.length != 5 ||
        !const ['firebase', 'supabase'].contains(parts.first) ||
        parts[1] != 'users' ||
        parts[2] != uid ||
        !const ['avatars', 'covers'].contains(parts[3]) ||
        !RegExp(r'^[a-f0-9]{32}\.(jpg|png)$').hasMatch(parts[4])) {
      throw StateError('Шлях до зображення недоступний.');
    }
    return (parts.first, parts.skip(1).join('/'));
  }
}
