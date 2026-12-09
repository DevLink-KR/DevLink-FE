import 'dart:convert';

import 'package:shared_preferences/shared_preferences.dart';

class RecentProject {
  const RecentProject(this.id, this.title);
  final String id;
  final String title;
}

class RecentProjects {
  RecentProjects(String uid, {SharedPreferencesAsync? preferences})
    : _key = 'recent_projects.$uid',
      _preferences = preferences ?? SharedPreferencesAsync();

  final String _key;
  final SharedPreferencesAsync _preferences;
  static final _pending = <String, Future<void>>{};

  Future<List<RecentProject>> _read() async {
    final values = await _preferences.getStringList(_key) ?? [];
    final entries = <RecentProject>[];
    for (final value in values) {
      try {
        final json = jsonDecode(value);
        if (json case {'id': final String id, 'title': final String title}) {
          entries.add(RecentProject(id, title));
        }
      } on FormatException {
        continue;
      }
    }
    return entries;
  }

  Future<List<RecentProject>> load() async {
    await _pending[_key];
    return _read();
  }

  Future<void> _update(Future<void> Function() update) async {
    final previous = _pending[_key] ?? Future<void>.value();
    final operation = previous.then((_) => update());
    // Keep the queue usable if writing one update fails.
    final settled = operation.then<void>(
      (_) {},
      onError: (Object _, StackTrace _) {},
    );
    _pending[_key] = settled;
    try {
      await operation;
    } finally {
      if (identical(_pending[_key], settled)) _pending.remove(_key);
    }
  }

  Future<void> _write(Iterable<RecentProject> entries) =>
      _preferences.setStringList(_key, [
        for (final entry in entries)
          jsonEncode({'id': entry.id, 'title': entry.title}),
      ]);

  Future<void> record(RecentProject entry) => _update(() async {
    final entries = await _read();
    await _write(
      [entry, ...entries.where((item) => item.id != entry.id)].take(10),
    );
  });

  Future<void> remove(String id) => _update(() async {
    final entries = await _read();
    await _write(entries.where((item) => item.id != id));
  });

  Future<void> clear() => _update(() => _preferences.remove(_key));
}
