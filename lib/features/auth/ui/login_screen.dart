import 'package:flutter/material.dart';

import '../../../app/app_theme.dart';
import 'auth_widgets.dart';
import 'sign_up_screen.dart';

class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  final _formKey = GlobalKey<FormState>();

  void _submit() {
    if (!_formKey.currentState!.validate()) return;
    FocusScope.of(context).unfocus();
    showAuthUnavailable(context, '이메일 로그인은 아직 연동되지 않았어요.');
  }

  void _back() {
    final navigator = Navigator.of(context);
    if (navigator.canPop()) {
      navigator.pop();
    } else {
      navigator.pushReplacementNamed('/projects');
    }
  }

  @override
  Widget build(BuildContext context) {
    return AuthScaffold(
      title: '로그인',
      description: '계정으로 로그인하고 교내 팀원을 찾아보세요.',
      backTop: 44,
      backLeft: 14,
      headerTop: 110,
      formGap: 46,
      onBack: _back,
      child: AutofillGroup(
        onDisposeAction: AutofillContextAction.cancel,
        child: Form(
          key: _formKey,
          autovalidateMode: AutovalidateMode.onUserInteraction,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            spacing: 15,
            children: [
              const AuthTextField(
                label: '이메일',
                hint: 'name@example.com',
                keyboardType: TextInputType.emailAddress,
                autofillHints: [AutofillHints.email],
                validator: validateAuthEmail,
              ),
              AuthTextField(
                label: '비밀번호',
                hint: '비밀번호를 입력해 주세요',
                password: true,
                autofillHints: const [AutofillHints.password],
                textInputAction: TextInputAction.done,
                onSubmitted: (_) => _submit(),
                validator: (value) =>
                    (value?.isEmpty ?? true) ? '비밀번호를 입력해 주세요.' : null,
              ),
              AuthPrimaryButton(label: '로그인', onPressed: _submit),
              const _LoginSeparator(),
              _GoogleSignInButton(
                onPressed: () {
                  FocusScope.of(context).unfocus();
                  showAuthUnavailable(context, 'Google 로그인은 아직 연동되지 않았어요.');
                },
              ),
              AuthFooterLink(
                prompt: '처음이신가요?',
                action: '회원가입',
                onPressed: () {
                  FocusScope.of(context).unfocus();
                  Navigator.of(context).push(
                    MaterialPageRoute<void>(
                      builder: (_) => const SignUpScreen(),
                    ),
                  );
                },
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _LoginSeparator extends StatelessWidget {
  const _LoginSeparator();

  @override
  Widget build(BuildContext context) {
    const line = Expanded(
      child: Divider(color: Color(0xFFE7E6E9), height: 1, thickness: 1),
    );
    return Row(
      spacing: 14,
      children: [
        line,
        Text(
          '또는',
          style: authTextStyle(
            14,
            20,
            weight: FontWeight.w500,
            color: const Color(0xFF646367),
          ),
        ),
        line,
      ],
    );
  }
}

class _GoogleSignInButton extends StatelessWidget {
  const _GoogleSignInButton({required this.onPressed});

  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    return OutlinedButton(
      onPressed: onPressed,
      style: OutlinedButton.styleFrom(
        backgroundColor: Colors.white,
        foregroundColor: devLinkInk,
        minimumSize: const Size.fromHeight(54),
        padding: const EdgeInsets.fromLTRB(12, 12, 26, 12),
        tapTargetSize: MaterialTapTargetSize.shrinkWrap,
        side: const BorderSide(color: Colors.black, width: 0.3),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        spacing: 10,
        children: [
          Image.asset(
            'assets/auth/google_g.png',
            width: 20,
            height: 20,
            fit: BoxFit.contain,
          ),
          Flexible(
            child: Text(
              'Google로 계속하기',
              textAlign: TextAlign.center,
              style: authTextStyle(
                14,
                20,
                weight: FontWeight.w500,
                color: const Color(0xFF1F1F1F),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
