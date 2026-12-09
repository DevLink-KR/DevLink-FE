import 'package:flutter/material.dart';

import '../../../core/network/api_client.dart';

import '../../../core/widgets/load_state.dart';
import '../../home/data/project_api_service.dart';
import '../../home/data/project_model.dart';
import '../../home/ui/widgets/project_card.dart';
import '../data/saved_projects.dart';

class SavedProjectsScreen extends StatefulWidget {
  const SavedProjectsScreen({super.key, required this.store});
  final SavedProjects store;
  @override
  State<SavedProjectsScreen> createState() => _SavedProjectsScreenState();
}

class _SavedProjectsScreenState extends State<SavedProjectsScreen> {
  late Future<List<ProjectPost>> _projects;
  @override
  void initState() {
    super.initState();
    _reload();
  }

  void _reload() {
    setState(() => _projects = _fetch());
  }

  Future<List<ProjectPost>> _fetch() async {
    await widget.store.load();
    final ids = widget.store.ids;
    if (ids.isEmpty) return [];
    final api = ProjectApiService();
    final projects = await api.fetchProjects();
    final existing = projects.map((post) => post.id).toSet();
    final missing = ids.where((id) => !existing.contains(id));
    final details = await Future.wait(
      missing.map((id) async {
        try {
          return await api.fetchProject(id);
        } on ApiException catch (error) {
          if (error.statusCode == 403 || error.statusCode == 404) return null;
          rethrow;
        }
      }),
    );
    return [...projects, ...details.whereType<ProjectPost>()];
  }

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(title: const Text('관심 프로젝트')),
    body: SafeArea(
      child: FutureBuilder<List<ProjectPost>>(
        future: _projects,
        builder: (context, snapshot) => ListenableBuilder(
          listenable: widget.store,
          builder: (context, _) {
            if (snapshot.connectionState == ConnectionState.waiting &&
                !snapshot.hasData) {
              return const Padding(
                padding: EdgeInsets.all(24),
                child: LoadSkeleton(),
              );
            }
            if (snapshot.hasError) {
              return Padding(
                padding: const EdgeInsets.all(24),
                child: LoadNotice(
                  '관심 프로젝트를 불러오지 못했어요.',
                  onAction: _reload,
                  isError: true,
                ),
              );
            }
            final posts = {
              for (final post in snapshot.data ?? <ProjectPost>[])
                post.id: post,
            };
            final ids = widget.store.ids;
            return RefreshIndicator(
              onRefresh: () async {
                _reload();
                await _projects;
              },
              child: ListView(
                physics: const AlwaysScrollableScrollPhysics(),
                padding: const EdgeInsets.all(24),
                children: [
                  Text(
                    '관심 프로젝트는 이 기기에만 저장돼요.',
                    style: Theme.of(context).textTheme.bodySmall,
                  ),
                  const SizedBox(height: 16),
                  if (ids.isEmpty) const LoadNotice('저장한 관심 프로젝트가 없어요.'),
                  for (final id in ids)
                    if (posts[id] case final post?)
                      ProjectCard(
                        post: post,
                        onTap: () =>
                            Navigator.of(context)
                                .pushNamed('/projects/detail', arguments: post),
                      )
                    else
                      ListTile(
                        title: const Text('프로젝트를 확인할 수 없어요.'),
                        subtitle: const Text('삭제되었거나 목록에서 접근할 수 없어요.'),
                        trailing: IconButton(
                          tooltip: '저장 해제',
                          icon: const Icon(Icons.bookmark_remove_outlined),
                          onPressed: () async {
                            try {
                              await widget.store.toggle(id);
                            } catch (_) {
                              if (context.mounted) {
                                ScaffoldMessenger.of(context).showSnackBar(
                                  const SnackBar(
                                    content: Text('저장 해제에 실패했어요.'),
                                  ),
                                );
                              }
                            }
                          },
                        ),
                      ),
                ],
              ),
            );
          },
        ),
      ),
    ),
  );
}
