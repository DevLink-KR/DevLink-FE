import '../../../core/network/api_client.dart';
import 'project_model.dart';

class ProjectApiService {
  ProjectApiService({ApiClient? api}) : _api = api ?? ApiClient();
  final ApiClient _api;

  Future<List<ProjectPost>> fetchProjects() async {
    final response = await _api.get('/api/projects');
    final dynamic rows = response is Map<String, dynamic>
        ? response['content']
        : response;
    if (rows is! List) throw const ApiException('프로젝트 목록 응답 형식을 확인해 주세요.');
    try {
      return rows.map((row) => _project(row as Map<String, dynamic>)).toList();
    } on FormatException {
      throw const ApiException('프로젝트 날짜 형식을 확인해 주세요.');
    } on TypeError {
      throw const ApiException('프로젝트 응답 필드 형식을 확인해 주세요.');
    }
  }

  ProjectPost _project(Map<String, dynamic> json) {
    if (json['id'] == null || json['title'] is! String) {
      throw const ApiException('프로젝트 ID 또는 제목이 없어요.');
    }
    final category = (json['category'] ?? json['type'] ?? '')
        .toString()
        .toLowerCase();
    final type = switch (category) {
      'club' || '동아리' => ProjectType.club,
      'competition' || '교내 대회' => ProjectType.competition,
      'course' || '전공 프로젝트' => ProjectType.course,
      _ => ProjectType.other,
    };
    final owner = json['owner'] as Map<String, dynamic>?;
    final roles = json['positions'] ?? json['roles'] ?? <dynamic>[];
    final skills = json['skills'] ?? json['techStack'] ?? <dynamic>[];
    final techStack = skills is String
        ? skills
              .split(',')
              .map((value) => value.trim())
              .where((value) => value.isNotEmpty)
              .toList()
        : (skills as List).map((value) {
            if (value is String) return value;
            final skill = value as Map<String, dynamic>;
            return (skill['skill'] as Map<String, dynamic>? ?? skill)['name']
                as String;
          }).toList();
    return ProjectPost(
      id: json['id'].toString(),
      title: json['title'] as String,
      type: type,
      description: json['description'] as String? ?? '',
      authorName:
          json['authorName'] as String? ??
          owner?['username'] as String? ??
          '이름 미등록',
      createdAt: _date(json['createdAt']),
      deadline: _date(json['deadline']),
      location: json['location'] as String? ?? '',
      schedule: json['schedule'] as String?,
      techStack: techStack,
      isClosed: json['status'] == 'CLOSED' || json['isClosed'] == true,
      roles: (roles as List).map((value) {
        final role = value as Map<String, dynamic>;
        final code = (role['role'] ?? role['roleName']) as String;
        final label = switch (code) {
          'FRONTEND' => '프론트엔드',
          'BACKEND' => '백엔드',
          'FULLSTACK' => '풀스택',
          'MOBILE' => '앱 개발',
          'AI' => 'AI 개발',
          _ => code,
        };
        return ProjectRole(
          id: role['id']?.toString(),
          description: role['description'] as String?,
          roleName: label,
          requiredCount: (role['capacity'] ?? role['requiredCount']) as int,
          currentCount: role['currentCount'] as int?,
        );
      }).toList(),
    );
  }

  DateTime? _date(dynamic value) =>
      value == null || value == '' ? null : DateTime.parse(value as String);

  Future<bool> createProject({
    required String title,
    required String type,
    required String description,
    required String authorName,
    required String deadline,
    required String location,
    required String techStack,
  }) async {
    await _api.post('/api/projects', {
      'title': title,
      'type': type,
      'description': description,
      'authorName': authorName,
      'schoolName': '우리 학교',
      'deadline': deadline,
      'location': location,
      'techStack': techStack,
    });
    return true;
  }
}
