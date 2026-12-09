import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';

class SavedProjects extends ChangeNotifier {
  SavedProjects._(this.uid);
  static final _instances = <String, SavedProjects>{};
  static SavedProjects forUser(String uid) =>
      _instances.putIfAbsent(uid, () => SavedProjects._(uid));

  final String uid;
  final _preferences = SharedPreferencesAsync();
  List<String> _ids = [];
  bool _loaded = false;
  Future<void>? _loading;
  bool busy = false;
  List<String> get ids => List.unmodifiable(_ids);
  bool contains(String id) => _ids.contains(id);

  Future<void> load() => _loading ??= _load();
  Future<void> _load() async {
    try {
      _ids = await _preferences.getStringList('saved_projects.$uid') ?? [];
      _ids = _ids.toSet().toList();
      _loaded = true;
      notifyListeners();
    } catch (_) {
      _loading = null;
      rethrow;
    }
  }

  Future<bool> toggle(String id) async {
    if (busy) return contains(id);
    busy = true;
    notifyListeners();
    try {
      if (!_loaded) await load();
      final added = !contains(id);
      final next = [if (added) id, ..._ids.where((entry) => entry != id)];
      await _preferences.setStringList('saved_projects.$uid', next);
      _ids = next;
      notifyListeners();
      return added;
    } finally {
      busy = false;
      notifyListeners();
    }
  }
}
