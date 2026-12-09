import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';

import 'app/app.dart';
import 'features/auth/data/auth_service.dart';
import 'firebase_options.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  try {
    if (Firebase.apps.isEmpty) {
      await Firebase.initializeApp(
        options: DefaultFirebaseOptions.currentPlatform,
      );
    }
  } catch (_) {
    runApp(
      const DevLinkApp(
        authUnavailableMessage: '인증 서비스를 시작하지 못했어요. 연결 상태를 확인하고 앱을 다시 실행해 주세요.',
      ),
    );
    return;
  }

  FirebaseAuth? authInstance;
  FirebaseFirestore? firestoreInstance;
  try {
    authInstance = FirebaseAuth.instance;
    firestoreInstance = FirebaseFirestore.instance;
  } catch (e) {
    debugPrint('Firebase instances unavailable: $e');
  }

  runApp(DevLinkApp(auth: AuthService(authInstance, firestoreInstance)));
}
