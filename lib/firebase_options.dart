// ignore_for_file: lines_longer_than_80_chars, avoid_classes_with_only_static_members
import 'package:firebase_core/firebase_core.dart' show FirebaseOptions;
import 'package:flutter/foundation.dart'
    show defaultTargetPlatform, kIsWeb, TargetPlatform;

/// Default [FirebaseOptions] for use with your Firebase apps.
class DefaultFirebaseOptions {
  static FirebaseOptions get currentPlatform {
    if (kIsWeb) {
      return web;
    }
    switch (defaultTargetPlatform) {
      case TargetPlatform.android:
        throw UnsupportedError(
          'DefaultFirebaseOptions are not configured for android - '
          'you can reconfigure this by running the FlutterFire CLI again.',
        );
      case TargetPlatform.iOS:
        throw UnsupportedError(
          'DefaultFirebaseOptions are not configured for ios - '
          'you can reconfigure this by running the FlutterFire CLI again.',
        );
      case TargetPlatform.macOS:
        throw UnsupportedError(
          'DefaultFirebaseOptions are not configured for macos - '
          'you can reconfigure this by running the FlutterFire CLI again.',
        );
      case TargetPlatform.windows:
        throw UnsupportedError(
          'DefaultFirebaseOptions are not configured for windows - '
          'you can reconfigure this by running the FlutterFire CLI again.',
        );
      case TargetPlatform.linux:
        throw UnsupportedError(
          'DefaultFirebaseOptions are not configured for linux - '
          'you can reconfigure this by running the FlutterFire CLI again.',
        );
      default:
        throw UnsupportedError(
          'DefaultFirebaseOptions are not supported for this platform.',
        );
    }
  }

  // ✅ ફાઈનલ Web Configuration (Updated with your new Config)
  static const FirebaseOptions web = FirebaseOptions(
    apiKey: 'AIzaSyBCSi2Rsqtr-GuJLTQVJeGELlpWkelz1kg', // <-- Updated API Key
    appId: '1:137759001442:web:c646e0447f24aa41d7fa3b', // <-- Updated App ID
    messagingSenderId: '137759001442',
    projectId: 'gpay-clone-3304c',
    authDomain: 'gpay-clone-3304c.firebaseapp.com',
    storageBucket: 'gpay-clone-3304c.firebasestorage.app',
    measurementId: 'G-M5CXW6WQQ0', // <-- Updated Measurement ID
  );
}