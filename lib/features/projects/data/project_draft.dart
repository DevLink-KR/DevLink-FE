import '../../../core/models/backend_models.dart';

class PositionDraft {
  const PositionDraft({required this.role, required this.capacity});
  final BackendRole role;
  final int capacity;
  Map<String, dynamic> toJson() => {'role': role.code, 'capacity': capacity};
}

class ProjectDraft {
  const ProjectDraft({
    required this.title,
    required this.category,
    required this.description,
    required this.positions,
    this.skillIds = const [],
  });
  final String title;
  final String category;
  final String description;
  final List<PositionDraft> positions;
  final List<int> skillIds;
  Map<String, dynamic> toJson() => {
    'title': title,
    'description': description,
    'category': category,
    'skillIds': skillIds,
    'positions': positions.map((position) => position.toJson()).toList(),
  };
}
