import '../../home/data/project_model.dart';

class ProjectDraft {
  const ProjectDraft({
    required this.title,
    required this.type,
    required this.deadline,
    required this.roles,
    required this.location,
    required this.description,
  });
  final String title;
  final ProjectType type;
  final DateTime deadline;
  final Set<String> roles;
  final String location;
  final String description;
}
