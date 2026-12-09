import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';

import '../../../app/app_theme.dart';
import '../../../app/selection_colors.dart';
import '../../../core/network/api_client.dart';
import '../../../core/widgets/load_state.dart';
import '../../application/data/project_application.dart';
import '../../home/data/project_model.dart';
import 'save_project_button.dart';

class ProjectDetailScreen extends StatefulWidget {
  const ProjectDetailScreen({
    super.key,
    this.project,
    this.loadProject,
    this.onViewed,
  });
  final ProjectPost? project;
  final Future<ProjectPost> Function(String)? loadProject;
  final Future<void> Function(ProjectPost)? onViewed;
  @override
  State<ProjectDetailScreen> createState() => _ProjectDetailScreenState();
}

class _ProjectDetailScreenState extends State<ProjectDetailScreen> {
  ProjectRole? _selectedRole;
  bool _submitted = false;
  bool _opening = false;

  ProjectPost? _post;
  String? _id;
  bool _loading = false;
  String? _error;
  bool _unavailable = false;
  int _request = 0;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final argument =
        widget.project ?? ModalRoute.of(context)?.settings.arguments;
    final id = switch (argument) {
      ProjectPost post => post.id,
      String id => id,
      _ => null,
    };
    if (id == _id) return;
    _id = id;
    _post = argument is ProjectPost ? argument : null;
    _selectedRole = null;
    _submitted = false;
    _error = null;
    _unavailable = false;
    _loading = false;
    _request++;
    _refresh();
  }

  Future<void> _refresh() async {
    final id = _id;
    final load = widget.loadProject;
    if (id == null || load == null || _loading) return;
    final request = ++_request;
    setState(() {
      _loading = true;
      _error = null;
      _unavailable = false;
    });
    try {
      final post = await load(id);
      if (!mounted || request != _request) return;
      final selectedId = _selectedRole?.id;
      setState(() {
        _post = post;
        _selectedRole = null;
        if (post.isOpen && selectedId != null) {
          for (final role in post.roles) {
            if (role.id == selectedId && role.hasAvailableSeat) {
              _selectedRole = role;
              break;
            }
          }
        }
      });
      try {
        await widget.onViewed?.call(post);
      } catch (_) {
        // Local history storage should not prevent viewing a project.
      }
    } catch (error) {
      if (!mounted || request != _request) return;
      setState(() {
        _unavailable =
            error is ApiException &&
            (error.statusCode == 404 ||
                error.statusCode == 403 ||
                error.statusCode == 410);
        _error = _unavailable
            ? '삭제되었거나 지금 접근할 수 없는 모집 글이에요.'
            : error is ApiException
            ? error.message
            : '모집 상태를 확인하지 못했어요.';
      });
    } finally {
      if (mounted && request == _request) setState(() => _loading = false);
    }
  }

  Future<void> _apply(ProjectPost post) async {
    if (_loading ||
        _error != null ||
        _opening ||
        _submitted ||
        !post.isOpen ||
        !post.roles.any((role) => role.hasAvailableSeat)) {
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
      if (!mounted) return;
      if (sent == true) setState(() => _submitted = true);
      await _refresh();
    } finally {
      if (mounted) setState(() => _opening = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final post = _post;
    final selection = SelectionColors.of(context);
    final canApply =
        !_loading &&
        _error == null &&
        post != null &&
        post.isOpen &&
        post.roles.any((role) => role.hasAvailableSeat);
    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        title: const Text('프로젝트 상세'),
        actions: [if (post != null) SaveProjectButton(id: post.id)],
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
                ? Padding(
                    padding: const EdgeInsets.all(24),
                    child: _loading
                        ? const LoadSkeleton()
                        : LoadNotice(
                            _error ?? '프로젝트를 다시 선택해 주세요.',
                            onAction: _unavailable
                                ? () => Navigator.of(context).pop(true)
                                : _error == null
                                ? null
                                : _refresh,
                            isError: _error != null,
                            label: _unavailable ? '조회 기록에서 삭제' : '다시 시도',
                          ),
                  )
                : ListView(
                    padding: const EdgeInsets.fromLTRB(24, 18, 24, 32),
                    children: [
                      if (_loading) const LinearProgressIndicator(),
                      if (_error != null)
                        LoadNotice(
                          '이전에 불러온 정보예요. ${_error!}',
                          onAction: _refresh,
                          isError: true,
                        ),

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
                      Row(
                        children: [
                          Icon(
                            Icons.person_outline,
                            size: 18,
                            color: Theme.of(context)
                                .colorScheme
                                .onSurfaceVariant,
                          ),
                          const SizedBox(width: 6),
                          Text(
                            '모집자',
                            style: Theme.of(context).textTheme.bodySmall,
                          ),
                          const SizedBox(width: 8),
                          Expanded(
                            child: Text(
                              post.authorName,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: Theme.of(context).textTheme.bodyMedium
                                  ?.copyWith(fontWeight: FontWeight.w600),
                            ),
                          ),
                        ],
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
                                              '${role.roleName} ${role.availabilityLabel}',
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
                              enabled: post.isOpen && role.hasAvailableSeat,
                              child: Material(
                                color: !post.isOpen || !role.hasAvailableSeat
                                    ? selection.disabledSurface
                                    : identical(role, _selectedRole)
                                    ? selection.selectedSurface
                                    : Colors.white,
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(10),
                                  side: BorderSide(
                                    color: identical(role, _selectedRole)
                                        ? selection.selectedBorder
                                        : const Color(0xFFE7E6E9),
                                  ),
                                ),
                                clipBehavior: Clip.antiAlias,
                                child: InkWell(
                                  overlayColor: selection.overlay,
                                  onTap: post.isOpen && role.hasAvailableSeat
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
                                              ? '${role.availabilityLabel} · 모집 마감'
                                              : role.availabilityLabel,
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
