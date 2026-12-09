import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';

import '../../../app/app_theme.dart';
import '../../../core/network/api_client.dart';
import '../../home/data/project_model.dart';
import '../data/project_draft.dart';
import '../../../core/models/backend_models.dart';
import '../../../core/widgets/skill_picker.dart';

class ProjectCreateScreen extends StatefulWidget {
  const ProjectCreateScreen({
    super.key,
    this.onSubmit,
    this.initialProject,
    this.loadSkills,
  });
  final Future<List<Skill>> Function()? loadSkills;
  final ProjectPost? initialProject;
  final Future<void> Function(ProjectDraft draft)? onSubmit;
  @override
  State<ProjectCreateScreen> createState() => _ProjectCreateScreenState();
}

class _ProjectCreateScreenState extends State<ProjectCreateScreen> {
  final _form = GlobalKey<FormState>();
  final _title = TextEditingController();
  final _description = TextEditingController();
  final Set<String> _roles = {};
  ProjectType? _type;
  final Map<String, int> _capacities = {};
  List<Skill> _skills = [];
  bool _saving = false;
  bool _validateRoles = false;
  String? _error;

  bool get _editing => widget.initialProject != null;

  @override
  void initState() {
    super.initState();
    final post = widget.initialProject;
    if (post != null) {
      _title.text = post.title;
      _description.text = post.description;
      _type = post.type;
      _skills = [...post.skills];
      for (final role in post.roles) {
        if (role.backendRole != null) {
          _roles.add(role.backendRole!.code);
          _capacities[role.backendRole!.code] = role.requiredCount;
        }
      }
    }
  }

  @override
  void dispose() {
    _title.dispose();
    _description.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    if (_saving) return;
    setState(() {
      _validateRoles = true;
      _error = null;
    });
    if (!_form.currentState!.validate() || _roles.isEmpty) return;
    if (_type == null ||
        _title.text.trim().isEmpty ||
        _description.text.trim().isEmpty) {
      setState(() => _error = '필수 항목을 모두 입력해 주세요.');
      return;
    }
    final submit = widget.onSubmit;
    if (submit == null) {
      setState(
        () => _error = _editing
            ? '모집 글 수정 API가 아직 연결되지 않았어요. 입력한 내용은 유지돼요.'
            : '모집 글 등록 API가 아직 연결되지 않았어요. 입력한 내용은 유지돼요.',
      );
      return;
    }
    FocusScope.of(context).unfocus();
    setState(() => _saving = true);
    try {
      await submit(
        ProjectDraft(
          title: _title.text.trim(),
          category: _editing && _type == widget.initialProject?.type
              ? widget.initialProject!.category ?? _type!.name
              : _type!.name,
          positions: [
            for (final role in _roles)
              PositionDraft(
                role: BackendRole.fromCode(role),
                capacity: _capacities[role] ?? 1,
              ),
          ],
          skillIds: _skills.map((skill) => skill.id).toList(),
          description: _description.text.trim(),
        ),
      );
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(_editing ? '모집 글을 수정했어요.' : '모집 글을 등록했어요.')),
      );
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

  InputDecoration _decoration(String hint, {Widget? suffix}) =>
      InputDecoration(hintText: hint, suffixIcon: suffix);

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

  List<String> get _guideItems => switch (_type) {
    ProjectType.competition => [
      '대회명 및 주제',
      '참가 목적',
      '준비 기간 및 대회 일정',
      '모집 역할 및 필요한 기술',
      '기대하는 결과물',
    ],
    ProjectType.course => [
      '수업명 및 과제 주제',
      '프로젝트 목표',
      '과제 제출 일정',
      '필요한 역할 분담',
      '필수 구현 요구사항',
    ],
    ProjectType.club => [
      '동아리 및 프로젝트 소개',
      '주요 활동 내용',
      '활동 기간 및 일정',
      '모집 대상 및 역할',
      '기대하는 활동 결과',
    ],
    ProjectType.other => [
      '프로젝트 소개 및 기획 배경',
      '해결하고자 하는 문제',
      '주요 기능 및 기술 스택',
      '예상 개발 기간',
      '모집 역할 및 협업 방식',
    ],
    _ => const [],
  };

  Future<void> _applyGuideTemplate() async {
    final template = _guideItems.map((item) => '$item\n').join('\n');
    if (_description.text.trim().isNotEmpty) {
      final replace = await showDialog<bool>(
        context: context,
        builder: (context) => AlertDialog(
          title: const Text('작성한 내용을 바꿀까요?'),
          content: const Text('템플릿을 적용하면 현재 작성한 소개가 대체돼요.'),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context, false),
              child: const Text('취소'),
            ),
            FilledButton(
              onPressed: () => Navigator.pop(context, true),
              child: const Text('바꾸기'),
            ),
          ],
        ),
      );
      if (replace != true || !mounted) return;
    }
    _description.text = template;
  }

  @override
  Widget build(BuildContext context) => PopScope(
    canPop: !_saving,
    child: Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        title: Text(_editing ? '모집 글 수정' : '팀원 모집'),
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
                  Text(
                    _editing ? '모집 정보를 수정해요' : '교내 팀원을 모집해요',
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
                          ProjectType.other,
                          if (_type == ProjectType.unknown) ProjectType.unknown,
                        ])
                          DropdownMenuItem(
                            value: type,
                            child: Text(
                              type.label,
                              style: TextStyle(
                                fontSize: 13,
                                color: !_saving && type == _type
                                    ? Theme.of(context).colorScheme.primary
                                    : null,
                                fontWeight: type == _type
                                    ? FontWeight.w700
                                    : null,
                              ),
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
                    '대면 가능 여부 · 활동 시간',
                    const Text(
                      '입력 기능을 준비하고 있어요.',
                      style: TextStyle(fontSize: 13, color: Color(0xFF646367)),
                    ),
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
                            for (final role in BackendRole.values)
                              FilterChip(
                                label: Text(role.label),
                                selected: _roles.contains(role.code),
                                showCheckmark: false,
                                backgroundColor: const Color(0xFFF6F5F7),
                                onSelected: _saving
                                    ? null
                                    : (selected) => setState(() {
                                        if (selected) {
                                          _roles.add(role.code);
                                          _capacities.putIfAbsent(
                                            role.code,
                                            () => 1,
                                          );
                                        } else {
                                          _roles.remove(role.code);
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
                  for (final code in _roles)
                    _field(
                      '${BackendRole.fromCode(code).label} 모집 인원',
                      DropdownButtonFormField<int>(
                        initialValue: _capacities[code] ?? 1,
                        isExpanded: true,
                        items: [
                          for (var count = 1; count <= 100; count++)
                            DropdownMenuItem(
                              value: count,
                              child: Text(
                                '$count명',
                                style: TextStyle(
                                  fontWeight: count == (_capacities[code] ?? 1)
                                      ? FontWeight.w700
                                      : null,
                                  color:
                                      !_saving &&
                                          count == (_capacities[code] ?? 1)
                                      ? Theme.of(context).colorScheme.primary
                                      : null,
                                ),
                              ),
                            ),
                        ],
                        onChanged: _saving
                            ? null
                            : (value) =>
                                  setState(() => _capacities[code] = value!),
                      ),
                    ),
                  _field(
                    '필요 기술',
                    SkillPicker(
                      selected: _skills,
                      enabled: !_saving,
                      loadSkills: widget.loadSkills,
                      onChanged: (skills) => setState(() => _skills = skills),
                    ),
                  ),
                  if (_guideItems.isNotEmpty)
                    ExpansionTile(
                      title: Text('${_type!.label} 작성 가이드'),
                      subtitle: const Text('소개에 담으면 좋은 내용을 확인해 보세요.'),
                      childrenPadding: const EdgeInsets.fromLTRB(16, 0, 16, 12),
                      children: [
                        for (final item in _guideItems)
                          ListTile(
                            dense: true,
                            contentPadding: EdgeInsets.zero,
                            leading: const Icon(Icons.check_circle_outline),
                            title: Text(item),
                          ),
                        Text(
                          '예시: ${_guideItems.first}을 소개하고, ${_guideItems.last}을 함께 적어 보세요.',
                        ),
                        Align(
                          alignment: Alignment.centerRight,
                          child: TextButton(
                            onPressed: _saving ? null : _applyGuideTemplate,
                            child: const Text('템플릿 적용'),
                          ),
                        ),
                      ],
                    ),
                  _field(
                    '프로젝트 소개',
                    TextFormField(
                      controller: _description,
                      enabled: !_saving,
                      minLines: 3,
                      maxLines: 8,
                      maxLength: 10000,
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
                      _saving
                          ? '저장 중'
                          : _editing
                          ? '수정 내용 저장'
                          : '모집 글 올리기',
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
