import '../../../core/network/api_client.dart';
import '../../../core/models/backend_models.dart';
import '../../projects/data/project_draft.dart';
import 'project_recommendation.dart';
import 'project_model.dart';

class ProjectApiService {
  ProjectApiService({ApiClient? api}) : _api = api ?? ApiClient();
  final ApiClient _api;

  Future<List<ProjectPost>> fetchProjects() async {
    final projects = <ProjectPost>[];
    var totalPages = 1;
    for (var page = 0; page < totalPages; page++) {
      final response = await _api.get('/api/projects?page=$page&size=100');
      if (response is! Map<String, dynamic> ||
          response['content'] is! List ||
          response['totalPages'] is! int) {
        throw const ApiException('프로젝트 목록 응답 형식을 확인해 주세요.');
      }
      totalPages = response['totalPages'] as int;
      projects.addAll(
        (response['content'] as List).map((row) => _project(row)),
      );
    }
    return projects;
  }

  Future<ProjectPost> fetchProject(String id) async =>
      _project(await _api.get('/api/projects/$id'));

  Future<List<ProjectRecommendation>> fetchRecommendations() async {
    final response = await _api.get('/api/projects/recommendations');
    if (response is! List) {
      throw const ApiException('추천 프로젝트 응답 형식을 확인해 주세요.');
    }
    try {
      return response.map((value) {
        final json = value as Map<String, dynamic>;
        return ProjectRecommendation(
          project: _project(json['project']),
          score: json['score'] as int,
          reasons: (json['reasons'] as List).cast<String>(),
        );
      }).toList();
    } on TypeError {
      throw const ApiException('추천 프로젝트 필드 형식을 확인해 주세요.');
    }
  }

  Future<void> create(ProjectDraft draft) async =>
      _api.post('/api/projects', draft.toJson());

  Future<List<ProjectPost>> fetchMine() async {
    final value = await _api.get('/api/users/me/projects');
    if (value is! List) throw const ApiException('내 모집 글 응답 형식을 확인해 주세요.');
    return value.map(_project).toList();
  }

  Future<void> update(String id, ProjectDraft draft) async {
    await _api.patch('/api/projects/$id', draft.toJson());
  }

  Future<void> close(String id) async {
    await _api.patch('/api/projects/$id/status', {'status': 'CLOSED'});
  }

  ProjectPost _project(dynamic value) {
    try {
      final json = value as Map<String, dynamic>;
      final category = json['category'] as String;
      final type = switch (category.toLowerCase()) {
        'club' || '동아리' => ProjectType.club,
        'competition' || '교내 대회' => ProjectType.competition,
        'course' || '전공 프로젝트' || '수업 프로젝트' => ProjectType.course,
        'other' || '자율 프로젝트' => ProjectType.other,
        _ => ProjectType.unknown,
      };
      final skills = (json['skills'] as List)
          .map((entry) => Skill.fromJson(entry as Map<String, dynamic>))
          .toList();
      final status = json['status'] as String;
      if (status != 'OPEN' && status != 'CLOSED') throw const FormatException();
      return ProjectPost(
        id: (json['id'] as int).toString(),
        ownerId: (json['ownerId'] as int).toString(),
        category: category,
        title: json['title'] as String,
        type: type,
        description: json['description'] as String,
        authorName: '',
        createdAt: null,
        deadline: null,
        location: '',
        skills: skills,
        techStack: skills.map((skill) => skill.name).toList(),
        isClosed: status == 'CLOSED',
        roles: (json['positions'] as List).map((entry) {
          final position = entry as Map<String, dynamic>;
          final role = BackendRole.fromCode(position['role'] as String);
          return ProjectRole(
            id: (position['id'] as int).toString(),
            backendRole: role,
            roleName: role.label,
            requiredCount: position['capacity'] as int,
            currentCount: position['accepted'] as int,
          );
        }).toList(),
      );
    } on TypeError {
      throw const ApiException('프로젝트 응답 필드 형식을 확인해 주세요.');
    } on StateError {
      throw const ApiException('프로젝트 모집 역할을 확인해 주세요.');
    } on FormatException {
      throw const ApiException('프로젝트 모집 상태를 확인해 주세요.');
    }
  }
}
