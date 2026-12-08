import 'package:devlink/app/app_theme.dart';
import 'package:devlink/features/auth/data/auth_service.dart';
import 'package:devlink/features/home/home_screen.dart';
import 'package:devlink/features/profile/ui/change_password_screen.dart';
import 'package:devlink/features/profile/ui/profile_screen.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

class ProfileUser extends Fake implements User {
  @override
  String get displayName => '긴 이름을 사용하는 사용자';
  @override
  String get email => 'long-email-address-for-profile@example.com';
  @override
  List<UserInfo> get providerData => [];
}

class PasswordAuth extends AuthService {
  PasswordAuth() : super(null, null);
  String? receivedCurrent;
  String? receivedNext;
  @override
  Future<void> changePassword(
    String currentPassword,
    String newPassword,
  ) async {
    receivedCurrent = currentPassword;
    receivedNext = newPassword;
  }
}

void main() {
  for (final width in [320.0, 402.0, 1024.0]) {
    testWidgets('프로필 ${width}px 글자 확대와 빈 정보', (tester) async {
      tester.view.physicalSize = Size(width, 874);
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
          home: Scaffold(body: ProfileScreen(user: ProfileUser())),
        ),
      );
      await tester.pumpAndSettle();
      expect(find.text('긴 이름을 사용하는 사용자'), findsOneWidget);
      expect(find.text('김하늘'), findsNothing);
      expect(tester.takeException(), isNull);
      await tester.drag(find.byType(ListView), const Offset(0, -900));
      await tester.pumpAndSettle();
      expect(tester.takeException(), isNull);
    });
  }

  testWidgets('홈의 프로필 탭은 프로필 헤더를 표시한다', (tester) async {
    await tester.pumpWidget(
      MaterialApp(
        theme: devLinkTheme,
        home: HomeScreen(loadProjects: () async => []),
      ),
    );
    await tester.pumpAndSettle();
    await tester.tap(find.text('프로필').last);
    await tester.pumpAndSettle();
    expect(find.byType(ProfileScreen), findsOneWidget);
    expect(find.text('모집 글쓰기'), findsNothing);
    expect(find.text('이름 미등록'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('비밀번호 확인이 일치해야 변경 요청을 보낸다', (tester) async {
    final auth = PasswordAuth();
    await tester.pumpWidget(
      MaterialApp(
        theme: devLinkTheme,
        home: ChangePasswordScreen(auth: auth),
      ),
    );
    final fields = find.byType(TextFormField);
    await tester.enterText(fields.at(0), 'Current123');
    await tester.enterText(fields.at(1), 'Changed123');
    await tester.enterText(fields.at(2), 'Mismatch123');
    await tester.ensureVisible(find.widgetWithText(FilledButton, '비밀번호 변경'));
    await tester.tap(find.widgetWithText(FilledButton, '비밀번호 변경'));
    await tester.pumpAndSettle();
    expect(auth.receivedNext, isNull);
    expect(find.text('새 비밀번호가 일치하지 않아요.'), findsOneWidget);
    await tester.enterText(fields.at(2), 'Changed123');
    await tester.ensureVisible(find.widgetWithText(FilledButton, '비밀번호 변경'));
    await tester.tap(find.widgetWithText(FilledButton, '비밀번호 변경'));
    await tester.pumpAndSettle();
    expect(auth.receivedCurrent, 'Current123');
    expect(auth.receivedNext, 'Changed123');
  });
}
