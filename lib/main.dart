import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import 'app/app.dart';
import 'features/auth/data/auth_service.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  if (kIsWeb || defaultTargetPlatform != TargetPlatform.android) {
    runApp(const DevLinkApp());
    return;
  }

  try {
    await Firebase.initializeApp();
    runApp(
      DevLinkApp(
        auth: AuthService(FirebaseAuth.instance, FirebaseFirestore.instance),
      ),
    );
  } on FirebaseException {
    _showSetupError();
  } on PlatformException {
    _showSetupError();
  }
}

void _showSetupError() {
  runApp(
    const DevLinkApp(
      authUnavailableMessage: 'Firebase 연결을 시작하지 못했어요. 앱을 다시 열어 주세요.',
    ),
  );
}
