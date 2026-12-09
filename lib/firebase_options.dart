import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/foundation.dart';

class DefaultFirebaseOptions {
  static FirebaseOptions get currentPlatform {
    if (kIsWeb) {
      throw UnsupportedError(
        'DevLink Firebase options are configured for Android and iOS.',
      );
    }
    switch (defaultTargetPlatform) {
      case TargetPlatform.android:
        return android;
      case TargetPlatform.iOS:
        return ios;
      default:
        throw UnsupportedError(
          'DevLink Firebase options are configured for Android and iOS.',
        );
    }
  }

  static const FirebaseOptions android = FirebaseOptions(
    apiKey: 'AIzaSyBCU5gu2wG4LJB-Ka4AotyNPuseMsOHwUo',
    appId: '1:756472307892:android:4dd62202bfc9453183f7e1',
    messagingSenderId: '756472307892',
    projectId: 'devlink-kr',
    storageBucket: 'devlink-kr.firebasestorage.app',
  );

  static const FirebaseOptions ios = FirebaseOptions(
    apiKey: 'AIzaSyDdy_JnamYmoaRajZzSHNaHKqay5WrKqSA',
    appId: '1:756472307892:ios:bc4d6d81d65ca2f983f7e1',
    messagingSenderId: '756472307892',
    projectId: 'devlink-kr',
    storageBucket: 'devlink-kr.firebasestorage.app',
    iosClientId: '756472307892-11msqo3esm7i7amt3vhqeoqj4r3u01vk.apps.googleusercontent.com',
    iosBundleId: 'com.example.devlink',
  );
}
