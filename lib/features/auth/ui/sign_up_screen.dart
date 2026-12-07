import 'package:flutter/material.dart';

import '../../../app/app_theme.dart';
import 'auth_widgets.dart';

class SignUpScreen extends StatefulWidget {
  const SignUpScreen({super.key});

  @override
  State<SignUpScreen> createState() => _SignUpScreenState();
}

class _SignUpScreenState extends State<SignUpScreen> {
  static final _letter = RegExp(r'[A-Za-z]');
  static final _digit = RegExp(r'[0-9]');

  final _formKey = GlobalKey<FormState>();
  final _password = TextEditingController();

  @override
  void dispose() {
    _password.dispose();
    super.dispose();
  }

  void _submit() {
    if (!_formKey.currentState!.validate()) return;
    FocusScope.of(context).unfocus();
    showAuthUnavailable(context, '회원가입은 아직 연동되지 않았어요.');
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
      onBack: () => Navigator.of(context).pop(),
      child: AutofillGroup(
        onDisposeAction: AutofillContextAction.cancel,
        child: Form(
          key: _formKey,
          autovalidateMode: AutovalidateMode.onUserInteraction,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            spacing: 12,
            children: [
              AuthTextField(
                label: '아이디',
                hint: '사용할 아이디를 입력해 주세요',
                autofillHints: const [AutofillHints.newUsername],
                validator: (value) =>
                    (value?.trim().isEmpty ?? true) ? '아이디를 입력해 주세요.' : null,
              ),
              const AuthTextField(
                label: '이메일',
                hint: 'name@example.com',
                keyboardType: TextInputType.emailAddress,
                autofillHints: [AutofillHints.email],
                validator: validateAuthEmail,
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
              AuthPrimaryButton(label: '계정 만들기', onPressed: _submit),
              AuthFooterLink(
                prompt: '이미 계정이 있나요?',
                action: '로그인',
                onPressed: () => Navigator.of(context).pop(),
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
    final errorColor = Theme.of(context).colorScheme.error;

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
                              color: selected ? devLinkInk : Colors.white,
                              borderRadius: BorderRadius.circular(4),
                              border: Border.all(
                                color: state.hasError
                                    ? errorColor
                                    : selected
                                    ? devLinkInk
                                    : const Color(0xFFBCBBC0),
                              ),
                            ),
                            child: selected
                                ? const Icon(
                                    Icons.check,
                                    size: 14,
                                    color: Colors.white,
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
