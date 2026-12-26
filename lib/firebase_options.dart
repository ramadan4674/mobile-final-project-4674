import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/foundation.dart';

class DefaultFirebaseOptions {
  static const serverClientId =
      '561265141199-mncokuofflnru093lahdo14sgklu08v7.apps.googleusercontent.com';

  static FirebaseOptions get currentPlatform {
    if (kIsWeb || defaultTargetPlatform != TargetPlatform.android) {
      throw UnsupportedError('Firebase is configured for Android only.');
    }
    return const FirebaseOptions(
      apiKey: 'AIzaSyAEABgB0oSZOM28HdAklCFuSY6y-9f3VyY',
      appId: '1:561265141199:android:246273acd8ab2ee6b21eba',
      messagingSenderId: '561265141199',
      projectId: 'tech-store-44284',
      storageBucket: 'tech-store-44284.firebasestorage.app',
    );
  }
}
