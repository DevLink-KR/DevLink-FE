import 'package:devlink/app/app_theme.dart';

import 'project_fixtures.dart';

import 'package:devlink/features/home/home_screen.dart';
import 'package:devlink/features/home/ui/widgets/project_card.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  setUpAll(() async {
    final inter = FontLoader('Inter')
      ..addFont(rootBundle.load('assets/fonts/Inter.ttf'));
    final korean = FontLoader('NotoSansKR')
      ..addFont(rootBundle.load('assets/fonts/NotoSansKR-Auth.ttf'));
    await Future.wait([inter.load(), korean.load()]);
  });
  testWidgets('홈 화면이 프로젝트 목록과 검색/필터를 올바르게 표시한다', (tester) async {
    await tester.pumpWidget(
      MaterialApp(
        theme: devLinkTheme,
        home: HomeScreen(loadProjects: () async => mockProjectPosts),
      ),
    );
    await tester.pumpAndSettle();

    // 상단 타이틀 및 학교 인증 배지 확인
    expect(find.text('DevLink'), findsOneWidget);
    expect(find.text('우리 학교'), findsOneWidget);

    // 홈은 최신 모집 글 요약, 검색은 탐색 탭에서 제공한다.
    expect(find.text('최근 모집 글'), findsOneWidget);
    expect(find.byType(ProjectCard), findsWidgets);
    await tester.tap(find.text('모집 글 둘러보기').first);
    await tester.pumpAndSettle();

    // 탐색 탭에서 검색 및 필터를 사용할 수 있다.
    expect(find.text('교내 프로젝트, 기술 스택 검색'), findsOneWidget);
    expect(find.textContaining('DevLink - 개발자 프로젝트 팀원 매칭'), findsOneWidget);

    // 검색어 입력 테스트
    await tester.enterText(find.byType(TextField), '캡스톤');
    await tester.pumpAndSettle();

    expect(find.textContaining('교내 캡스톤 디자인'), findsOneWidget);
    expect(find.textContaining('DevLink - 개발자 프로젝트 팀원 매칭'), findsNothing);

    // 검색어 초기화
    await tester.tap(find.byIcon(Icons.clear));
    await tester.pumpAndSettle();
    expect(find.textContaining('DevLink - 개발자 프로젝트 팀원 매칭'), findsOneWidget);
  });
  testWidgets('작은 화면에서 서버 빈 목록과 오류 재시도를 표시한다', (tester) async {
    tester.view.physicalSize = const Size(320, 568);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    var attempts = 0;
    await tester.pumpWidget(
      MaterialApp(
        theme: devLinkTheme,
        home: HomeScreen(
          loadProjects: () async {
            attempts++;
            if (attempts == 1) throw Exception('network failure');
            return [];
          },
        ),
      ),
    );
    await tester.pumpAndSettle();
    expect(find.text('다시 시도'), findsOneWidget);
    expect(find.byType(ProjectCard), findsNothing);
    expect(tester.takeException(), isNull);
    await tester.drag(
      find.byType(CustomScrollView).first,
      const Offset(0, -350),
    );
    await tester.pumpAndSettle();
    await tester.ensureVisible(find.text('다시 시도'));
    await tester.tap(find.text('다시 시도'));
    await tester.pumpAndSettle();
    expect(attempts, 2);
    expect(find.text('아직 등록된 프로젝트가 없어요.'), findsOneWidget);
    expect(find.byType(ProjectCard), findsNothing);
    expect(tester.takeException(), isNull);
  });
  for (final size in [
    const Size(320, 568),
    const Size(402, 874),
    const Size(844, 390),
    const Size(1024, 768),
  ]) {
    for (final scale in [1.0, 2.0]) {
      testWidgets('홈 반응형 ${size.width}x${size.height} 글자 $scale', (
        tester,
      ) async {
        tester.view.physicalSize = size;
        tester.view.devicePixelRatio = 1;
        addTearDown(tester.view.resetPhysicalSize);
        addTearDown(tester.view.resetDevicePixelRatio);
        await tester.pumpWidget(
          MaterialApp(
            theme: devLinkTheme,
            builder: (context, child) => MediaQuery(
              data: MediaQuery.of(context)
                  .copyWith(textScaler: TextScaler.linear(scale)),
              child: child!,
            ),
            home: HomeScreen(loadProjects: () async => mockProjectPosts),
          ),
        );
        await tester.pumpAndSettle();
        expect(tester.takeException(), isNull);
        await tester.drag(
          find.byType(CustomScrollView).first,
          const Offset(0, -500),
        );
        await tester.pumpAndSettle();
        expect(tester.takeException(), isNull);
      });
    }
  }
}
