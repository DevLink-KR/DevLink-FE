import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';

import '../features/application/applications_screen.dart';
import '../features/application/project_apply_screen.dart';
import '../features/auth/data/auth_service.dart';
import '../features/auth/ui/login_screen.dart';
import '../features/home/home_screen.dart';
import '../features/projects/ui/project_create_screen.dart';
import '../features/projects/ui/project_detail_screen.dart';
import '../features/projects/ui/my_projects_screen.dart';
import '../features/profile/ui/profile_edit_screen.dart';
import '../features/profile/data/profile_draft.dart';
import '../features/profile/data/profile_api_service.dart';
import '../features/home/data/project_api_service.dart';
import '../core/network/api_client.dart';
import '../features/application/data/application_api_service.dart';
import 'app_theme.dart';

class DevLinkApp extends StatelessWidget {
  const DevLinkApp({super.key, this.auth, this.authUnavailableMessage});

  final AuthService? auth;
  final String? authUnavailableMessage;

  @override
  Widget build(BuildContext context) {
    final service = auth;
    final projectApi = ProjectApiService();
    final applicationApi = ApplicationApiService();

    Widget guarded(Widget Function(User?) builder, Widget preview) {
      if (service == null) return preview;
      return _AuthGate(auth: service, signedInBuilder: builder);
    }

    Widget home(User? user) => AccountHome(
      key: ValueKey((user?.uid, user?.displayName)),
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
        '/profile/edit': (_) =>
            guarded((_) => const _ProfileEditor(), const ProfileEditScreen()),
        '/projects/mine': (_) => guarded(
          (_) => MyProjectsScreen(
            loadProjects: projectApi.fetchMine,
            onUpdate: projectApi.update,
            onClose: projectApi.close,
          ),
          const MyProjectsScreen(),
        ),
        '/projects/create': (_) => guarded(
          (_) => ProjectCreateScreen(onSubmit: ProjectApiService().create),
          const ProjectCreateScreen(),
        ),
        '/applications/new': (_) => guarded(
          (_) => ProjectApplyScreen(
            onSubmit: (draft) async {
              await ApiClient().post(
                '/api/projects/${draft.projectId}/applications',
                draft.toJson(),
              );
            },
          ),
          const ProjectApplyScreen(),
        ),
        '/applications/received': (context) => guarded(
          (_) => ApplicationsScreen(
            initialReceived: true,
            loadApplications: (received) => applicationApi.load(
              received,
              projectId: ModalRoute.of(context)?.settings.arguments as String?,
            ),
            onDecision: applicationApi.decide,
          ),
          const ApplicationsScreen(initialReceived: true),
        ),
        '/applications': (_) => guarded(
          (_) => ApplicationsScreen(
            loadApplications: applicationApi.load,
            onDecision: applicationApi.decide,
          ),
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

class _ProfileEditor extends StatefulWidget {
  const _ProfileEditor();
  @override
  State<_ProfileEditor> createState() => _ProfileEditorState();
}

class _ProfileEditorState extends State<_ProfileEditor> {
  final _api = ProfileApiService();
  late Future<UserProfile> _profile;
  @override
  void initState() {
    super.initState();
    _profile = _api.fetch();
  }

  @override
  Widget build(BuildContext context) => FutureBuilder<UserProfile>(
    future: _profile,
    builder: (context, snapshot) {
      if (snapshot.hasData) {
        return ProfileEditScreen(
          initialProfile: snapshot.data!.profile,
          onSave: (draft) async {
            await _api.update(draft);
          },
        );
      }
      return Scaffold(
        appBar: AppBar(title: const Text('프로필 수정')),
        body: Center(
          child: snapshot.hasError
              ? Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const Text('프로필을 불러오지 못했어요.'),
                    TextButton(
                      onPressed: () => setState(() => _profile = _api.fetch()),
                      child: const Text('다시 시도'),
                    ),
                  ],
                )
              : const CircularProgressIndicator(),
        ),
      );
    },
  );
}
