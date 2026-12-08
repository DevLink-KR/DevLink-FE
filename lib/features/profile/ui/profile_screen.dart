import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';

import '../../../app/app_theme.dart';
import '../../auth/data/auth_service.dart';
import 'change_password_screen.dart';
import '../data/profile_draft.dart';

class ProfileScreen extends StatelessWidget {
  const ProfileScreen({
    super.key,
    this.user,
    this.auth,
    this.onSignOut,
    this.profile,
  });
  final UserProfile? profile;
  final User? user;
  final AuthService? auth;
  final VoidCallback? onSignOut;

  @override
  Widget build(BuildContext context) {
    final name = profile?.name ?? user?.displayName?.trim();
    final displayName = name == null || name.isEmpty ? '이름 미등록' : name;
    final passwordAccount =
        user?.providerData.any(
          (provider) => provider.providerId == 'password',
        ) ??
        false;
    return ListView(
      padding: const EdgeInsets.fromLTRB(24, 22, 24, 32),
      children: [
        Row(
          crossAxisAlignment: CrossAxisAlignment.center,
          children: [
            ExcludeSemantics(
              child: CircleAvatar(
                radius: 30,
                backgroundColor: devLinkAccent.withAlpha(40),
                child: Text(
                  name == null || name.isEmpty ? '?' : name.characters.first,
                  style: const TextStyle(
                    fontFamily: 'NotoSansKR',
                    fontSize: 23,
                    fontWeight: FontWeight.w700,
                    color: devLinkInk,
                  ),
                ),
              ),
            ),
            const SizedBox(width: 13),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    displayName,
                    style: const TextStyle(
                      fontFamily: 'NotoSansKR',
                      fontSize: 23,
                      height: 1.4,
                      fontWeight: FontWeight.w700,
                      color: devLinkInk,
                    ),
                  ),
                  const SizedBox(height: 5),
                  Text(
                    profile?.email ?? user?.email ?? '로그인 정보가 없어요.',
                    style: const TextStyle(
                      fontSize: 13,
                      height: 1.5,
                      color: Color(0xFF646367),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
        const SizedBox(height: 16),
        Align(
          alignment: Alignment.centerLeft,
          child: OutlinedButton(
            onPressed: () async {
              await Navigator.of(context).pushNamed('/profile/edit');
              if (context.mounted && profile != null) {
                Navigator.of(context)
                    .pushNamedAndRemoveUntil('/projects', (_) => false);
              }
            },
            child: const Text('프로필 수정'),
          ),
        ),
        const SizedBox(height: 19),
        const Divider(height: 1, color: Color(0xFFE7E6E9)),
        const SizedBox(height: 19),
        const _SectionTitle('관심 분야'),
        const SizedBox(height: 6),
        Text(
          profile == null
              ? '프로필 정보를 불러오지 못했어요.'
              : profile!.profile.interest.isEmpty
              ? '등록한 관심 분야가 없어요.'
              : profile!.profile.interest,
          style: TextStyle(fontSize: 14, height: 1.6, color: Color(0xFF646367)),
        ),
        const SizedBox(height: 19),
        const _SectionTitle('관심 역할·기술'),
        const SizedBox(height: 8),
        Text(
          profile == null
              ? '등록된 역할·기술이 없어요.'
              : [
                  if (profile!.profile.desiredRole != null)
                    profile!.profile.desiredRole!.label,
                  ...profile!.profile.skills.map((skill) => skill.name),
                ].join(' · '),
          style: TextStyle(fontSize: 14, height: 1.6, color: Color(0xFF646367)),
        ),
        const SizedBox(height: 19),
        const Divider(height: 1, color: Color(0xFFE7E6E9)),
        const SizedBox(height: 19),
        const _SectionTitle('내 활동'),
        const SizedBox(height: 8),
        _ProfileMenu(
          title: '내 모집 글',
          subtitle: '모집 글 수정·마감, 받은 지원 확인',
          onTap: () => Navigator.of(context).pushNamed('/projects/mine'),
        ),
        const SizedBox(height: 8),
        _ProfileMenu(
          title: '보낸 지원 확인',
          onTap: () => Navigator.of(context).pushNamed('/applications'),
        ),
        const SizedBox(height: 19),
        const _SectionTitle('계정'),
        const SizedBox(height: 8),
        _ProfileMenu(
          title: '비밀번호 변경',
          subtitle: passwordAccount
              ? null
              : user == null
              ? '로그인 후 사용할 수 있어요.'
              : 'Google 계정에서 비밀번호를 관리해 주세요.',
          onTap: passwordAccount && auth != null
              ? () => Navigator.of(context).push(
                  MaterialPageRoute<void>(
                    builder: (_) => ChangePasswordScreen(auth: auth!),
                  ),
                )
              : null,
        ),
        const SizedBox(height: 8),
        Align(
          alignment: Alignment.centerLeft,
          child: TextButton(
            onPressed: onSignOut,
            style: TextButton.styleFrom(
              minimumSize: const Size(48, 48),
              foregroundColor: const Color(0xFF646367),
              padding: EdgeInsets.zero,
            ),
            child: Text(
              onSignOut == null && user != null ? '로그아웃 중' : '로그아웃',
              style: const TextStyle(fontSize: 14),
            ),
          ),
        ),
      ],
    );
  }
}

class _SectionTitle extends StatelessWidget {
  const _SectionTitle(this.text);
  final String text;
  @override
  Widget build(BuildContext context) => Text(
    text,
    style: const TextStyle(
      fontFamily: 'NotoSansKR',
      fontSize: 15,
      height: 1.5,
      fontWeight: FontWeight.w700,
      color: devLinkInk,
    ),
  );
}

class _ProfileMenu extends StatelessWidget {
  const _ProfileMenu({required this.title, this.subtitle, this.onTap});
  final String title;
  final String? subtitle;
  final VoidCallback? onTap;
  @override
  Widget build(BuildContext context) => Semantics(
    enabled: onTap != null,
    button: true,
    child: Material(
      color: Colors.white,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(12),
        side: const BorderSide(color: Color(0xFFE7E6E9)),
      ),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 15),
          child: Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      title,
                      style: const TextStyle(
                        fontFamily: 'NotoSansKR',
                        fontSize: 14,
                        height: 1.5,
                        fontWeight: FontWeight.w700,
                        color: devLinkInk,
                      ),
                    ),
                    if (subtitle != null) ...[
                      const SizedBox(height: 3),
                      Text(
                        subtitle!,
                        style: const TextStyle(
                          fontSize: 12,
                          height: 1.5,
                          color: Color(0xFF646367),
                        ),
                      ),
                    ],
                  ],
                ),
              ),
              const SizedBox(width: 12),
              SvgPicture.asset(
                'assets/profile/chevron.svg',
                width: 17,
                height: 17,
              ),
            ],
          ),
        ),
      ),
    ),
  );
}
