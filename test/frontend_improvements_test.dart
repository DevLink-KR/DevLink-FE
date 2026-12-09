import 'dart:async';

import 'package:devlink/core/models/backend_models.dart';
import 'package:devlink/core/network/api_client.dart';
import 'package:devlink/features/home/home_screen.dart';
import 'package:devlink/features/home/matching_screen.dart';
import 'package:devlink/features/profile/data/profile_draft.dart';
import 'package:devlink/features/projects/data/recent_projects.dart';
import 'package:devlink/features/projects/ui/project_detail_screen.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
// Use the plugin's in-memory platform only in tests.
// ignore: depend_on_referenced_packages
import 'package:shared_preferences_platform_interface/in_memory_shared_preferences_async.dart';
// ignore: depend_on_referenced_packages
import 'package:shared_preferences_platform_interface/shared_preferences_async_platform_interface.dart';

import 'project_detail_apply_test.dart' show project;
import 'project_fixtures.dart';

void main() {
  testWidgets('상세는 이전 정보를 유지하고 실패 후 새 모집 상태를 적용한다', (tester) async {
    final first = Completer<Never>();
    var calls = 0;
    await tester.pumpWidget(
      MaterialApp(
        home: ProjectDetailScreen(
          project: project,
          loadProject: (_) async {
            calls++;
            if (calls == 1) return first.future;
            return project.copyWith(isClosed: true);
          },
        ),
      ),
    );
    expect(find.text(project.title), findsOneWidget);
    expect(
      tester.widget<FilledButton>(find.byType(FilledButton)).onPressed,
      isNull,
    );
    expect(calls, 1);
    first.completeError(const ApiException('연결 실패'));
    await tester.pumpAndSettle();
    expect(find.textContaining('이전에 불러온 정보'), findsOneWidget);
    await tester.tap(find.text('다시 시도'));
    await tester.pumpAndSettle();
    expect(calls, 2);
    expect(find.text('모집 마감'), findsWidgets);
    expect(
      tester.widget<FilledButton>(find.byType(FilledButton)).onPressed,
      isNull,
    );
  });

  testWidgets('지원 화면에서 취소해도 상세를 다시 조회한다', (tester) async {
    var calls = 0;
    await tester.pumpWidget(
      MaterialApp(
        home: ProjectDetailScreen(
          project: project,
          loadProject: (_) async {
            calls++;
            return calls == 1 ? project : project.copyWith(isClosed: true);
          },
        ),
        routes: {
          '/applications/new': (context) => Scaffold(
            body: TextButton(
              onPressed: () => Navigator.pop(context),
              child: const Text('취소'),
            ),
          ),
        },
      ),
    );
    await tester.pumpAndSettle();
    await tester.tap(find.widgetWithText(FilledButton, '지원하기'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('취소'));
    await tester.pumpAndSettle();
    expect(calls, 2);
    expect(
      tester.widget<FilledButton>(find.byType(FilledButton)).onPressed,
      isNull,
    );
  });

  testWidgets('빈 매칭은 프로필로 안내하고 수정 뒤 다시 조회한다', (tester) async {
    var requests = 0;
    var explored = false;
    var updated = false;
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: MatchingScreen(
            loadRecommendations: () async {
              requests++;
              return [];
            },
            loadProfile: () async => UserProfile(
              id: 1,
              username: 'user',
              name: 'User',
              email: 'test@example.com',
              profile: updated
                  ? ProfileDraft(
                      desiredRole: BackendRole.frontend,
                      skills: [Skill(id: 1, name: 'Flutter')],
                    )
                  : const ProfileDraft(),
            ),
            onExplore: () => explored = true,
          ),
        ),
        routes: {
          '/profile/edit': (context) => Scaffold(
            body: TextButton(
              onPressed: () {
                updated = true;
                Navigator.pop(context, true);
              },
              child: const Text('저장'),
            ),
          ),
        },
      ),
    );
    await tester.pumpAndSettle();
    await tester.tap(find.text('희망 역할과 기술 설정'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('저장'));
    await tester.pumpAndSettle();
    expect(requests, 2);
    await tester.tap(find.text('모집 글 둘러보기'));
    expect(explored, isTrue);
  });

  testWidgets('지원 가능한 글 필터는 마감 글을 숨기고 결과 수를 표시한다', (tester) async {
    await tester.pumpWidget(
      MaterialApp(home: HomeScreen(loadProjects: () async => mockProjectPosts)),
    );
    await tester.pumpAndSettle();
    await tester.tap(find.text('모집 글 둘러보기').first);
    await tester.pumpAndSettle();
    final filter = find.text('지원 가능한 글만 보기');
    await tester.ensureVisible(filter);
    await tester.tap(filter);
    await tester.pumpAndSettle();
    expect(find.text('검색 결과 3개'), findsOneWidget);
    expect(find.text(mockProjectPosts.last.title), findsNothing);
  });

  test('조회 기록의 최대 개수, 중복 이동, 저장소 재사용과 계정 격리', () async {
    final previous = SharedPreferencesAsyncPlatform.instance;
    SharedPreferencesAsyncPlatform.instance =
        InMemorySharedPreferencesAsync.empty();
    addTearDown(() => SharedPreferencesAsyncPlatform.instance = previous);
    final user = RecentProjects('user-a');
    final other = RecentProjects('user-b');
    await Future.wait([
      for (var id = 0; id < 12; id++)
        user.record(RecentProject('$id', '글 $id')),
    ]);
    await user.record(const RecentProject('5', '바뀐 제목'));
    final restarted = RecentProjects('user-a');
    final results = await restarted.load();
    expect(results.length, 10);
    expect(results.first.id, '5');
    expect(results.first.title, '바뀐 제목');
    expect(results.where((entry) => entry.id == '5'), hasLength(1));
    expect(await other.load(), isEmpty);
    await restarted.remove('5');
    expect((await user.load()).any((entry) => entry.id == '5'), isFalse);
    await other.record(const RecentProject('3', '다른 계정 기록'));
    await user.clear();
    expect(await restarted.load(), isEmpty);
    expect(await other.load(), hasLength(1));
  });
}
