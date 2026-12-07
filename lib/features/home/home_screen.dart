import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';

import '../auth/data/auth_service.dart';
import '../auth/ui/auth_widgets.dart';

class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key, this.body, this.onSignOut});

  final Widget? body;
  final VoidCallback? onSignOut;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('교내 프로젝트'),
        actions: [
          if (onSignOut != null)
            TextButton(onPressed: onSignOut, child: const Text('로그아웃')),
        ],
      ),
      body: body,
    );
  }
}

class AccountHome extends StatefulWidget {
  const AccountHome({super.key, required this.user, required this.auth});

  final User user;
  final AuthService auth;

  @override
  State<AccountHome> createState() => _AccountHomeState();
}

class _AccountHomeState extends State<AccountHome> {
  late Future<String?> _profile = widget.auth.loadProfileName(widget.user);
  bool _signingOut = false;

  Future<void> _signOut() async {
    if (_signingOut) return;
    setState(() => _signingOut = true);
    try {
      await widget.auth.signOut();
    } on Exception catch (error) {
      if (mounted) showAuthMessage(context, authErrorMessage(error));
    } finally {
      if (mounted) setState(() => _signingOut = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return HomeScreen(
      onSignOut: _signingOut ? null : _signOut,
      body: FutureBuilder<String?>(
        future: _profile,
        builder: (context, snapshot) {
          if (snapshot.connectionState != ConnectionState.done) {
            return const Center(child: CircularProgressIndicator());
          }
          if (snapshot.hasError) {
            return Center(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const Text('프로필을 불러오지 못했어요.'),
                  TextButton(
                    onPressed: () => setState(() {
                      _profile = widget.auth.loadProfileName(widget.user);
                    }),
                    child: const Text('다시 시도'),
                  ),
                ],
              ),
            );
          }
          final name = snapshot.data;
          return Center(
            child: Text(name == null ? '반가워요!' : '${name}님, 반가워요!'),
          );
        },
      ),
    );
  }
}
