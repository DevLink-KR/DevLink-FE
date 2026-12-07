import 'package:flutter/material.dart';

import '../features/application/applications_screen.dart';
import '../features/application/project_apply_screen.dart';
import '../features/auth/ui/login_screen.dart';
import '../features/home/home_screen.dart';
import '../features/projects/ui/project_create_screen.dart';
import '../features/projects/ui/project_detail_screen.dart';
import 'app_theme.dart';

class DevLinkApp extends StatelessWidget {
  const DevLinkApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'DevLink',
      debugShowCheckedModeBanner: false,
      theme: devLinkTheme,
      home: const LoginScreen(),
      routes: {
        '/projects': (_) => const HomeScreen(),
        '/projects/detail': (_) => const ProjectDetailScreen(),
        '/projects/create': (_) => const ProjectCreateScreen(),
        '/applications/new': (_) => const ProjectApplyScreen(),
        '/applications': (_) => const ApplicationsScreen(),
      },
    );
  }
}
