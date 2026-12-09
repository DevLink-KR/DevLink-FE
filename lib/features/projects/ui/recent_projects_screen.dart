import 'package:flutter/material.dart';

import '../../../core/widgets/load_state.dart';
import '../data/recent_projects.dart';

class RecentProjectsScreen extends StatefulWidget {
  const RecentProjectsScreen({super.key, required this.history});
  final RecentProjects history;

  @override
  State<RecentProjectsScreen> createState() => _RecentProjectsScreenState();
}

class _RecentProjectsScreenState extends State<RecentProjectsScreen> {
  late Future<List<RecentProject>> _entries;
  bool _busy = false;

  @override
  void initState() {
    super.initState();
    _entries = widget.history.load();
  }

  void _reload() => setState(() => _entries = widget.history.load());

  Future<void> _change(Future<void> Function() action) async {
    if (_busy) return;
    setState(() => _busy = true);
    try {
      await action();
      if (mounted) _reload();
    } catch (_) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('조회 기록을 삭제하지 못했어요. 다시 시도해 주세요.')),
        );
      }
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  Future<void> _open(RecentProject entry) async {
    final unavailable = await Navigator.of(context)
        .pushNamed('/projects/detail', arguments: entry.id);
    if (!mounted) return;
    if (unavailable == true) {
      await _change(() => widget.history.remove(entry.id));
    } else {
      _reload();
    }
  }

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(title: const Text('최근 본 모집 글')),
    body: SafeArea(
      child: FutureBuilder<List<RecentProject>>(
        future: _entries,
        builder: (context, snapshot) {
          final entries = snapshot.data ?? const [];
          return ListView(
            padding: const EdgeInsets.all(24),
            children: [
              if (snapshot.connectionState == ConnectionState.waiting &&
                  entries.isEmpty)
                const LoadSkeleton()
              else if (snapshot.hasError)
                LoadNotice(
                  '조회 기록을 불러오지 못했어요.',
                  onAction: _reload,
                  isError: true,
                )
              else if (entries.isEmpty)
                const LoadNotice('최근 본 모집 글이 없어요.')
              else ...[
                Align(
                  alignment: Alignment.centerRight,
                  child: TextButton(
                    onPressed: _busy
                        ? null
                        : () => _change(widget.history.clear),
                    child: const Text('전체 기록 삭제'),
                  ),
                ),
                for (final entry in entries)
                  ListTile(
                    title: Text(entry.title),
                    onTap: _busy ? null : () => _open(entry),
                    trailing: IconButton(
                      tooltip: '${entry.title} 기록 삭제',
                      onPressed: _busy
                          ? null
                          : () =>
                                _change(() => widget.history.remove(entry.id)),
                      icon: const Icon(Icons.close),
                    ),
                  ),
              ],
            ],
          );
        },
      ),
    ),
  );
}
