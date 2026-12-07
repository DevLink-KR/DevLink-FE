import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';

import 'app/app.dart';
import 'features/auth/data/auth_service.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  try {
    if (Firebase.apps.isEmpty) {
      await Firebase.initializeApp();
    }
  } catch (e) {
    debugPrint('Firebase initialization warning (using backend fallback): $e');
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
