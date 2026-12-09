import 'project_model.dart';

class ProjectRecommendation {
  const ProjectRecommendation({
    required this.project,
    required this.score,
    required this.reasons,
  });

  final ProjectPost project;
  final int score;
  final List<String> reasons;
}
