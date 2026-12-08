import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';

import '../../app/app_theme.dart';
import '../../core/network/api_client.dart';
import '../home/data/project_model.dart';
import 'data/project_application.dart';

class ProjectApplyScreen extends StatefulWidget {
  const ProjectApplyScreen({super.key, this.arguments, this.onSubmit});
  final ProjectApplicationArguments? arguments;
  final Future<void> Function(ApplicationDraft draft)? onSubmit;
  @override
  State<ProjectApplyScreen> createState() => _ProjectApplyScreenState();
}

class _ProjectApplyScreenState extends State<ProjectApplyScreen> {
  final _form = GlobalKey<FormState>();
  final _message = TextEditingController();
  ProjectApplicationArguments? _arguments;
  ProjectRole? _selectedRole;
  bool _sending = false;
  String? _error;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_arguments != null) return;
    final argument =
        widget.arguments ?? ModalRoute.of(context)?.settings.arguments;
    if (argument is ProjectApplicationArguments) _arguments = argument;
    if (argument is ProjectPost) {
      _arguments = ProjectApplicationArguments(project: argument);
    }
    final initial = _arguments?.initialRole;
    if (initial != null &&
        _arguments!.project.roles.contains(initial) &&
        !initial.isFilled) {
      _selectedRole = initial;
    }
  }

  @override
  void dispose() {
    _message.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    if (_sending || _arguments == null || !_form.currentState!.validate()) {
      return;
    }
    if (_message.text.trim().isEmpty) {
      setState(() => _error = '지원 메시지를 입력해 주세요.');
      return;
    }
    final post = _arguments!.project;
    final role = _selectedRole;
    if (!post.isOpen || role == null || role.isFilled) {
      setState(() => _error = '현재 지원할 수 없는 모집이에요.');
      return;
    }
    final submit = widget.onSubmit;
    if (submit == null) {
      setState(() => _error = '지원 제출 API가 아직 연결되지 않았어요. 작성한 내용은 유지돼요.');
      return;
    }
    if (role.id == null || role.id!.isEmpty) {
      setState(() => _error = '모집 역할 ID가 없어 지원을 보낼 수 없어요.');
      return;
    }
    FocusScope.of(context).unfocus();
    setState(() {
      _sending = true;
      _error = null;
    });
    try {
      await submit(
        ApplicationDraft(
          projectId: post.id,
          positionId: role.id!,
          roleName: role.roleName,
          message: _message.text.trim(),
        ),
      );
      if (!mounted) return;
      ScaffoldMessenger.of(context)
          .showSnackBar(const SnackBar(content: Text('지원서를 보냈어요.')));
      Navigator.of(context).pop(true);
    } catch (error) {
      if (mounted) {
        setState(
          () => _error = error is ApiException
              ? error.message
              : '지원서를 보내지 못했어요. 다시 시도해 주세요.',
        );
      }
    } finally {
      if (mounted) setState(() => _sending = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final post = _arguments?.project;
    return PopScope(
      canPop: !_sending,
      child: Scaffold(
        backgroundColor: Colors.white,
        appBar: AppBar(
          title: const Text('프로젝트 지원'),
          centerTitle: true,
          surfaceTintColor: Colors.transparent,
          scrolledUnderElevation: 0,
          leading: IconButton(
            tooltip: '뒤로',
            onPressed: _sending ? null : () => Navigator.of(context).maybePop(),
            icon: SvgPicture.asset(
              'assets/recruitment/back.svg',
              width: 22,
              height: 22,
            ),
          ),
        ),
        body: SafeArea(
          child: Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 720),
              child: post == null
                  ? const Padding(
                      padding: EdgeInsets.all(24),
                      child: Center(child: Text('지원할 프로젝트를 다시 선택해 주세요.')),
                    )
                  : Form(
                      key: _form,
                      child: ListView(
                        padding: const EdgeInsets.fromLTRB(24, 18, 24, 32),
                        keyboardDismissBehavior:
                            ScrollViewKeyboardDismissBehavior.onDrag,
                        children: [
                          Align(
                            alignment: Alignment.centerLeft,
                            child: Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 9,
                                vertical: 4,
                              ),
                              decoration: BoxDecoration(
                                color: devLinkAccent.withAlpha(40),
                                borderRadius: BorderRadius.circular(7),
                              ),
                              child: Text(
                                post.type.label,
                                style: const TextStyle(
                                  fontSize: 12,
                                  color: devLinkInk,
                                ),
                              ),
                            ),
                          ),
                          const SizedBox(height: 7),
                          Text(
                            post.title,
                            style: const TextStyle(
                              fontFamily: 'NotoSansKR',
                              fontSize: 26,
                              height: 1.4,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                          const SizedBox(height: 7),
                          Text(
                            post.authorName,
                            style: const TextStyle(
                              fontSize: 13,
                              height: 1.5,
                              color: Color(0xFF646367),
                            ),
                          ),
                          const SizedBox(height: 20),
                          const Divider(height: 1, color: Color(0xFFE7E6E9)),
                          const SizedBox(height: 20),
                          const Text(
                            '지원할 역할',
                            style: TextStyle(
                              fontSize: 14,
                              height: 1.5,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                          const SizedBox(height: 7),
                          FormField<ProjectRole>(
                            initialValue: _selectedRole,
                            validator: (_) => _selectedRole == null
                                ? '지원할 역할을 선택해 주세요.'
                                : null,
                            builder: (field) => Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                if (post.roles.isEmpty)
                                  const Text('등록된 모집 역할이 없어요.')
                                else
                                  Wrap(
                                    spacing: 8,
                                    runSpacing: 8,
                                    children: [
                                      for (final role in post.roles)
                                        ChoiceChip(
                                          label: Text(
                                            role.isFilled
                                                ? '${role.roleName} · 마감'
                                                : role.roleName,
                                          ),
                                          selected: identical(
                                            _selectedRole,
                                            role,
                                          ),
                                          showCheckmark: false,
                                          onSelected:
                                              _sending ||
                                                  role.isFilled ||
                                                  !post.isOpen
                                              ? null
                                              : (_) {
                                                  setState(
                                                    () => _selectedRole = role,
                                                  );
                                                  field.didChange(role);
                                                },
                                          selectedColor: devLinkInk,
                                          backgroundColor: const Color(
                                            0xFFF6F5F7,
                                          ),
                                          labelStyle: TextStyle(
                                            fontSize: 12,
                                            color:
                                                identical(_selectedRole, role)
                                                ? Colors.white
                                                : const Color(0xFF646367),
                                          ),
                                          shape: RoundedRectangleBorder(
                                            borderRadius: BorderRadius.circular(
                                              7,
                                            ),
                                          ),
                                          side: BorderSide.none,
                                        ),
                                    ],
                                  ),
                                if (field.errorText != null)
                                  Padding(
                                    padding: const EdgeInsets.only(top: 8),
                                    child: Text(
                                      field.errorText!,
                                      style: TextStyle(
                                        fontSize: 12,
                                        color: Theme.of(context)
                                            .colorScheme
                                            .error,
                                      ),
                                    ),
                                  ),
                              ],
                            ),
                          ),
                          const SizedBox(height: 20),
                          const Text(
                            '지원 메시지',
                            style: TextStyle(
                              fontSize: 14,
                              height: 1.5,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                          const SizedBox(height: 6),
                          TextFormField(
                            controller: _message,
                            enabled: !_sending && post.isOpen,
                            minLines: 4,
                            maxLines: 10,
                            maxLength: 2000,
                            style: const TextStyle(fontSize: 14, height: 1.6),
                            decoration: InputDecoration(
                              hintText: '관심을 가진 이유나 함께해 본 경험을 적어 주세요.',
                              hintStyle: const TextStyle(
                                fontSize: 14,
                                color: Color(0xFF737277),
                              ),
                              contentPadding: const EdgeInsets.symmetric(
                                horizontal: 14,
                                vertical: 12,
                              ),
                              border: OutlineInputBorder(
                                borderRadius: BorderRadius.circular(12),
                                borderSide: const BorderSide(
                                  color: Color(0xFFDDDCE1),
                                ),
                              ),
                              enabledBorder: OutlineInputBorder(
                                borderRadius: BorderRadius.circular(12),
                                borderSide: const BorderSide(
                                  color: Color(0xFFDDDCE1),
                                ),
                              ),
                            ),
                            validator: (value) =>
                                value == null || value.trim().isEmpty
                                ? '지원 메시지를 입력해 주세요.'
                                : null,
                          ),
                          const SizedBox(height: 20),
                          if (_error != null) ...[
                            Text(
                              _error!,
                              style: TextStyle(
                                fontSize: 14,
                                height: 1.6,
                                color: Theme.of(context).colorScheme.error,
                              ),
                            ),
                            const SizedBox(height: 12),
                          ],
                          FilledButton(
                            onPressed:
                                _sending ||
                                    !post.isOpen ||
                                    !post.roles.any((role) => !role.isFilled)
                                ? null
                                : _submit,
                            style: FilledButton.styleFrom(
                              minimumSize: const Size(0, 54),
                              padding: const EdgeInsets.symmetric(vertical: 15),
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(14),
                              ),
                            ),
                            child: Text(
                              _sending
                                  ? '보내는 중'
                                  : !post.isOpen
                                  ? '모집 마감'
                                  : '지원 보내기',
                              style: const TextStyle(
                                fontSize: 16,
                                fontWeight: FontWeight.w700,
                              ),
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
