import 'package:flutter/material.dart';

import '../../../app/app_theme.dart';
import '../../../core/network/api_client.dart';
import '../data/profile_draft.dart';
import '../../../core/models/backend_models.dart';
import '../../../core/widgets/skill_picker.dart';

class ProfileEditScreen extends StatefulWidget {
  const ProfileEditScreen({
    super.key,
    this.initialProfile,
    this.onSave,
    this.loadSkills,
  });
  final Future<List<Skill>> Function()? loadSkills;
  final ProfileDraft? initialProfile;
  final Future<void> Function(ProfileDraft profile)? onSave;
  @override
  State<ProfileEditScreen> createState() => _ProfileEditScreenState();
}

class _ProfileEditScreenState extends State<ProfileEditScreen> {
  final _form = GlobalKey<FormState>();
  late final TextEditingController _name;
  late final Set<String> _roles;
  late List<Skill> _skills;
  bool _saving = false;
  String? _error;

  @override
  void initState() {
    super.initState();
    _name = TextEditingController(text: widget.initialProfile?.interest ?? '');
    _roles = {
      if (widget.initialProfile?.desiredRole != null)
        widget.initialProfile!.desiredRole!.code,
    };
    _skills = [...?widget.initialProfile?.skills];
  }

  @override
  void dispose() {
    _name.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    if (_saving || !_form.currentState!.validate()) return;
    if (_roles.isEmpty || _name.text.trim().length > 100) {
      setState(() => _error = '희망 역할을 선택하고 관심 분야를 100자 이내로 입력해 주세요.');
      return;
    }
    final save = widget.onSave;
    if (save == null) {
      setState(() => _error = '프로필 저장 API가 아직 연결되지 않았어요. 입력한 내용은 유지돼요.');
      return;
    }
    FocusScope.of(context).unfocus();
    setState(() {
      _saving = true;
      _error = null;
    });
    try {
      await save(
        ProfileDraft(
          interest: _name.text.trim(),
          desiredRole: BackendRole.fromCode(_roles.single),
          skills: List.unmodifiable(_skills),
        ),
      );
      if (!mounted) return;
      ScaffoldMessenger.of(context)
          .showSnackBar(const SnackBar(content: Text('프로필을 저장했어요.')));
      Navigator.of(context).pop(true);
    } catch (error) {
      if (mounted) {
        setState(
          () => _error = error is ApiException
              ? error.message
              : '프로필을 저장하지 못했어요. 다시 시도해 주세요.',
        );
      }
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  InputDecoration _decoration(String hint) => InputDecoration(
    hintText: hint,
    hintStyle: const TextStyle(fontSize: 14, color: Color(0xFF737277)),
    contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 15),
    border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
    enabledBorder: OutlineInputBorder(
      borderRadius: BorderRadius.circular(12),
      borderSide: const BorderSide(color: Color(0xFFDDDCE1)),
    ),
  );
  Widget _section(String title, Widget child) => Padding(
    padding: const EdgeInsets.only(bottom: 24),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text(
          title,
          style: const TextStyle(
            fontFamily: 'NotoSansKR',
            fontSize: 15,
            height: 1.5,
            fontWeight: FontWeight.w700,
          ),
        ),
        const SizedBox(height: 8),
        child,
      ],
    ),
  );

  @override
  Widget build(BuildContext context) => PopScope(
    canPop: !_saving,
    child: Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        title: const Text('프로필 수정'),
        centerTitle: true,
        automaticallyImplyLeading: !_saving,
        surfaceTintColor: Colors.transparent,
        scrolledUnderElevation: 0,
      ),
      body: SafeArea(
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 720),
            child: Form(
              key: _form,
              child: ListView(
                padding: const EdgeInsets.all(24),
                keyboardDismissBehavior:
                    ScrollViewKeyboardDismissBehavior.onDrag,
                children: [
                  const Text(
                    '함께할 팀원에게 나를 소개해요',
                    style: TextStyle(
                      fontFamily: 'NotoSansKR',
                      fontSize: 23,
                      height: 1.4,
                      fontWeight: FontWeight.w700,
                      color: devLinkInk,
                    ),
                  ),
                  const SizedBox(height: 24),
                  _section(
                    '관심 분야',
                    TextFormField(
                      controller: _name,
                      enabled: !_saving,
                      maxLength: 100,
                      decoration: _decoration('관심 분야를 입력해 주세요'),
                    ),
                  ),
                  _section(
                    '학년 · 전공 (선택)',
                    const Text(
                      '입력 기능을 준비하고 있어요.',
                      style: TextStyle(fontSize: 13, color: Color(0xFF646367)),
                    ),
                  ),
                  _section(
                    '희망 역할 (1개)',
                    Wrap(
                      spacing: 8,
                      runSpacing: 8,
                      children: [
                        for (final role in BackendRole.values)
                          FilterChip(
                            label: Text(role.label),
                            selected: _roles.contains(role.code),
                            selectedColor: devLinkAccent.withAlpha(45),
                            onSelected: _saving
                                ? null
                                : (selected) => setState(() {
                                    if (selected) {
                                      _roles.clear();
                                      _roles.add(role.code);
                                    } else {
                                      _roles.remove(role.code);
                                    }
                                  }),
                          ),
                      ],
                    ),
                  ),
                  _section(
                    '보유 기술',
                    SkillPicker(
                      selected: _skills,
                      enabled: !_saving,
                      loadSkills: widget.loadSkills,
                      onChanged: (skills) => setState(() => _skills = skills),
                    ),
                  ),
                  if (_error != null) ...[
                    Text(
                      _error!,
                      style: TextStyle(
                        fontSize: 14,
                        height: 1.6,
                        color: Theme.of(context).colorScheme.error,
                      ),
                    ),
                    const SizedBox(height: 16),
                  ],
                  FilledButton(
                    onPressed: _saving ? null : _save,
                    style: FilledButton.styleFrom(
                      minimumSize: const Size(0, 54),
                      padding: const EdgeInsets.symmetric(vertical: 15),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(14),
                      ),
                    ),
                    child: Text(
                      _saving ? '저장 중' : '변경 내용 저장',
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
