import 'package:devlink/features/auth/data/auth_service.dart';
import 'package:devlink/features/auth/ui/login_screen.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

class FailingAuth extends AuthService {
  FailingAuth() : super(null, null);
  @override
  Future<void> signInWithEmail(String email, String password) async {
    throw StateError('Test authentication failure');
  }

  @override
  Future<void> signInWithGoogle() async {
    throw StateError('Test Google failure');
  }
}

void main() {
  for (final google in [false, true]) {
    testWidgets('${google ? 'Google' : 'Email'} failure keeps login visible', (
      tester,
    ) async {
      tester.view.physicalSize = const Size(402, 874);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);
      await tester.pumpWidget(
        MaterialApp(
          home: LoginScreen(auth: FailingAuth()),
          routes: {'/projects': (_) => const Text('HOME')},
        ),
      );
      if (google) {
        await tester.tap(find.text('Google로 계속하기'));
      } else {
        await tester.enterText(
          find.byType(TextFormField).first,
          'test@example.com',
        );
        await tester.enterText(
          find.byType(TextFormField).last,
          'WrongPassword1',
        );
        await tester.tap(find.widgetWithText(FilledButton, '로그인'));
      }
      await tester.pumpAndSettle();
      expect(find.text('HOME'), findsNothing);
      expect(find.byType(LoginScreen), findsOneWidget);
      expect(find.textContaining('로그인 처리에 실패'), findsOneWidget);
    });
  }
}
