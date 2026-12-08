import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';

import '../../../app/app_theme.dart';
import '../../../core/network/api_client.dart';
import '../../home/data/project_model.dart';
import '../data/project_draft.dart';

class ProjectCreateScreen extends StatefulWidget {
  const ProjectCreateScreen({super.key, this.onSubmit});
  final Future<void> Function(ProjectDraft draft)? onSubmit;
  @override
  State<ProjectCreateScreen> createState() => _ProjectCreateScreenState();
}

class _ProjectCreateScreenState extends State<ProjectCreateScreen> {
  final _form = GlobalKey<FormState>();
  final _title = TextEditingController();
  final _location = TextEditingController();
  final _description = TextEditingController();
  final Set<String> _roles = {};
  ProjectType? _type;
  DateTime? _deadline;
  bool _saving = false;
  bool _validateRoles = false;
  String? _error;

  @override
  void dispose() {
    _title.dispose();
    _location.dispose();
    _description.dispose();
    super.dispose();
  }

  Future<void> _pickDeadline(FormFieldState<DateTime> field) async {
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    final selected = await showDatePicker(
      context: context,
      initialDate: _deadline == null || _deadline!.isBefore(today)
          ? today
          : _deadline,
      firstDate: today,
      lastDate: DateTime(today.year + 2, today.month, today.day),
    );
    if (!mounted || selected == null) return;
    setState(() => _deadline = selected);
    field.didChange(selected);
  }

  Future<void> _submit() async {
    if (_saving) return;
    setState(() {
      _validateRoles = true;
      _error = null;
    });
    if (!_form.currentState!.validate() || _roles.isEmpty) return;
    if (_deadline!.isBefore(DateUtils.dateOnly(DateTime.now()))) {
      setState(() => _error = '마감일을 오늘 이후로 선택해 주세요.');
      return;
    }
    final submit = widget.onSubmit;
    if (submit == null) {
      setState(() => _error = '모집 글 등록 API가 아직 연결되지 않았어요. 입력한 내용은 유지돼요.');
      return;
    }
    FocusScope.of(context).unfocus();
    setState(() => _saving = true);
    try {
      await submit(
        ProjectDraft(
          title: _title.text.trim(),
          type: _type!,
          deadline: _deadline!,
          roles: Set.unmodifiable(_roles),
          location: _location.text.trim(),
          description: _description.text.trim(),
        ),
      );
      if (!mounted) return;
      ScaffoldMessenger.of(context)
          .showSnackBar(const SnackBar(content: Text('모집 글을 등록했어요.')));
      Navigator.of(context).pop(true);
    } catch (error) {
      if (mounted) {
        setState(
          () => _error = error is ApiException
              ? error.message
              : '등록하지 못했어요. 다시 시도해 주세요.',
        );
      }
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  InputDecoration _decoration(String hint, {Widget? suffix}) => InputDecoration(
    hintText: hint,
    hintStyle: const TextStyle(fontSize: 14, color: Color(0xFF737277)),
    suffixIcon: suffix,
    contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 15),
    border: OutlineInputBorder(
      borderRadius: BorderRadius.circular(12),
      borderSide: const BorderSide(color: Color(0xFFDDDCE1)),
    ),
    enabledBorder: OutlineInputBorder(
      borderRadius: BorderRadius.circular(12),
      borderSide: const BorderSide(color: Color(0xFFDDDCE1)),
    ),
  );

  Widget _field(String label, Widget child) => Padding(
    padding: const EdgeInsets.only(bottom: 14),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text(
          label,
          style: const TextStyle(
            fontFamily: 'NotoSansKR',
            fontSize: 13,
            height: 1.4,
            fontWeight: FontWeight.w700,
          ),
        ),
        const SizedBox(height: 6),
        child,
      ],
    ),
  );

  String? _required(String? value) =>
      value == null || value.trim().isEmpty ? '내용을 입력해 주세요.' : null;

  @override
  Widget build(BuildContext context) => PopScope(
    canPop: !_saving,
    child: Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        title: const Text('팀원 모집'),
        centerTitle: true,
        surfaceTintColor: Colors.transparent,
        scrolledUnderElevation: 0,
        leading: IconButton(
          tooltip: '뒤로',
          onPressed: _saving ? null : () => Navigator.of(context).maybePop(),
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
            child: Form(
              key: _form,
              child: ListView(
                padding: const EdgeInsets.fromLTRB(24, 18, 24, 24),
                keyboardDismissBehavior:
                    ScrollViewKeyboardDismissBehavior.onDrag,
                children: [
                  const Text(
                    '교내 팀원을 모집해요',
                    style: TextStyle(
                      fontFamily: 'NotoSansKR',
                      fontSize: 25,
                      height: 1.4,
                      fontWeight: FontWeight.w700,
                      color: devLinkInk,
                    ),
                  ),
                  const SizedBox(height: 3),
                  const Text(
                    '함께할 팀원에게 프로젝트를 소개해 주세요.',
                    style: TextStyle(
                      fontSize: 13,
                      height: 1.6,
                      color: Color(0xFF646367),
                    ),
                  ),
                  const SizedBox(height: 14),
                  _field(
                    '프로젝트 제목',
                    TextFormField(
                      controller: _title,
                      enabled: !_saving,
                      maxLength: 100,
                      decoration: _decoration('프로젝트 제목을 입력해 주세요'),
                      validator: _required,
                    ),
                  ),
                  LayoutBuilder(
                    builder: (context, constraints) {
                      final children = [
                        _field(
                          '프로젝트 유형',
                          DropdownButtonFormField<ProjectType>(
                            key: const ValueKey('project-type'),
                            isExpanded: true,
                            initialValue: _type,
                            decoration: _decoration('유형 선택'),
                            icon: SvgPicture.asset(
                              'assets/recruitment/down.svg',
                              width: 15,
                              height: 15,
                            ),
                            items: [
                              for (final type in [
                                ProjectType.club,
                                ProjectType.competition,
                                ProjectType.course,
                              ])
                                DropdownMenuItem(
                                  value: type,
                                  child: Text(
                                    type.label,
                                    style: const TextStyle(fontSize: 13),
                                  ),
                                ),
                            ],
                            onChanged: _saving
                                ? null
                                : (value) => setState(() => _type = value),
                            validator: (value) =>
                                value == null ? '유형을 선택해 주세요.' : null,
                          ),
                        ),
                        _field(
                          '모집 마감일',
                          FormField<DateTime>(
                            key: const ValueKey('project-deadline'),
                            validator: (_) =>
                                _deadline == null ? '마감일을 선택해 주세요.' : null,
                            builder: (field) => InkWell(
                              onTap: _saving
                                  ? null
                                  : () => _pickDeadline(field),
                              borderRadius: BorderRadius.circular(12),
                              child: InputDecorator(
                                decoration: _decoration('날짜 선택')
                                    .copyWith(errorText: field.errorText),
                                child: Row(
                                  children: [
                                    Expanded(
                                      child: Text(
                                        _deadline == null
                                            ? '날짜 선택'
                                            : '${_deadline!.year}.${_deadline!.month.toString().padLeft(2, '0')}.${_deadline!.day.toString().padLeft(2, '0')}',
                                        style: const TextStyle(fontSize: 13),
                                      ),
                                    ),
                                    const SizedBox(width: 8),
                                    SvgPicture.asset(
                                      'assets/recruitment/calendar.svg',
                                      width: 15,
                                      height: 15,
                                    ),
                                  ],
                                ),
                              ),
                            ),
                          ),
                        ),
                      ];
                      if (constraints.maxWidth < 340 ||
                          MediaQuery.textScalerOf(context).scale(13) > 18) {
                        return Column(children: children);
                      }
                      return Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Expanded(child: children[0]),
                          const SizedBox(width: 12),
                          Expanded(child: children[1]),
                        ],
                      );
                    },
                  ),
                  _field(
                    '모집 역할',
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Wrap(
                          spacing: 6,
                          runSpacing: 6,
                          children: [
                            for (final role in ['개발', '디자인', '기획', '기타'])
                              FilterChip(
                                label: Text(role),
                                selected: _roles.contains(role),
                                showCheckmark: false,
                                selectedColor: devLinkInk,
                                backgroundColor: const Color(0xFFF6F5F7),
                                labelStyle: TextStyle(
                                  fontSize: 12,
                                  color: _roles.contains(role)
                                      ? Colors.white
                                      : const Color(0xFF646367),
                                ),
                                onSelected: _saving
                                    ? null
                                    : (selected) => setState(() {
                                        if (selected) {
                                          _roles.add(role);
                                        } else {
                                          _roles.remove(role);
                                        }
                                      }),
                              ),
                          ],
                        ),
                        if (_validateRoles && _roles.isEmpty)
                          Text(
                            '모집 역할을 선택해 주세요.',
                            style: TextStyle(
                              fontSize: 12,
                              color: Theme.of(context).colorScheme.error,
                            ),
                          ),
                      ],
                    ),
                  ),
                  _field(
                    '활동 일정·장소',
                    TextFormField(
                      controller: _location,
                      enabled: !_saving,
                      maxLength: 200,
                      decoration: _decoration('활동 일정과 장소를 입력해 주세요'),
                      validator: _required,
                    ),
                  ),
                  _field(
                    '프로젝트 소개',
                    TextFormField(
                      controller: _description,
                      enabled: !_saving,
                      minLines: 3,
                      maxLines: 8,
                      maxLength: 2000,
                      decoration: _decoration('만들고 싶은 것과 필요한 역할을 적어 주세요.'),
                      validator: _required,
                    ),
                  ),
                  if (_error != null)
                    Text(
                      _error!,
                      style: TextStyle(
                        fontSize: 14,
                        height: 1.5,
                        color: Theme.of(context).colorScheme.error,
                      ),
                    ),
                ],
              ),
            ),
          ),
        ),
      ),
      bottomNavigationBar: SafeArea(
        top: false,
        child: DecoratedBox(
          decoration: const BoxDecoration(
            color: Colors.white,
            border: Border(top: BorderSide(color: Color(0xFFE7E6E9))),
          ),
          child: Center(
            heightFactor: 1,
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 720),
              child: Padding(
                padding: const EdgeInsets.fromLTRB(24, 13, 24, 20),
                child: SizedBox(
                  width: double.infinity,
                  child: FilledButton(
                    onPressed: _saving ? null : _submit,
                    style: FilledButton.styleFrom(
                      minimumSize: const Size(0, 54),
                      padding: const EdgeInsets.symmetric(vertical: 15),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(14),
                      ),
                    ),
                    child: Text(
                      _saving ? '등록 중' : '모집 글 올리기',
                      style: const TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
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
