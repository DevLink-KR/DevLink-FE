import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';

import '../../../app/app_theme.dart';
import '../data/auth_service.dart';
import 'auth_widgets.dart';
import 'sign_up_screen.dart';

class LoginScreen extends StatefulWidget {
  const LoginScreen({
    super.key,
    this.auth,
    this.authUnavailableMessage,
    this.sessionExpiredMessage,
    this.onSessionResumed,
  });

  final AuthService? auth;
  final String? authUnavailableMessage;
  final String? sessionExpiredMessage;
  final VoidCallback? onSessionResumed;

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

enum _SignInMethod { email, google, github }

class _LoginScreenState extends State<LoginScreen> {
  final _formKey = GlobalKey<FormState>();
  final _email = TextEditingController();
  final _password = TextEditingController();
  _SignInMethod? _signingIn;

  @override
  void dispose() {
    _email.dispose();
    _password.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    if (_signingIn != null || !_formKey.currentState!.validate()) return;
    await _signIn(
      _SignInMethod.email,
      (auth) => auth.signInWithEmail(_email.text.trim(), _password.text),
    );
  }

  Future<void> _signIn(
    _SignInMethod method,
    Future<void> Function(AuthService) action,
  ) async {
    if (_signingIn != null) return;
    final auth = widget.auth;
    if (auth == null) {
      showAuthMessage(
        context,
        widget.authUnavailableMessage ?? 'Firebase 인증은 현재 Android에서 사용할 수 있어요.',
      );
      return;
    }

    FocusScope.of(context).unfocus();
    setState(() => _signingIn = method);
    try {
      await action(auth);
      if (mounted) {
        widget.onSessionResumed?.call();
        Navigator.of(context)
            .pushNamedAndRemoveUntil('/projects', (route) => false);
      }
    } catch (error) {
      if (mounted) showAuthMessage(context, authErrorMessage(error));
    } finally {
      if (mounted) setState(() => _signingIn = null);
    }
  }

  void _back() {
    if (_signingIn != null) return;
    final navigator = Navigator.of(context);
    if (navigator.canPop()) {
      navigator.pop();
    } else if (widget.auth == null && widget.authUnavailableMessage == null) {
      navigator.pushNamedAndRemoveUntil('/projects', (route) => false);
    } else {
      showAuthMessage(context, '교내 프로젝트를 보려면 로그인해 주세요.');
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
              if (widget.sessionExpiredMessage case final message?)
                _SessionExpiredNotice(message: message),
              AuthTextField(
                controller: _email,
                label: '이메일',
                hint: 'name@example.com',
                keyboardType: TextInputType.emailAddress,
                autofillHints: const [AutofillHints.email],
                validator: validateAuthEmail,
              ),
              AuthTextField(
                controller: _password,
                label: '비밀번호',
                hint: '비밀번호를 입력해 주세요',
                password: true,
                autofillHints: const [AutofillHints.password],
                textInputAction: TextInputAction.done,
                onSubmitted: (_) => _submit(),
                validator: (value) =>
                    (value?.isEmpty ?? true) ? '비밀번호를 입력해 주세요.' : null,
              ),
              AuthPrimaryButton(
                label: _signingIn == _SignInMethod.email ? '로그인 중' : '로그인',
                onPressed: _signingIn == null ? _submit : null,
              ),
              const _LoginSeparator(),
              _GoogleSignInButton(
                onPressed: _signingIn == null
                    ? () => _signIn(
                        _SignInMethod.google,
                        (auth) => auth.signInWithGoogle(),
                      )
                    : null,
              ),
              _GitHubSignInButton(
                onPressed: _signingIn == null
                    ? () => _signIn(
                        _SignInMethod.github,
                        (auth) => auth.signInWithGitHub(),
                      )
                    : null,
              ),
              AuthFooterLink(
                prompt: '처음이신가요?',
                action: '회원가입',
                onPressed: _signingIn != null
                    ? null
                    : () {
                        FocusScope.of(context).unfocus();
                        Navigator.of(context).push(
                          MaterialPageRoute<void>(
                            builder: (_) => SignUpScreen(
                              auth: widget.auth,
                              authUnavailableMessage:
                                  widget.authUnavailableMessage,
                            ),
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

class _SessionExpiredNotice extends StatelessWidget {
  const _SessionExpiredNotice({required this.message});

  final String message;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: colors.surfaceContainerLow,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: colors.outlineVariant),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        spacing: 10,
        children: [
          Icon(Icons.lock_clock_outlined, color: colors.primary, size: 20),
          Expanded(
            child: Text(
              message,
              style: authTextStyle(
                13,
                20,
                weight: FontWeight.w500,
                color: colors.onSurface,
              ),
            ),
          ),
        ],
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

  final VoidCallback? onPressed;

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

class _GitHubSignInButton extends StatelessWidget {
  const _GitHubSignInButton({required this.onPressed});

  final VoidCallback? onPressed;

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
          SvgPicture.asset('assets/auth/github.svg', width: 20, height: 20),
          Flexible(
            child: Text(
              'GitHub로 계속하기',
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
