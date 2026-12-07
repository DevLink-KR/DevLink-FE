import 'package:devlink/app/app.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  void setPhoneSize(WidgetTester tester, Size size) {
    tester.view.devicePixelRatio = 1;
    tester.view.physicalSize = size;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
  }

  testWidgets('로그인 화면에서 비밀번호를 표시하고 다시 가릴 수 있다', (tester) async {
    setPhoneSize(tester, const Size(402, 874));
    await tester.pumpWidget(const DevLinkApp());
    await tester.pumpAndSettle();

    expect(find.text('DevLink'), findsOneWidget);
    expect(find.text('Google로 계속하기'), findsOneWidget);
    expect(find.text('비밀번호 찾기'), findsNothing);

    final password = find.byType(EditableText).at(1);
    expect(tester.widget<EditableText>(password).obscureText, isTrue);
    await tester.tap(find.byTooltip('비밀번호 표시'));
    await tester.pumpAndSettle();
    expect(tester.widget<EditableText>(password).obscureText, isFalse);

    await tester.tap(find.byTooltip('비밀번호 숨기기'));
    await tester.pumpAndSettle();
    expect(tester.widget<EditableText>(password).obscureText, isTrue);
  });

  testWidgets('회원가입 약관을 체크할 수 있고 로그인으로 돌아간다', (tester) async {
    setPhoneSize(tester, const Size(402, 874));
    await tester.pumpWidget(const DevLinkApp());
    await tester.tap(find.widgetWithText(TextButton, '회원가입'));
    await tester.pumpAndSettle();

    expect(find.byType(TextFormField), findsNWidgets(4));
    expect(find.textContaining('학교 초대 코드'), findsNothing);
    final agreement = find.text('이용약관 및 개인정보 처리방침에 동의합니다.');
    final submit = find.widgetWithText(FilledButton, '계정 만들기');
    await tester.tap(submit);
    await tester.pumpAndSettle();
    expect(find.text('필수 약관에 동의해 주세요.'), findsOneWidget);

    await tester.ensureVisible(agreement);
    await tester.tap(agreement);
    await tester.pumpAndSettle();
    expect(find.text('필수 약관에 동의해 주세요.'), findsNothing);
    expect(find.byIcon(Icons.check), findsOneWidget);

    final login = find.widgetWithText(TextButton, '로그인');
    await tester.ensureVisible(login);
    await tester.tap(login);
    await tester.pumpAndSettle();
    expect(find.byType(TextFormField), findsNWidgets(2));
  });

  testWidgets('작은 화면에서 키보드가 열려도 회원가입 하단을 볼 수 있다', (tester) async {
    setPhoneSize(tester, const Size(320, 568));
    await tester.pumpWidget(const DevLinkApp());
    final signUp = find.widgetWithText(TextButton, '회원가입');
    await tester.ensureVisible(signUp);
    await tester.tap(signUp);
    await tester.pumpAndSettle();

    tester.view.viewInsets = const FakeViewPadding(bottom: 262);
    addTearDown(tester.view.resetViewInsets);
    await tester.pumpAndSettle();

    final submit = find.widgetWithText(FilledButton, '계정 만들기');
    await tester.ensureVisible(submit);
    await tester.pumpAndSettle();
    expect(tester.getRect(submit).bottom, lessThanOrEqualTo(306));
    expect(tester.takeException(), isNull);
  });
}
