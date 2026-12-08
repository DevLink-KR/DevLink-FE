import 'package:flutter/material.dart';

import '../../auth/data/auth_service.dart';
import '../../auth/ui/auth_widgets.dart';

class ChangePasswordScreen extends StatefulWidget {
  const ChangePasswordScreen({super.key, required this.auth});
  final AuthService auth;
  @override
  State<ChangePasswordScreen> createState() => _ChangePasswordScreenState();
}

class _ChangePasswordScreenState extends State<ChangePasswordScreen> {
  final _formKey = GlobalKey<FormState>();
  final _current = TextEditingController();
  final _next = TextEditingController();
  final _confirmation = TextEditingController();
  bool _saving = false;
  String? _error;

  @override
  void dispose() {
    _current.dispose();
    _next.dispose();
    _confirmation.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    if (_saving || !_formKey.currentState!.validate()) return;
    FocusScope.of(context).unfocus();
    setState(() {
      _saving = true;
      _error = null;
    });
    try {
      await widget.auth.changePassword(_current.text, _next.text);
      if (!mounted) return;
      Navigator.of(context).pop();
      showAuthMessage(context, '비밀번호를 변경했어요.');
    } catch (error) {
      if (mounted) setState(() => _error = authErrorMessage(error));
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  @override
  Widget build(BuildContext context) => PopScope(
    canPop: !_saving,
    child: Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        title: const Text('비밀번호 변경'),
        centerTitle: true,
        automaticallyImplyLeading: !_saving,
      ),
      body: SafeArea(
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 560),
            child: SingleChildScrollView(
              padding: const EdgeInsets.all(24),
              child: AutofillGroup(
                onDisposeAction: AutofillContextAction.cancel,
                child: Form(
                  key: _formKey,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      AuthTextField(
                        controller: _current,
                        label: '현재 비밀번호',
                        hint: '현재 비밀번호를 입력해 주세요',
                        password: true,
                        autofillHints: const [AutofillHints.password],
                        validator: (value) => value == null || value.isEmpty
                            ? '현재 비밀번호를 입력해 주세요.'
                            : null,
                      ),
                      const SizedBox(height: 20),
                      AuthTextField(
                        controller: _next,
                        label: '바꿀 비밀번호',
                        hint: '영문과 숫자를 포함해 8자 이상',
                        password: true,
                        autofillHints: const [AutofillHints.newPassword],
                        validator: (value) {
                          if (value == null ||
                              value.length < 8 ||
                              !RegExp(r'[A-Za-z]').hasMatch(value) ||
                              !RegExp(r'[0-9]').hasMatch(value)) {
                            return '영문과 숫자를 포함해 8자 이상 입력해 주세요.';
                          }
                          if (value == _current.text) {
                            return '현재 비밀번호와 다르게 입력해 주세요.';
                          }
                          return null;
                        },
                      ),
                      const SizedBox(height: 20),
                      AuthTextField(
                        controller: _confirmation,
                        label: '바꿀 비밀번호 확인',
                        hint: '새 비밀번호를 한 번 더 입력해 주세요',
                        password: true,
                        textInputAction: TextInputAction.done,
                        onSubmitted: (_) => _submit(),
                        validator: (value) => value == null || value.isEmpty
                            ? '비밀번호를 다시 입력해 주세요.'
                            : value != _next.text
                            ? '새 비밀번호가 일치하지 않아요.'
                            : null,
                      ),
                      if (_error != null) ...[
                        const SizedBox(height: 16),
                        Text(
                          _error!,
                          style: TextStyle(
                            color: Theme.of(context).colorScheme.error,
                          ),
                        ),
                      ],
                      const SizedBox(height: 28),
                      AuthPrimaryButton(
                        label: _saving ? '변경 중' : '비밀번호 변경',
                        onPressed: _saving ? null : _submit,
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    ),
  );
}
