import 'package:flutter/material.dart';

import '../models/backend_models.dart';
import '../../features/profile/data/profile_api_service.dart';

class SkillPicker extends StatefulWidget {
  const SkillPicker({
    super.key,
    required this.selected,
    required this.onChanged,
    this.enabled = true,
    this.loadSkills,
  });
  final List<Skill> selected;
  final ValueChanged<List<Skill>> onChanged;
  final bool enabled;
  final Future<List<Skill>> Function()? loadSkills;
  @override
  State<SkillPicker> createState() => _SkillPickerState();
}

class _SkillPickerState extends State<SkillPicker> {
  late Future<List<Skill>> _skills;
  @override
  void initState() {
    super.initState();
    _skills = _load();
  }

  Future<List<Skill>> _load() =>
      (widget.loadSkills ?? ProfileApiService().skills)();
  @override
  Widget build(BuildContext context) => FutureBuilder<List<Skill>>(
    future: _skills,
    builder: (context, snapshot) {
      if (snapshot.hasError) {
        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text('기술 목록을 불러오지 못했어요.'),
            TextButton(
              onPressed: widget.enabled
                  ? () => setState(() => _skills = _load())
                  : null,
              child: const Text('다시 시도'),
            ),
          ],
        );
      }
      if (!snapshot.hasData) return const LinearProgressIndicator();
      final choices = {
        for (final skill in [...snapshot.data!, ...widget.selected])
          skill.id: skill,
      };
      if (choices.isEmpty) return const Text('등록된 기술이 없어요.');
      return Wrap(
        spacing: 8,
        runSpacing: 8,
        children: [
          for (final skill in choices.values)
            FilterChip(
              label: Text(skill.name),
              selected: widget.selected.any((value) => value.id == skill.id),
              onSelected: !widget.enabled
                  ? null
                  : (selected) {
                      final values = widget.selected
                          .where((value) => value.id != skill.id)
                          .toList();
                      if (selected) {
                        if (values.length >= 50) return;
                        values.add(skill);
                      }
                      widget.onChanged(values);
                    },
            ),
        ],
      );
    },
  );
}
