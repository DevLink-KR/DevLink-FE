import 'package:flutter/material.dart';

import '../../../app/app_theme.dart';
import '../../../core/network/api_client.dart';
import '../../home/data/project_model.dart';
import '../../home/ui/widgets/project_card.dart';
import '../data/project_draft.dart';
import 'project_create_screen.dart';

class MyProjectsScreen extends StatefulWidget {
  const MyProjectsScreen({
    super.key,
    this.loadProjects,
    this.onClose,
    this.onUpdate,
  });
  final Future<List<ProjectPost>> Function()? loadProjects;
  final Future<void> Function(String projectId)? onClose;
  final Future<void> Function(String projectId, ProjectDraft draft)? onUpdate;
  @override
  State<MyProjectsScreen> createState() => _MyProjectsScreenState();
}

class _MyProjectsScreenState extends State<MyProjectsScreen> {
  bool _loading = false;
  String? _error;
  String _filter = '전체';
  List<ProjectPost> _projects = [];
  final Set<String> _closing = {};
  int _request = 0;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    final request = ++_request;
    setState(() {
      _loading = true;
      _error = null;
    });
    try {
      final load = widget.loadProjects;
      if (load == null) throw const ApiException('내 모집 글 API 연결을 준비하고 있어요.');
      final projects = await load();
      if (mounted && request == _request) setState(() => _projects = projects);
    } catch (error) {
      if (mounted && request == _request) {
        setState(
          () => _error = error is ApiException
              ? error.message
              : '내 모집 글을 불러오지 못했어요.',
        );
      }
    } finally {
      if (mounted && request == _request) setState(() => _loading = false);
    }
  }

  Future<void> _close(ProjectPost post) async {
    if (_closing.contains(post.id)) return;
    final close = widget.onClose;
    if (close == null) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(const SnackBar(content: Text('모집 마감 API가 아직 연결되지 않았어요.')));
      return;
    }
    final confirm = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('모집을 마감할까요?'),
        content: Text(post.title),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('취소'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(context, true),
            child: const Text('마감하기'),
          ),
        ],
      ),
    );
    if (!mounted || confirm != true || _closing.contains(post.id)) return;
    setState(() => _closing.add(post.id));
    try {
      await close(post.id);
      if (mounted) {
        setState(
          () => _projects = _projects
              .map(
                (value) => value.id == post.id
                    ? value.copyWith(isClosed: true)
                    : value,
              )
              .toList(),
        );
      }
    } catch (error) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              error is ApiException ? error.message : '모집을 마감하지 못했어요.',
            ),
          ),
        );
      }
    } finally {
      if (mounted) setState(() => _closing.remove(post.id));
    }
  }

  Future<void> _edit(ProjectPost post) async {
    final updated = await Navigator.of(context).push<bool>(
      MaterialPageRoute(
        builder: (_) => ProjectCreateScreen(
          initialProject: post,
          onSubmit: widget.onUpdate == null
              ? null
              : (draft) => widget.onUpdate!(post.id, draft),
        ),
      ),
    );
    if (mounted && updated == true) _load();
  }

  @override
  Widget build(BuildContext context) {
    final projects = _projects.where((post) {
      final open = post.isOpen;
      return _filter == '전체' || (_filter == '모집 중' ? open : !open);
    }).toList();
    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        title: const Text('내 모집 글'),
        centerTitle: true,
        surfaceTintColor: Colors.transparent,
        scrolledUnderElevation: 0,
      ),
      body: SafeArea(
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 720),
            child: RefreshIndicator(
              onRefresh: _load,
              child: ListView(
                padding: const EdgeInsets.all(24),
                physics: const AlwaysScrollableScrollPhysics(),
                children: [
                  const Text(
                    '내가 모으는 팀원',
                    style: TextStyle(
                      fontFamily: 'NotoSansKR',
                      fontSize: 25,
                      height: 1.4,
                      fontWeight: FontWeight.w700,
                      color: devLinkInk,
                    ),
                  ),
                  const SizedBox(height: 16),
                  Wrap(
                    spacing: 8,
                    runSpacing: 8,
                    children: [
                      for (final filter in ['전체', '모집 중', '마감'])
                        ChoiceChip(
                          label: Text(filter),
                          selected: _filter == filter,
                          selectedColor: devLinkAccent.withAlpha(45),
                          onSelected: (_) => setState(() => _filter = filter),
                        ),
                    ],
                  ),
                  const SizedBox(height: 20),
                  if (_loading)
                    const Padding(
                      padding: EdgeInsets.all(32),
                      child: Center(child: CircularProgressIndicator()),
                    )
                  else if (_error != null)
                    Padding(
                      padding: const EdgeInsets.symmetric(vertical: 32),
                      child: Column(
                        children: [
                          Text(
                            _error!,
                            textAlign: TextAlign.center,
                            style: const TextStyle(
                              fontSize: 14,
                              height: 1.6,
                              color: Color(0xFF646367),
                            ),
                          ),
                          if (widget.loadProjects != null) ...[
                            const SizedBox(height: 16),
                            OutlinedButton(
                              onPressed: _load,
                              child: const Text('다시 시도'),
                            ),
                          ],
                        ],
                      ),
                    )
                  else if (projects.isEmpty)
                    Padding(
                      padding: const EdgeInsets.symmetric(vertical: 32),
                      child: Text(
                        _projects.isEmpty
                            ? '아직 작성한 모집 글이 없어요.'
                            : '해당 상태의 모집 글이 없어요.',
                        textAlign: TextAlign.center,
                        style: const TextStyle(
                          fontSize: 14,
                          height: 1.6,
                          color: Color(0xFF646367),
                        ),
                      ),
                    )
                  else
                    for (final post in projects) ...[
                      ProjectCard(
                        post: post,
                        onTap: () =>
                            Navigator.of(context)
                                .pushNamed('/projects/detail', arguments: post),
                      ),
                      if (post.isClosed)
                        const Padding(
                          padding: EdgeInsets.only(bottom: 8),
                          child: Text(
                            '모집 마감 완료',
                            style: TextStyle(fontSize: 13),
                          ),
                        ),
                      Wrap(
                        spacing: 8,
                        runSpacing: 8,
                        children: [
                          OutlinedButton(
                            onPressed: () => Navigator.of(context).pushNamed(
                              '/applications/received',
                              arguments: post.id,
                            ),
                            child: const Text('받은 지원'),
                          ),
                          OutlinedButton(
                            onPressed: _closing.contains(post.id)
                                ? null
                                : () => _edit(post),
                            child: const Text('수정'),
                          ),
                          OutlinedButton(
                            onPressed:
                                !post.isOpen || _closing.contains(post.id)
                                ? null
                                : () => _close(post),
                            child: Text(
                              _closing.contains(post.id) ? '마감 중' : '모집 마감',
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 24),
                    ],
                  const SizedBox(height: 12),
                  OutlinedButton.icon(
                    onPressed: () async {
                      await Navigator.of(context).pushNamed('/projects/create');
                      if (mounted && widget.loadProjects != null) _load();
                    },
                    icon: const Icon(Icons.add),
                    label: const Text('모집 글 작성'),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
