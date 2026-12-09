import 'package:devlink/features/projects/data/saved_projects.dart';
import 'package:flutter_test/flutter_test.dart';
// ignore: depend_on_referenced_packages
import 'package:shared_preferences_platform_interface/in_memory_shared_preferences_async.dart';
// ignore: depend_on_referenced_packages
import 'package:shared_preferences_platform_interface/shared_preferences_async_platform_interface.dart';

void main() {
  test('계정별로 저장하고 최신 순서와 저장 해제를 유지한다', () async {
    final previous = SharedPreferencesAsyncPlatform.instance;
    SharedPreferencesAsyncPlatform.instance =
        InMemorySharedPreferencesAsync.empty();
    addTearDown(() => SharedPreferencesAsyncPlatform.instance = previous);
    final first = SavedProjects.forUser('saved-test-first');
    final second = SavedProjects.forUser('saved-test-second');
    await first.toggle('1');
    await first.toggle('2');
    await second.load();
    expect(first.ids, ['2', '1']);
    expect(second.ids, isEmpty);
    await first.toggle('1');
    expect(first.ids, ['2']);
  });
}
