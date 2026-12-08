import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';

import '../features/application/applications_screen.dart';
import '../features/application/project_apply_screen.dart';
import '../features/auth/data/auth_service.dart';
import '../features/auth/ui/login_screen.dart';
import '../features/home/home_screen.dart';
import '../features/projects/ui/project_create_screen.dart';
import '../features/projects/ui/project_detail_screen.dart';
import 'app_theme.dart';

class DevLinkApp extends StatelessWidget {
  const DevLinkApp({super.key, this.auth, this.authUnavailableMessage});

  final AuthService? auth;
  final String? authUnavailableMessage;

  @override
  Widget build(BuildContext context) {
    final service = auth;

    Widget guarded(Widget Function(User?) builder, Widget preview) {
      if (service == null) return preview;
      return _AuthGate(auth: service, signedInBuilder: builder);
    }

    Widget home(User? user) => AccountHome(
      key: ValueKey((
        user?.uid,
        user?.displayName,
        AuthService.backendUserSession?['email'],
      )),
      user: user,
      auth: service!,
    );

    return MaterialApp(
      title: 'DevLink',
      debugShowCheckedModeBanner: false,
      theme: devLinkTheme,
      home: guarded(
        home,
        LoginScreen(authUnavailableMessage: authUnavailableMessage),
      ),
      routes: {
        '/projects': (_) => guarded(home, const HomeScreen()),
        '/projects/detail': (_) => guarded(
          (_) => const ProjectDetailScreen(),
          const ProjectDetailScreen(),
        ),
        '/projects/create': (_) => guarded(
          (_) => const ProjectCreateScreen(),
          const ProjectCreateScreen(),
        ),
        '/applications/new': (_) => guarded(
          (_) => const ProjectApplyScreen(),
          const ProjectApplyScreen(),
        ),
        '/applications/received': (_) => guarded(
          (_) => const ApplicationsScreen(initialReceived: true),
          const ApplicationsScreen(initialReceived: true),
        ),
        '/applications': (_) => guarded(
          (_) => const ApplicationsScreen(),
          const ApplicationsScreen(),
        ),
      },
    );
  }
}

class _AuthGate extends StatelessWidget {
  const _AuthGate({required this.auth, required this.signedInBuilder});

  final AuthService auth;
  final Widget Function(User?) signedInBuilder;

  @override
  Widget build(BuildContext context) {
    return StreamBuilder<User?>(
      stream: auth.users,
      initialData: auth.currentUser,
      builder: (context, snapshot) {
        if (snapshot.hasError) {
          return const Scaffold(
            body: Center(child: Text('로그인 상태를 확인하지 못했어요. 앱을 다시 열어 주세요.')),
          );
        }
        final user = snapshot.data;
        if (user == null) return LoginScreen(auth: auth);
        return signedInBuilder(user);
      },
    );
  }
}
