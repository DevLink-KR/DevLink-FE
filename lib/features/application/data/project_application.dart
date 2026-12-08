import '../../home/data/project_model.dart';

class ProjectApplicationArguments {
  const ProjectApplicationArguments({required this.project, this.initialRole});
  final ProjectPost project;
  final ProjectRole? initialRole;
}

class ApplicationDraft {
  const ApplicationDraft({
    required this.projectId,
    required this.positionId,
    required this.roleName,
  });
  final String projectId;
  final String positionId;
  final String roleName;
  Map<String, dynamic> toJson() => {'positionId': int.parse(positionId)};
}
