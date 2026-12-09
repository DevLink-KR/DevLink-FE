import 'package:flutter/material.dart';

import '../../../app/selection_colors.dart';
import '../data/auth_service.dart';
import 'auth_widgets.dart';

class SignUpScreen extends StatefulWidget {
  const SignUpScreen({super.key, this.auth, this.authUnavailableMessage});

  final AuthService? auth;
  final String? authUnavailableMessage;

  @override
  State<SignUpScreen> createState() => _SignUpScreenState();
}

class _SignUpScreenState extends State<SignUpScreen> {
  static final _letter = RegExp(r'[A-Za-z]');
  static final _digit = RegExp(r'[0-9]');

  final _formKey = GlobalKey<FormState>();
  final _name = TextEditingController();
  final _email = TextEditingController();
  final _password = TextEditingController();
  bool _submitting = false;
  bool _profileNameNeedsRetry = false;

  @override
  void dispose() {
    _name.dispose();
    _email.dispose();
    _password.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    if (_submitting || !_formKey.currentState!.validate()) return;
    final auth = widget.auth;
    if (auth == null) {
      showAuthMessage(
        context,
        widget.authUnavailableMessage ?? 'Firebase 인증은 현재 Android에서 사용할 수 있어요.',
      );
      return;
    }

    FocusScope.of(context).unfocus();
    setState(() => _submitting = true);
    try {
      final nameSaved = await auth.createAccount(
        _name.text.trim(),
        _email.text.trim(),
        _password.text,
      );
      if (!mounted) return;
      if (!nameSaved) {
        setState(() => _profileNameNeedsRetry = true);
        return;
      }
      _openProfileOrHome();
    } on Exception catch (error) {
      if (mounted) showAuthMessage(context, authErrorMessage(error));
    } finally {
      if (mounted) setState(() => _submitting = false);
    }
  }

  void _back() {
    if (_submitting) return;
    if (_profileNameNeedsRetry) {
      _openProfileOrHome();
    } else {
      Navigator.of(context).pop();
    }
  }

  void _openProfileOrHome() {
    Navigator.of(context)
        .pushNamedAndRemoveUntil('/projects', (route) => false);
  }

  @override
  Widget build(BuildContext context) {
    return AuthScaffold(
      title: '회원가입',
      description: '계정을 만들고 교내 프로젝트에 참여하세요.',
      backTop: 63,
      backLeft: 16,
      headerTop: 117,
      formGap: 18,
      onBack: _back,
      child: _profileNameNeedsRetry
          ? Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              spacing: 18,
              children: [
                Container(
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: Theme.of(context).colorScheme.surfaceContainerLow,
                    borderRadius: BorderRadius.circular(14),
                    border: Border.all(
                      color: Theme.of(context).colorScheme.outlineVariant,
                    ),
                  ),
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    spacing: 12,
                    children: [
                      Icon(
                        Icons.account_circle_outlined,
                        color: Theme.of(context).colorScheme.primary,
                      ),
                      Expanded(
                        child: Text(
                          '계정은 생성됐어요. 프로필 이름 저장이 완료되지 않아 프로필 화면에서 다시 저장해 주세요.',
                          style: authTextStyle(13, 20),
                        ),
                      ),
                    ],
                  ),
                ),
                AuthPrimaryButton(
                  label: '프로필에서 이름 다시 저장',
                  onPressed: _openProfileOrHome,
                ),
              ],
            )
          : AutofillGroup(
              onDisposeAction: AutofillContextAction.cancel,
              child: Form(
                key: _formKey,
                autovalidateMode: AutovalidateMode.onUserInteraction,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  spacing: 12,
                  children: [
                    AuthTextField(
                      controller: _email,
                      label: '이메일',
                      hint: 'name@example.com',
                      keyboardType: TextInputType.emailAddress,
                      autofillHints: const [AutofillHints.email],
                      validator: validateAuthEmail,
                    ),
                    AuthTextField(
                      controller: _name,
                      label: '아이디',
                      hint: '사용할 아이디를 입력해 주세요',
                      autofillHints: const [AutofillHints.newUsername],
                      validator: (value) {
                        final name = value?.trim() ?? '';
                        if (name.isEmpty) return '아이디를 입력해 주세요.';
                        if (name.runes.length > 40) {
                          return '아이디는 40자 이내로 입력해 주세요.';
                        }
                        return null;
                      },
                    ),
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      spacing: 4,
                      children: [
                        AuthTextField(
                          controller: _password,
                          label: '비밀번호',
                          hint: '비밀번호를 입력해 주세요',
                          password: true,
                          autofillHints: const [AutofillHints.newPassword],
                          validator: (value) {
                            final password = value ?? '';
                            if (password.isEmpty) return '비밀번호를 입력해 주세요.';
                            if (password.runes.length < 8 ||
                                !_letter.hasMatch(password) ||
                                !_digit.hasMatch(password)) {
                              return '영문과 숫자를 포함해 8자 이상 입력해 주세요.';
                            }
                            return null;
                          },
                        ),
                        Text(
                          '영문과 숫자를 포함해 8자 이상',
                          style: authTextStyle(
                            12,
                            17,
                            color: const Color(0xFF646367),
                          ),
                        ),
                      ],
                    ),
                    AuthTextField(
                      label: '비밀번호 확인',
                      hint: '비밀번호를 다시 입력해 주세요',
                      password: true,
                      textInputAction: TextInputAction.done,
                      onSubmitted: (_) => FocusScope.of(context).unfocus(),
                      validator: (value) {
                        if (value?.isEmpty ?? true) return '비밀번호를 다시 입력해 주세요.';
                        if (value != _password.text) return '비밀번호가 일치하지 않아요.';
                        return null;
                      },
                    ),
                    const _TermsAgreement(),
                    AuthPrimaryButton(
                      label: _submitting ? '계정 생성 중' : '계정 만들기',
                      onPressed: _submitting ? null : _submit,
                    ),
                    AuthFooterLink(
                      prompt: '이미 계정이 있나요?',
                      action: '로그인',
                      onPressed: _submitting ? null : _back,
                    ),
                  ],
                ),
              ),
            ),
    );
  }
}

class _TermsAgreement extends StatelessWidget {
  const _TermsAgreement();

  @override
  Widget build(BuildContext context) {
    const label = '이용약관 및 개인정보 처리방침에 동의합니다.';
    final selection = SelectionColors.of(context);
    final errorColor = selection.scheme.error;

    return FormField<bool>(
      initialValue: false,
      validator: (value) => value == true ? null : '필수 약관에 동의해 주세요.',
      builder: (state) {
        final selected = state.value == true;
        void toggle() => state.didChange(!selected);

        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Semantics(
              label: '$label 필수',
              checked: selected,
              onTap: toggle,
              excludeSemantics: true,
              child: InkWell(
                onTap: toggle,
                overlayColor: selection.overlay,
                borderRadius: BorderRadius.circular(8),
                child: ConstrainedBox(
                  constraints: const BoxConstraints(minHeight: 48),
                  child: Row(
                    spacing: 9,
                    children: [
                      SizedBox.square(
                        dimension: 44,
                        child: Center(
                          child: AnimatedContainer(
                            duration: const Duration(milliseconds: 120),
                            width: 19,
                            height: 19,
                            decoration: BoxDecoration(
                              color: selected
                                  ? selection.scheme.primary
                                  : Colors.white,
                              borderRadius: BorderRadius.circular(4),
                              border: Border.all(
                                color: state.hasError
                                    ? errorColor
                                    : selected
                                    ? selection.scheme.primary
                                    : const Color(0xFFBCBBC0),
                              ),
                            ),
                            child: selected
                                ? Icon(
                                    Icons.check,
                                    size: 14,
                                    color: selection.scheme.onPrimary,
                                  )
                                : null,
                          ),
                        ),
                      ),
                      Flexible(
                        child: Text(
                          label,
                          style: authTextStyle(12, 19, weight: FontWeight.w500),
                        ),
                      ),
                      Text(
                        '필수',
                        style: authTextStyle(
                          11,
                          18,
                          weight: FontWeight.w700,
                          color: const Color(0xFF646367),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
            if (state.errorText case final error?)
              Padding(
                padding: const EdgeInsets.only(left: 14),
                child: Text(
                  error,
                  style: authTextStyle(12, 18, color: errorColor),
                ),
              ),
          ],
        );
      },
    );
  }
}
