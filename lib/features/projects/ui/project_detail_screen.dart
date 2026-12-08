import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';

import '../../../app/app_theme.dart';
import '../../application/data/project_application.dart';
import '../../home/data/project_model.dart';

class ProjectDetailScreen extends StatefulWidget {
  const ProjectDetailScreen({super.key, this.project});
  final ProjectPost? project;
  @override
  State<ProjectDetailScreen> createState() => _ProjectDetailScreenState();
}

class _ProjectDetailScreenState extends State<ProjectDetailScreen> {
  ProjectRole? _selectedRole;
  bool _submitted = false;
  bool _opening = false;

  Future<void> _apply(ProjectPost post) async {
    if (_opening ||
        _submitted ||
        !post.isOpen ||
        !post.roles.any((role) => !role.isFilled)) {
      return;
    }
    setState(() => _opening = true);
    try {
      final sent = await Navigator.of(context).pushNamed(
        '/applications/new',
        arguments: ProjectApplicationArguments(
          project: post,
          initialRole: _selectedRole,
        ),
      );
      if (mounted && sent == true) setState(() => _submitted = true);
    } finally {
      if (mounted) setState(() => _opening = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final argument =
        widget.project ?? ModalRoute.of(context)?.settings.arguments;
    final post = argument is ProjectPost ? argument : null;
    final canApply =
        post != null && post.isOpen && post.roles.any((role) => !role.isFilled);
    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        title: const Text('프로젝트 상세'),
        centerTitle: true,
        scrolledUnderElevation: 0,
        surfaceTintColor: Colors.transparent,
        leading: IconButton(
          tooltip: '뒤로',
          onPressed: () => Navigator.of(context).maybePop(),
          icon: SvgPicture.asset(
            'assets/recruitment/back.svg',
            width: 22,
            height: 22,
          ),
        ),
      ),
      body: SafeArea(
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 720),
            child: post == null
                ? const Padding(
                    padding: EdgeInsets.all(24),
                    child: Center(child: Text('프로젝트를 다시 선택해 주세요.')),
                  )
                : ListView(
                    padding: const EdgeInsets.fromLTRB(24, 18, 24, 32),
                    children: [
                      Wrap(
                        spacing: 6,
                        runSpacing: 6,
                        children: [
                          _tag(post.type.label),
                          _tag(
                            post.isOpen ? '모집 중' : '모집 마감',
                            accent: post.isOpen,
                          ),
                        ],
                      ),
                      const SizedBox(height: 9),
                      Text(
                        post.title,
                        style: const TextStyle(
                          fontFamily: 'NotoSansKR',
                          fontSize: 27,
                          height: 1.4,
                          fontWeight: FontWeight.w700,
                          color: devLinkInk,
                        ),
                      ),
                      const SizedBox(height: 9),
                      Text(
                        post.authorName,
                        style: const TextStyle(
                          fontSize: 13,
                          height: 1.5,
                          color: Color(0xFF646367),
                        ),
                      ),
                      const SizedBox(height: 9),
                      Text(
                        post.description.isEmpty
                            ? '등록된 프로젝트 소개가 없어요.'
                            : post.description,
                        style: const TextStyle(
                          fontSize: 14,
                          height: 1.65,
                          color: Color(0xFF646367),
                        ),
                      ),
                      const SizedBox(height: 20),
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 13,
                          vertical: 12,
                        ),
                        decoration: BoxDecoration(
                          color: const Color(0xFFF6F5F7),
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: Column(
                          children: [
                            _info(
                              'calendar',
                              post.schedule?.trim().isNotEmpty == true
                                  ? post.schedule!
                                  : '활동 일정 미지정',
                            ),
                            const SizedBox(height: 9),
                            _info(
                              'pin',
                              post.location.isEmpty
                                  ? '활동 장소 미지정'
                                  : post.location,
                            ),
                            const SizedBox(height: 9),
                            _info(
                              'users',
                              post.roles.isEmpty
                                  ? '모집 역할 미등록'
                                  : post.roles
                                        .map(
                                          (role) =>
                                              '${role.roleName} ${role.countLabel}',
                                        )
                                        .join(' · '),
                            ),
                            const SizedBox(height: 9),
                            _info(
                              'calendar',
                              post.deadline == null
                                  ? '마감일 미지정'
                                  : '모집 마감 ${post.deadline!.year}.${post.deadline!.month.toString().padLeft(2, '0')}.${post.deadline!.day.toString().padLeft(2, '0')} · ${post.dDayText}',
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(height: 20),
                      const Text(
                        '모집 역할',
                        style: TextStyle(
                          fontFamily: 'NotoSansKR',
                          fontSize: 18,
                          height: 1.5,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                      const SizedBox(height: 9),
                      if (post.roles.isEmpty)
                        const Text(
                          '등록된 모집 역할이 없어요.',
                          style: TextStyle(
                            fontSize: 14,
                            height: 1.6,
                            color: Color(0xFF646367),
                          ),
                        )
                      else
                        for (final role in post.roles)
                          Padding(
                            padding: const EdgeInsets.only(bottom: 8),
                            child: Semantics(
                              selected: identical(role, _selectedRole),
                              button: true,
                              enabled: post.isOpen && !role.isFilled,
                              child: Material(
                                color: identical(role, _selectedRole)
                                    ? devLinkAccent.withAlpha(30)
                                    : Colors.white,
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(10),
                                  side: BorderSide(
                                    color: identical(role, _selectedRole)
                                        ? devLinkInk
                                        : const Color(0xFFE7E6E9),
                                  ),
                                ),
                                clipBehavior: Clip.antiAlias,
                                child: InkWell(
                                  onTap: post.isOpen && !role.isFilled
                                      ? () =>
                                            setState(() => _selectedRole = role)
                                      : null,
                                  child: Padding(
                                    padding: const EdgeInsets.symmetric(
                                      horizontal: 12,
                                      vertical: 12,
                                    ),
                                    child: Column(
                                      crossAxisAlignment:
                                          CrossAxisAlignment.start,
                                      children: [
                                        Text(
                                          role.roleName,
                                          style: const TextStyle(
                                            fontSize: 14,
                                            height: 1.5,
                                            fontWeight: FontWeight.w700,
                                          ),
                                        ),
                                        const SizedBox(height: 3),
                                        Text(
                                          role.isFilled
                                              ? '${role.countLabel} · 모집 마감'
                                              : role.countLabel,
                                          style: const TextStyle(
                                            fontSize: 13,
                                            height: 1.5,
                                            color: Color(0xFF646367),
                                          ),
                                        ),
                                        if (role.description
                                                ?.trim()
                                                .isNotEmpty ==
                                            true) ...[
                                          const SizedBox(height: 3),
                                          Text(
                                            role.description!,
                                            style: const TextStyle(
                                              fontSize: 13,
                                              height: 1.6,
                                              color: Color(0xFF646367),
                                            ),
                                          ),
                                        ],
                                      ],
                                    ),
                                  ),
                                ),
                              ),
                            ),
                          ),
                      if (post.techStack.isNotEmpty) ...[
                        const SizedBox(height: 12),
                        const Text(
                          '필요 기술',
                          style: TextStyle(
                            fontSize: 18,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                        const SizedBox(height: 9),
                        Wrap(
                          spacing: 7,
                          runSpacing: 7,
                          children: post.techStack.map(_tag).toList(),
                        ),
                      ],
                    ],
                  ),
          ),
        ),
      ),
      bottomNavigationBar: post == null
          ? null
          : SafeArea(
              top: false,
              child: Container(
                decoration: const BoxDecoration(
                  color: Colors.white,
                  border: Border(top: BorderSide(color: Color(0xFFE7E6E9))),
                ),
                child: Center(
                  heightFactor: 1,
                  child: ConstrainedBox(
                    constraints: const BoxConstraints(maxWidth: 720),
                    child: Padding(
                      padding: const EdgeInsets.fromLTRB(24, 13, 24, 20),
                      child: SizedBox(
                        width: double.infinity,
                        child: FilledButton(
                          onPressed: canApply && !_submitted && !_opening
                              ? () => _apply(post)
                              : null,
                          style: FilledButton.styleFrom(
                            minimumSize: const Size(0, 54),
                            padding: const EdgeInsets.symmetric(vertical: 15),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(14),
                            ),
                          ),
                          child: Text(
                            _submitted
                                ? '지원 완료'
                                : !post.isOpen
                                ? '모집 마감'
                                : post.roles.isEmpty
                                ? '모집 역할 미등록'
                                : !canApply
                                ? '모집 정원 마감'
                                : '지원하기',
                            style: const TextStyle(
                              fontSize: 16,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
              ),
            ),
    );
  }

  Widget _tag(String text, {bool accent = false}) => Container(
    padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 4),
    decoration: BoxDecoration(
      color: accent ? devLinkAccent.withAlpha(40) : const Color(0xFFF6F5F7),
      borderRadius: BorderRadius.circular(7),
    ),
    child: Text(
      text,
      style: const TextStyle(
        fontSize: 12,
        height: 1.5,
        color: Color(0xFF646367),
      ),
    ),
  );
  Widget _info(String icon, String text) => Row(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      Padding(
        padding: const EdgeInsets.only(top: 2),
        child: SvgPicture.asset(
          'assets/project/$icon.svg',
          width: 17,
          height: 17,
        ),
      ),
      const SizedBox(width: 9),
      Expanded(
        child: Text(
          text,
          style: const TextStyle(fontSize: 13, height: 1.6, color: devLinkInk),
        ),
      ),
    ],
  );
}
