import 'dart:async';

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
import '../features/projects/data/recent_projects.dart';
import '../features/projects/ui/recent_projects_screen.dart';
import '../features/projects/ui/saved_projects_screen.dart';
import '../features/projects/data/saved_projects.dart';
import '../features/profile/ui/profile_edit_screen.dart';
import '../features/profile/data/profile_draft.dart';
import '../features/profile/data/profile_api_service.dart';
import '../features/home/data/project_api_service.dart';
import '../core/network/api_client.dart';
import '../features/application/data/application_api_service.dart';
import 'app_theme.dart';

class DevLinkApp extends StatefulWidget {
  const DevLinkApp({super.key, this.auth, this.authUnavailableMessage});

  final AuthService? auth;
  final String? authUnavailableMessage;

  @override
  State<DevLinkApp> createState() => _DevLinkAppState();
}

class _DevLinkAppState extends State<DevLinkApp> {
  final _navigatorKey = GlobalKey<NavigatorState>();
  StreamSubscription<UnauthorizedApiEvent>? _unauthorizedSubscription;
  StreamSubscription<User?>? _userSubscription;
  String? _expiredUserId;
  bool _handlingSessionExpiry = false;

  @override
  void initState() {
    super.initState();
    _unauthorizedSubscription = ApiClient.unauthorizedResponses.listen(
      _handleUnauthorized,
    );
    final auth = widget.auth;
    if (auth != null) {
      _userSubscription = auth.users.listen((user) {
        if (user != null && !_handlingSessionExpiry) {
          _expiredUserId = null;
        }
      });
    }
  }

  @override
  void dispose() {
    _unauthorizedSubscription?.cancel();
    _userSubscription?.cancel();
    super.dispose();
  }

  void _handleUnauthorized(UnauthorizedApiEvent event) {
    final auth = widget.auth;
    final user = auth?.currentUser;
    if (auth == null || user == null) return;
    if (event.userId != null && event.userId != user.uid) return;
    if (_handlingSessionExpiry || _expiredUserId == user.uid) return;

    _expiredUserId = user.uid;
    _handlingSessionExpiry = true;
    unawaited(_expireSession(auth, user.uid));
  }

  Future<void> _expireSession(AuthService auth, String userId) async {
    try {
      await auth.signOut();
    } catch (_) {
      // Always return to the login screen even if provider sign-out fails.
    }
    if (!mounted || _expiredUserId != userId) {
      _handlingSessionExpiry = false;
      return;
    }

    final navigator = _navigatorKey.currentState;
    if (navigator != null) {
      navigator.pushAndRemoveUntil<void>(
        MaterialPageRoute<void>(
          builder: (_) => LoginScreen(
            auth: auth,
            sessionExpiredMessage: '로그인 세션이 만료됐어요. 다시 로그인해 주세요.',
            onSessionResumed: () {
              _expiredUserId = null;
              _handlingSessionExpiry = false;
            },
          ),
        ),
        (_) => false,
      );
    }
    _handlingSessionExpiry = false;
  }

  @override
  Widget build(BuildContext context) {
    final service = widget.auth;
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
      navigatorKey: _navigatorKey,
      title: 'DevLink',
      debugShowCheckedModeBanner: false,
      theme: devLinkTheme,
      home: guarded(
        home,
        LoginScreen(authUnavailableMessage: widget.authUnavailableMessage),
      ),
      routes: {
        '/projects': (_) => guarded(home, const HomeScreen()),
        '/projects/saved': (_) => guarded(
          (user) => SavedProjectsScreen(
            key: ValueKey(user!.uid),
            store: SavedProjects.forUser(user.uid),
          ),
          const Scaffold(body: Center(child: Text('로그인 후 관심 프로젝트를 볼 수 있어요.'))),
        ),
        '/projects/detail': (_) => guarded(
          (user) => ProjectDetailScreen(
            key: ValueKey(user?.uid),
            loadProject: projectApi.fetchProject,
            onViewed: user == null
                ? null
                : (post) =>
                      RecentProjects(user.uid)
                          .record(RecentProject(post.id, post.title)),
          ),
          const ProjectDetailScreen(),
        ),
        '/projects/recent': (_) => guarded(
          (user) => RecentProjectsScreen(
            key: ValueKey(user!.uid),
            history: RecentProjects(user.uid),
          ),
          const Scaffold(body: Center(child: Text('로그인 후 조회 기록을 볼 수 있어요.'))),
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
