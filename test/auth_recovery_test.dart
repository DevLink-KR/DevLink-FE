import 'package:devlink/core/network/api_client.dart';
import 'package:devlink/features/auth/data/auth_service.dart';
import 'package:devlink/features/auth/ui/login_screen.dart';
import 'package:devlink/features/auth/ui/sign_up_screen.dart';
import 'package:devlink/features/profile/ui/profile_screen.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';

class _PartialSignupAuth extends AuthService {
  _PartialSignupAuth() : super(null, null);

  int createAccountCalls = 0;

  @override
  Future<bool> createAccount(String name, String email, String password) async {
    createAccountCalls++;
    return false;
  }
}

void main() {
  test('authenticated HTTP 401 emits one session-expiry event', () async {
    final event = ApiClient.unauthorizedResponses.first;
    final api = ApiClient(
      baseUrl: 'https://devlink.example',
      tokenProvider: () async => 'firebase-id-token',
      client: MockClient((_) async => http.Response('{}', 401)),
    );

    await expectLater(
      api.get('/api/users/me'),
      throwsA(
        isA<ApiException>().having(
          (error) => error.statusCode,
          'statusCode',
          401,
        ),
      ),
    );
    expect((await event).userId, isNull);
  });

  testWidgets('expired session notice appears on the login screen', (
    tester,
  ) async {
    await tester.pumpWidget(
      const MaterialApp(
        home: LoginScreen(sessionExpiredMessage: '로그인 세션이 만료됐어요. 다시 로그인해 주세요.'),
      ),
    );

    expect(find.text('로그인 세션이 만료됐어요. 다시 로그인해 주세요.'), findsOneWidget);
    expect(find.text('로그인'), findsWidgets);
  });

  testWidgets(
    'partial signup stays recoverable and goes to projects only on request',
    (tester) async {
      tester.view.physicalSize = const Size(402, 874);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);
      final auth = _PartialSignupAuth();

      await tester.pumpWidget(
        MaterialApp(
          home: SignUpScreen(auth: auth),
          routes: {'/projects': (_) => const Scaffold(body: Text('PROJECTS'))},
        ),
      );
      await tester.enterText(
        find.byType(TextFormField).at(0),
        'new@example.com',
      );
      await tester.enterText(find.byType(TextFormField).at(1), '재용');
      await tester.enterText(find.byType(TextFormField).at(2), 'Password123');
      await tester.enterText(find.byType(TextFormField).at(3), 'Password123');
      await tester.ensureVisible(find.text('이용약관 및 개인정보 처리방침에 동의합니다.'));
      await tester.tap(find.text('이용약관 및 개인정보 처리방침에 동의합니다.'));
      await tester.ensureVisible(find.text('계정 만들기'));
      await tester.tap(find.text('계정 만들기'));
      await tester.pumpAndSettle();

      expect(auth.createAccountCalls, 1);
      expect(find.textContaining('계정은 생성됐어요.'), findsOneWidget);
      expect(find.text('PROJECTS'), findsNothing);

      await tester.tap(find.text('프로필에서 이름 다시 저장'));
      await tester.pumpAndSettle();
      expect(find.text('PROJECTS'), findsOneWidget);
      expect(auth.createAccountCalls, 1);
    },
  );

  testWidgets('profile screen exposes a retry for the saved signup name', (
    tester,
  ) async {
    var retryCount = 0;
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: ProfileScreen(
            pendingProfileName: '재용',
            onRetryProfileName: () async {
              retryCount++;
            },
          ),
        ),
      ),
    );

    expect(find.text('프로필 이름 저장이 필요해요'), findsOneWidget);
    await tester.tap(find.text('이름 다시 저장'));
    await tester.pump();
    expect(retryCount, 1);
  });
}
