import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';

import '../data/saved_projects.dart';

class SaveProjectButton extends StatefulWidget {
  const SaveProjectButton({super.key, required this.id});
  final String id;
  @override
  State<SaveProjectButton> createState() => _SaveProjectButtonState();
}

class _SaveProjectButtonState extends State<SaveProjectButton> {
  SavedProjects? store;
  @override
  void initState() {
    super.initState();
    try {
      final uid = FirebaseAuth.instance.currentUser?.uid;
      if (uid != null) {
        store = SavedProjects.forUser(uid);
        store!.load().catchError((Object _) {});
      }
    } catch (_) {}
  }

  @override
  Widget build(BuildContext context) {
    final saved = store;
    if (saved == null) return const SizedBox.shrink();
    return ListenableBuilder(
      listenable: saved,
      builder: (context, _) => IconButton(
        tooltip: saved.contains(widget.id) ? '관심 프로젝트 해제' : '관심 프로젝트 저장',
        icon: Icon(
          saved.contains(widget.id) ? Icons.bookmark : Icons.bookmark_border,
        ),
        color: Theme.of(context).colorScheme.primary,
        onPressed: saved.busy
            ? null
            : () async {
                try {
                  final added = await saved.toggle(widget.id);
                  if (context.mounted) {
                    ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(
                        content: Text(
                          added ? '관심 프로젝트에 저장했어요.' : '관심 프로젝트에서 해제했어요.',
                        ),
                      ),
                    );
                  }
                } catch (_) {
                  if (context.mounted) {
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(content: Text('저장하지 못했어요. 다시 시도해 주세요.')),
                    );
                  }
                }
              },
      ),
    );
  }
}
