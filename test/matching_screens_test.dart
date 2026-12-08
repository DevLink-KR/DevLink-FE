import 'dart:async';

import 'package:devlink/app/app_theme.dart';
import 'package:devlink/core/network/api_client.dart';
import 'package:devlink/features/application/applications_screen.dart';
import 'package:devlink/features/application/data/application_item.dart';
import 'package:devlink/features/projects/ui/project_create_screen.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

const application = ApplicationItem(
  id: 'test',
  projectTitle: '테스트 프로젝트',
  role: '테스트 개발 역할',
  applicantName: '테스트 지원자',
  message: '테스트 지원 메시지',
  status: ApplicationStatus.pending,
);

void main() {
  testWidgets('보낸 지원과 받은 지원을 전환하고 API 미연결을 표시한다', (tester) async {
    await tester.pumpWidget(
      MaterialApp(theme: devLinkTheme, home: const ApplicationsScreen()),
    );
    await tester.pumpAndSettle();
    expect(find.text('지원 내역 API 연결을 준비하고 있어요.'), findsOneWidget);
    await tester.tap(find.text('받은 지원'));
    await tester.pumpAndSettle();
    expect(find.text('지원 내역 API 연결을 준비하고 있어요.'), findsOneWidget);
    expect(find.text('테스트 지원자'), findsNothing);
  });

  testWidgets('지원함 전환 후 오래된 요청 결과를 덮어쓰지 않는다', (tester) async {
    final sent = Completer<List<ApplicationItem>>();
    final received = Completer<List<ApplicationItem>>();
    await tester.pumpWidget(
      MaterialApp(
        theme: devLinkTheme,
        home: ApplicationsScreen(
          loadApplications: (isReceived) =>
              isReceived ? received.future : sent.future,
        ),
      ),
    );
    await tester.tap(find.text('받은 지원'));
    received.complete([application]);
    await tester.pumpAndSettle();
    sent.complete([]);
    await tester.pumpAndSettle();
    expect(find.text('테스트 지원자'), findsOneWidget);
    expect(find.text('아직 받은 지원이 없어요.'), findsNothing);
  });

  testWidgets('수락 실패 시 검토 중을 유지하고 성공하면 수락됨으로 변경한다', (tester) async {
    var attempts = 0;
    await tester.pumpWidget(
      MaterialApp(
        theme: devLinkTheme,
        home: ApplicationsScreen(
          initialReceived: true,
          loadApplications: (_) async => [application],
          onDecision: (id, status) async {
            attempts++;
            if (attempts == 1) throw const ApiException('수락 실패');
          },
        ),
      ),
    );
    await tester.pumpAndSettle();
    await tester.tap(find.text('수락'));
    await tester.pumpAndSettle();
    expect(find.text('검토 중'), findsOneWidget);
    expect(find.text('수락 실패'), findsOneWidget);
    await tester.tap(find.text('수락'));
    await tester.pumpAndSettle();
    expect(find.text('수락됨'), findsOneWidget);
    expect(find.text('거절'), findsNothing);
  });

  for (final received in [false, true]) {
    testWidgets('320px 글자 확대에서도 지원 카드를 표시한다 $received', (tester) async {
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
          home: ApplicationsScreen(
            initialReceived: received,
            loadApplications: (_) async => [application],
          ),
        ),
      );
      await tester.pumpAndSettle();
      expect(tester.takeException(), isNull);
      await tester.drag(find.byType(ListView), const Offset(0, -400));
      await tester.pumpAndSettle();
      expect(tester.takeException(), isNull);
    });
  }

  testWidgets('모집 폼은 필수 입력을 검증한다', (tester) async {
    await tester.pumpWidget(
      MaterialApp(
        theme: devLinkTheme,
        home: ProjectCreateScreen(loadSkills: () async => []),
      ),
    );
    await tester.tap(find.text('모집 글 올리기'));
    await tester.pumpAndSettle();
    expect(find.text('모집 역할을 선택해 주세요.'), findsOneWidget);
    expect(find.text('유형을 선택해 주세요.'), findsOneWidget);
    expect(find.text('모집 글을 등록했어요.'), findsNothing);
  });

  testWidgets('모집 폼은 등록 API가 없으면 입력을 유지하고 성공을 표시하지 않는다', (tester) async {
    tester.view.physicalSize = const Size(402, 1100);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    await tester.pumpWidget(
      MaterialApp(
        theme: devLinkTheme,
        home: ProjectCreateScreen(loadSkills: () async => []),
      ),
    );
    final fields = find.byType(TextFormField);
    await tester.enterText(fields.at(0), '테스트 프로젝트');
    await tester.tap(find.byKey(const ValueKey('project-type')));
    await tester.pumpAndSettle();
    await tester.tap(find.text('동아리').last);
    await tester.pumpAndSettle();
    await tester.tap(find.widgetWithText(FilterChip, '앱 개발'));
    await tester.pumpAndSettle();
    await tester.enterText(fields.at(1), '테스트 소개');
    await tester.tap(find.text('모집 글 올리기'));
    await tester.pumpAndSettle();
    expect(find.text('테스트 프로젝트'), findsOneWidget);
    await tester.scrollUntilVisible(
      find.textContaining('등록 API가 아직 연결되지'),
      200,
      scrollable: find.byType(Scrollable).first,
    );
    expect(find.textContaining('등록 API가 아직 연결되지'), findsOneWidget);
    expect(find.text('모집 글을 등록했어요.'), findsNothing);
    expect(tester.takeException(), isNull);
  });
  testWidgets('작은 화면에서 키보드와 글자 확대를 적용해 모집 폼을 사용한다', (tester) async {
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
        home: ProjectCreateScreen(loadSkills: () async => []),
      ),
    );
    await tester.pumpAndSettle();
    expect(tester.takeException(), isNull);
    tester.view.viewInsets = const FakeViewPadding(bottom: 220);
    addTearDown(tester.view.resetViewInsets);
    await tester.ensureVisible(find.byType(TextFormField).last);
    await tester.pumpAndSettle();
    expect(tester.takeException(), isNull);
    expect(find.text('모집 글 올리기'), findsOneWidget);
  });
}
