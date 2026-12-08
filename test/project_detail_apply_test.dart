import 'dart:async';

import 'package:devlink/app/app_theme.dart';
import 'package:devlink/core/network/api_client.dart';
import 'package:devlink/features/application/data/project_application.dart';
import 'package:devlink/features/application/project_apply_screen.dart';
import 'package:devlink/features/home/data/project_model.dart';
import 'package:devlink/features/projects/ui/project_detail_screen.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

const role = ProjectRole(
  id: 'position-1',
  roleName: '앱 개발',
  requiredCount: 2,
  currentCount: 1,
  description: '앱 화면 구현',
);
const filledRole = ProjectRole(
  id: 'position-2',
  roleName: '디자인',
  requiredCount: 1,
  currentCount: 1,
);
const project = ProjectPost(
  id: 'test-project',
  title: '테스트 프로젝트',
  type: ProjectType.course,
  description: '테스트 소개',
  authorName: '테스트 모집자',
  createdAt: null,
  deadline: null,
  location: '',
  roles: [role, filledRole],
  techStack: [],
);

void main() {
  testWidgets('상세에서 선택한 모집 역할을 지원 화면에 전달한다', (tester) async {
    await tester.pumpWidget(
      MaterialApp(
        theme: devLinkTheme,
        home: const ProjectDetailScreen(project: project),
        routes: {'/applications/new': (_) => const ProjectApplyScreen()},
      ),
    );
    await tester.ensureVisible(find.text('앱 개발'));
    await tester.tap(find.text('앱 개발'));
    await tester.tap(find.widgetWithText(FilledButton, '지원하기'));
    await tester.pumpAndSettle();
    expect(find.byType(ProjectApplyScreen), findsOneWidget);
    expect(
      tester
          .widget<ChoiceChip>(find.widgetWithText(ChoiceChip, '앱 개발'))
          .selected,
      true,
    );
    expect(
      tester
          .widget<ChoiceChip>(find.widgetWithText(ChoiceChip, '디자인 · 마감'))
          .onSelected,
      isNull,
    );
    expect(find.text('테스트 프로젝트'), findsOneWidget);
  });

  testWidgets('지원 메시지를 검증하고 API 미연결 시 입력을 유지한다', (tester) async {
    await tester.pumpWidget(
      MaterialApp(
        theme: devLinkTheme,
        home: const ProjectApplyScreen(
          arguments: ProjectApplicationArguments(
            project: project,
            initialRole: role,
          ),
        ),
      ),
    );
    await tester.ensureVisible(find.text('지원 보내기'));
    await tester.tap(find.text('지원 보내기'));
    await tester.pumpAndSettle();
    expect(find.text('지원 메시지를 입력해 주세요.'), findsOneWidget);
    await tester.enterText(find.byType(TextFormField), '테스트 지원 메시지');
    await tester.ensureVisible(find.text('지원 보내기'));
    await tester.tap(find.text('지원 보내기'));
    await tester.pumpAndSettle();
    expect(find.textContaining('지원 제출 API가 아직 연결되지'), findsOneWidget);
    expect(find.text('테스트 지원 메시지'), findsOneWidget);
    expect(find.text('지원서를 보냈어요.'), findsNothing);
  });

  testWidgets('지원 요청은 중복 제출하지 않고 실패하면 입력을 보존한다', (tester) async {
    var calls = 0;
    ApplicationDraft? received;
    final response = Completer<void>();
    await tester.pumpWidget(
      MaterialApp(
        theme: devLinkTheme,
        home: ProjectApplyScreen(
          arguments: const ProjectApplicationArguments(
            project: project,
            initialRole: role,
          ),
          onSubmit: (draft) {
            calls++;
            received = draft;
            return response.future;
          },
        ),
      ),
    );
    await tester.enterText(find.byType(TextFormField), '지원 이유');
    await tester.ensureVisible(find.text('지원 보내기'));
    await tester.tap(find.text('지원 보내기'));
    await tester.pump();
    expect(calls, 1);
    expect(received!.positionId, 'position-1');
    expect(
      tester
          .widget<FilledButton>(find.widgetWithText(FilledButton, '보내는 중'))
          .onPressed,
      isNull,
    );
    response.completeError(const ApiException('서버 오류'));
    await tester.pumpAndSettle();
    expect(find.text('서버 오류'), findsOneWidget);
    expect(find.text('지원 이유'), findsOneWidget);
  });

  testWidgets('프로젝트 인자 없이 직접 진입해도 오류 없이 안내한다', (tester) async {
    await tester.pumpWidget(
      MaterialApp(theme: devLinkTheme, home: const ProjectApplyScreen()),
    );
    expect(find.text('지원할 프로젝트를 다시 선택해 주세요.'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('마감된 프로젝트는 상세에서 지원할 수 없다', (tester) async {
    final closed = ProjectPost(
      id: 'closed',
      title: '마감 테스트',
      type: ProjectType.club,
      description: '',
      authorName: '',
      createdAt: null,
      deadline: DateTime(2020),
      location: '',
      roles: [role],
      techStack: [],
    );
    await tester.pumpWidget(
      MaterialApp(
        theme: devLinkTheme,
        home: ProjectDetailScreen(project: closed),
      ),
    );
    expect(
      tester
          .widget<FilledButton>(find.widgetWithText(FilledButton, '모집 마감'))
          .onPressed,
      isNull,
    );
  });

  for (final details in [true, false]) {
    testWidgets('상세·지원 320px 글자 확대와 키보드 대응 $details', (tester) async {
      tester.view.physicalSize = const Size(320, 568);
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
          home: details
              ? const ProjectDetailScreen(project: project)
              : const ProjectApplyScreen(
                  arguments: ProjectApplicationArguments(project: project),
                ),
        ),
      );
      await tester.pumpAndSettle();
      expect(tester.takeException(), isNull);
      if (!details) {
        tester.view.viewInsets = const FakeViewPadding(bottom: 220);
        addTearDown(tester.view.resetViewInsets);
        await tester.scrollUntilVisible(
          find.byType(TextFormField),
          200,
          scrollable: find.byType(Scrollable).first,
        );
        await tester.ensureVisible(find.byType(TextFormField));
      } else {
        await tester.drag(find.byType(ListView), const Offset(0, -600));
      }
      await tester.pumpAndSettle();
      expect(tester.takeException(), isNull);
    });
  }
}
