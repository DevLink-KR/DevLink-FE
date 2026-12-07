import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../../app/app_theme.dart';

const _assetPath = 'assets/auth';
const _secondaryText = Color(0xFF646367);
const _hintText = Color(0xFF737277);
const _inputBorder = Color(0xFFDDDCE1);

TextStyle authTextStyle(
  double size,
  double lineHeight, {
  FontWeight weight = FontWeight.w400,
  Color color = devLinkInk,
}) {
  return TextStyle(
    fontFamily: 'NotoSansKR',
    fontVariations: [FontVariation('wght', weight.value.toDouble())],
    fontSize: size,
    height: lineHeight / size,
    fontWeight: weight,
    color: color,
  );
}

class AuthScaffold extends StatelessWidget {
  const AuthScaffold({
    super.key,
    required this.title,
    required this.description,
    required this.backTop,
    required this.backLeft,
    required this.headerTop,
    required this.formGap,
    required this.onBack,
    required this.child,
  });

  final String title;
  final String description;
  final double backTop;
  final double backLeft;
  final double headerTop;
  final double formGap;
  final VoidCallback onBack;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final safeTop = MediaQuery.paddingOf(context).top;
    final backPosition = math.max(backTop, safeTop);
    final headerPosition = math.max(headerTop, backPosition + 48);

    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: const SystemUiOverlayStyle(
        statusBarColor: Colors.transparent,
        statusBarBrightness: Brightness.light,
        statusBarIconBrightness: Brightness.dark,
        systemNavigationBarColor: Colors.white,
        systemNavigationBarIconBrightness: Brightness.dark,
      ),
      child: Scaffold(
        backgroundColor: Colors.white,
        body: SafeArea(
          top: false,
          child: SingleChildScrollView(
            keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
            padding: const EdgeInsets.only(bottom: 24),
            child: Align(
              alignment: Alignment.topCenter,
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 440),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    SizedBox(height: backPosition),
                    Align(
                      alignment: Alignment.centerLeft,
                      child: Padding(
                        padding: EdgeInsets.only(left: backLeft),
                        child: IconButton(
                          tooltip: '뒤로',
                          onPressed: onBack,
                          style: IconButton.styleFrom(
                            fixedSize: const Size.square(44),
                            minimumSize: const Size.square(44),
                            padding: EdgeInsets.zero,
                            tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                          ),
                          icon: Image.asset(
                            '$_assetPath/back.png',
                            width: 22,
                            height: 22,
                          ),
                        ),
                      ),
                    ),
                    SizedBox(height: headerPosition - backPosition - 44),
                    Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 24),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          Row(
                            children: [
                              Image.asset(
                                '$_assetPath/devlink_mark.png',
                                width: 24,
                                height: 24,
                              ),
                              const SizedBox(width: 8),
                              const Flexible(
                                child: Text(
                                  'DevLink',
                                  style: TextStyle(
                                    fontFamily: 'Inter',
                                    fontVariations: [
                                      FontVariation('wght', 700),
                                    ],
                                    fontSize: 24,
                                    height: 28 / 24,
                                    fontWeight: FontWeight.w700,
                                    color: devLinkInk,
                                  ),
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 18),
                          Semantics(
                            header: true,
                            child: Text(
                              title,
                              style: authTextStyle(
                                32,
                                43,
                                weight: FontWeight.w700,
                              ).copyWith(letterSpacing: -0.9),
                            ),
                          ),
                          const SizedBox(height: 6),
                          Text(
                            description,
                            style: authTextStyle(14, 23, color: _secondaryText),
                          ),
                          SizedBox(height: formGap),
                          child,
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class AuthTextField extends StatefulWidget {
  const AuthTextField({
    super.key,
    required this.label,
    required this.hint,
    required this.validator,
    this.controller,
    this.password = false,
    this.keyboardType,
    this.autofillHints = const [],
    this.textInputAction = TextInputAction.next,
    this.onSubmitted,
  });

  final String label;
  final String hint;
  final FormFieldValidator<String> validator;
  final TextEditingController? controller;
  final bool password;
  final TextInputType? keyboardType;
  final Iterable<String> autofillHints;
  final TextInputAction textInputAction;
  final ValueChanged<String>? onSubmitted;

  @override
  State<AuthTextField> createState() => _AuthTextFieldState();
}

class _AuthTextFieldState extends State<AuthTextField> {
  bool _passwordVisible = false;

  OutlineInputBorder _border(Color color) => OutlineInputBorder(
    borderRadius: BorderRadius.circular(12),
    borderSide: BorderSide(color: color),
  );

  @override
  Widget build(BuildContext context) {
    final errorColor = Theme.of(context).colorScheme.error;
    final label = widget.label;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        ExcludeSemantics(
          child: Text(
            label,
            style: authTextStyle(13, 19, weight: FontWeight.w700),
          ),
        ),
        const SizedBox(height: 7),
        Semantics(
          label: label,
          child: TextFormField(
            controller: widget.controller,
            validator: widget.validator,
            obscureText: widget.password && !_passwordVisible,
            enableSuggestions: !widget.password,
            autocorrect: false,
            keyboardType: widget.keyboardType,
            autofillHints: widget.autofillHints,
            textInputAction: widget.textInputAction,
            onFieldSubmitted: widget.onSubmitted,
            style: authTextStyle(14, 20),
            textAlignVertical: TextAlignVertical.center,
            cursorColor: devLinkInk,
            decoration: InputDecoration(
              isDense: true,
              contentPadding: const EdgeInsets.fromLTRB(14, 16, 14, 16),
              hintText: widget.hint,
              hintStyle: authTextStyle(14, 20, color: _hintText),
              errorStyle: authTextStyle(12, 18, color: errorColor),
              errorMaxLines: 2,
              enabledBorder: _border(_inputBorder),
              focusedBorder: _border(devLinkInk),
              errorBorder: _border(errorColor),
              focusedErrorBorder: _border(errorColor),
              suffixIconConstraints: const BoxConstraints(
                minWidth: 44,
                minHeight: 44,
              ),
              suffixIcon: widget.password
                  ? Padding(
                      padding: const EdgeInsets.only(right: 14),
                      child: IconButton(
                        tooltip: _passwordVisible ? '$label 숨기기' : '$label 표시',
                        onPressed: () {
                          setState(() => _passwordVisible = !_passwordVisible);
                        },
                        style: IconButton.styleFrom(
                          fixedSize: const Size.square(44),
                          minimumSize: const Size.square(44),
                          padding: EdgeInsets.zero,
                          tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                        ),
                        icon: _passwordVisible
                            ? const Icon(
                                Icons.visibility_off_outlined,
                                size: 18,
                                color: _secondaryText,
                              )
                            : Image.asset(
                                '$_assetPath/eye.png',
                                width: 18,
                                height: 18,
                              ),
                      ),
                    )
                  : null,
            ),
          ),
        ),
      ],
    );
  }
}

class AuthPrimaryButton extends StatelessWidget {
  const AuthPrimaryButton({
    super.key,
    required this.label,
    required this.onPressed,
  });

  final String label;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    return FilledButton(
      onPressed: onPressed,
      style: FilledButton.styleFrom(
        backgroundColor: devLinkInk,
        foregroundColor: Colors.white,
        minimumSize: const Size.fromHeight(54),
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 12),
        tapTargetSize: MaterialTapTargetSize.shrinkWrap,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
      ),
      child: Text(
        label,
        style: authTextStyle(
          16,
          24,
          weight: FontWeight.w700,
          color: Colors.white,
        ),
      ),
    );
  }
}

class AuthFooterLink extends StatelessWidget {
  const AuthFooterLink({
    super.key,
    required this.prompt,
    required this.action,
    required this.onPressed,
  });

  final String prompt;
  final String action;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    return Wrap(
      alignment: WrapAlignment.center,
      crossAxisAlignment: WrapCrossAlignment.center,
      children: [
        Text(prompt, style: authTextStyle(13, 20, color: _secondaryText)),
        TextButton(
          onPressed: onPressed,
          style: TextButton.styleFrom(
            foregroundColor: devLinkInk,
            minimumSize: const Size(48, 44),
            padding: const EdgeInsets.symmetric(horizontal: 9),
            tapTargetSize: MaterialTapTargetSize.shrinkWrap,
          ),
          child: Text(
            action,
            style: authTextStyle(13, 20, weight: FontWeight.w700),
          ),
        ),
      ],
    );
  }
}

final _emailPattern = RegExp(r'^[^@\s]+@[^@\s]+\.[^@\s]+$');

String? validateAuthEmail(String? value) {
  final email = value?.trim() ?? '';
  if (email.isEmpty) return '이메일을 입력해 주세요.';
  if (!_emailPattern.hasMatch(email)) return '이메일 형식을 확인해 주세요.';
  return null;
}

void showAuthUnavailable(BuildContext context, String message) {
  final messenger = ScaffoldMessenger.of(context);
  messenger
    ..hideCurrentSnackBar()
    ..showSnackBar(
      SnackBar(
        content: Text(
          message,
          style: authTextStyle(14, 20, color: Colors.white),
        ),
      ),
    );
}
