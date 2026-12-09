import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';

import '../../../../app/selection_colors.dart';
import '../../data/project_model.dart';
import '../../../../core/models/backend_models.dart';

class HomeFilterBar extends StatelessWidget {
  const HomeFilterBar({
    super.key,
    required this.searchController,
    required this.selectedType,
    required this.selectedRole,
    required this.onTypeSelected,
    required this.onRoleSelected,
    required this.onSearchChanged,
    required this.onSearchClear,
  });
  final TextEditingController searchController;
  final ProjectType? selectedType;
  final String? selectedRole;
  final ValueChanged<ProjectType?> onTypeSelected;
  final ValueChanged<String?> onRoleSelected;
  final ValueChanged<String> onSearchChanged;
  final VoidCallback onSearchClear;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.symmetric(horizontal: 24),
    child: Column(
      children: [
        TextField(
          controller: searchController,
          onChanged: onSearchChanged,
          style: const TextStyle(fontFamily: 'NotoSansKR', fontSize: 14),
          decoration: InputDecoration(
            hintText: '교내 프로젝트, 기술 스택 검색',
            hintStyle: const TextStyle(color: Color(0xFF646367), fontSize: 14),
            filled: true,
            fillColor: const Color(0xFFF6F5F7),
            prefixIcon: Padding(
              padding: const EdgeInsets.all(15),
              child: SvgPicture.asset(
                'assets/home/search.svg',
                width: 19,
                height: 19,
              ),
            ),
            suffixIcon: searchController.text.isEmpty
                ? null
                : IconButton(
                    tooltip: '검색어 지우기',
                    icon: const Icon(Icons.clear, size: 18),
                    onPressed: () {
                      searchController.clear();
                      onSearchClear();
                    },
                  ),
          ),
        ),
        const SizedBox(height: 16),
        SingleChildScrollView(
          scrollDirection: Axis.horizontal,
          child: Row(
            children: [
              for (final role in [
                '전체',
                ...BackendRole.values.map((role) => role.label),
              ])
                Padding(
                  padding: const EdgeInsets.only(right: 7),
                  child: ChoiceChip(
                    label: Text(role),
                    selected: role == (selectedRole ?? '전체'),
                    showCheckmark: false,
                    onSelected: (_) =>
                        onRoleSelected(role == '전체' ? null : role),
                    backgroundColor: Colors.white,
                    labelStyle: SelectionColors.of(context).label(
                      TextStyle(
                        fontFamily: 'NotoSansKR',
                        fontSize: 13,
                        fontWeight: role == (selectedRole ?? '전체')
                            ? FontWeight.w700
                            : FontWeight.w500,
                      ),
                      const Color(0xFF646367),
                    ),
                    padding: const EdgeInsets.symmetric(
                      horizontal: 12,
                      vertical: 10,
                    ),
                    side: SelectionColors.of(context)
                        .border(const BorderSide(color: Color(0xFFE7E6E9))),
                    shape: const StadiumBorder(),
                  ),
                ),
            ],
          ),
        ),
      ],
    ),
  );
}
