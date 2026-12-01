import 'package:firebase_core/firebase_core.dart' show FirebaseOptions;
import 'package:flutter/foundation.dart' show kIsWeb;

class DefaultFirebaseOptions {
  static FirebaseOptions get currentPlatform {
    if (kIsWeb) {
      return web;
    }
    throw UnsupportedError(
      'DefaultFirebaseOptions налаштовані лише для Web у цьому проєкті.',
    );
  }

  static const FirebaseOptions web = FirebaseOptions(
    apiKey: 'AIzaSyC9GNDA0pUDU0U9guSGOVminbEyQ_DF9ck',
    appId: '1:45211174525:web:ceec2ab7b1544b0d08d314',
    messagingSenderId: '45211174525',
    projectId: 'eventful-app-labkpp',
    authDomain: 'eventful-app-labkpp.firebaseapp.com',
    storageBucket: 'eventful-app-labkpp.firebasestorage.app',
    measurementId: 'G-0TYGTLWLP6',
  );
}