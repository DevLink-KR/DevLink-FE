import 'package:devlink/core/models/backend_models.dart';
import 'package:devlink/app/app_theme.dart';
import 'package:devlink/features/home/data/project_model.dart';
import 'package:devlink/features/home/ui/widgets/project_card.dart';
import 'package:devlink/features/profile/data/profile_draft.dart';
import 'package:devlink/features/profile/ui/profile_edit_screen.dart';
import 'package:devlink/features/projects/ui/my_projects_screen.dart';
import 'package:devlink/features/projects/ui/project_create_screen.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

final project = ProjectPost(
  id: 'test',
  title: '테스트 모집 글',
  type: ProjectType.other,
  description: '테스트 소개',
  authorName: '테스트',
  createdAt: null,
  deadline: DateTime(2027, 12),
  location: '테스트 장소',
  roles: const [
    ProjectRole(
      backendRole: BackendRole.mobile,
      roleName: '앱 개발',
      requiredCount: 1,
    ),
  ],
  techStack: const [],
);

void main() {
  testWidgets('프로필은 관심 분야와 희망 역할 1개를 편집한다', (tester) async {
    await tester.pumpWidget(
      MaterialApp(
        theme: devLinkTheme,
        home: ProfileEditScreen(
          initialProfile: const ProfileDraft(
            interest: '앱 개발',
            desiredRole: BackendRole.mobile,
          ),
          loadSkills: () async => const [Skill(id: 1, name: 'Dart')],
        ),
      ),
    );
    await tester.pumpAndSettle();
    expect(find.text('앱 개발'), findsWidgets);
    await tester.ensureVisible(find.widgetWithText(FilterChip, '백엔드'));
    await tester.tap(find.widgetWithText(FilterChip, '백엔드'));
    await tester.pumpAndSettle();
    expect(
      tester
          .widget<FilterChip>(find.widgetWithText(FilterChip, '앱 개발'))
          .selected,
      false,
    );
    await tester.ensureVisible(find.text('변경 내용 저장'));
    await tester.tap(find.text('변경 내용 저장'));
    await tester.pumpAndSettle();
    expect(find.textContaining('프로필 저장 API가 아직'), findsOneWidget);
  });

  testWidgets('내 모집 글은 API 미연결을 빈 목록 성공으로 표시하지 않는다', (tester) async {
    await tester.pumpWidget(
      MaterialApp(theme: devLinkTheme, home: const MyProjectsScreen()),
    );
    await tester.pumpAndSettle();
    expect(find.text('내 모집 글 API 연결을 준비하고 있어요.'), findsOneWidget);
    expect(find.byType(ProjectCard), findsNothing);
  });

  testWidgets('마감 성공 후 모집 카드와 상태 필터를 함께 갱신한다', (tester) async {
    await tester.pumpWidget(
      MaterialApp(
        theme: devLinkTheme,
        home: MyProjectsScreen(
          loadProjects: () async => [project],
          onClose: (_) async {},
        ),
      ),
    );
    await tester.pumpAndSettle();
    await tester.ensureVisible(find.widgetWithText(OutlinedButton, '모집 마감'));
    await tester.tap(find.widgetWithText(OutlinedButton, '모집 마감'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('마감하기'));
    await tester.pumpAndSettle();
    expect(
      tester.widget<ProjectCard>(find.byType(ProjectCard)).post.isClosed,
      true,
    );
    await tester.ensureVisible(find.widgetWithText(ChoiceChip, '모집 중'));
    await tester.tap(find.widgetWithText(ChoiceChip, '모집 중'));
    await tester.pumpAndSettle();
    expect(find.byType(ProjectCard), findsNothing);
  });

  testWidgets('모집 글 수정은 기존 유형과 역할을 보존한다', (tester) async {
    await tester.pumpWidget(
      MaterialApp(
        theme: devLinkTheme,
        home: ProjectCreateScreen(
          initialProject: project,
          loadSkills: () async => [],
        ),
      ),
    );
    await tester.pumpAndSettle();
    expect(find.text('모집 글 수정'), findsOneWidget);
    expect(find.text('테스트 모집 글'), findsOneWidget);
    await tester.scrollUntilVisible(
      find.widgetWithText(FilterChip, '앱 개발'),
      150,
      scrollable: find.byType(Scrollable).first,
    );
    expect(
      tester
          .widget<FilterChip>(find.widgetWithText(FilterChip, '앱 개발'))
          .selected,
      true,
    );
    expect(tester.takeException(), isNull);
  });

  for (final profile in [true, false]) {
    testWidgets('320px 글자 확대에서도 남은 UI가 넘치지 않는다 $profile', (tester) async {
      tester.view.physicalSize = const Size(320, 700);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);
      await tester.pumpWidget(
        MaterialApp(
          theme: devLinkTheme,
          builder: (context, child) => MediaQuery(
            data: MediaQuery.of(context)
                .copyWith(textScaler: const TextScaler.linear(2)),
            child: child!,
          ),
          home: profile
              ? ProfileEditScreen(loadSkills: () async => [])
              : MyProjectsScreen(loadProjects: () async => [project]),
        ),
      );
      await tester.pumpAndSettle();
      expect(tester.takeException(), isNull);
      await tester.drag(find.byType(ListView), const Offset(0, -700));
      await tester.pumpAndSettle();
      expect(tester.takeException(), isNull);
    });
  }
}
