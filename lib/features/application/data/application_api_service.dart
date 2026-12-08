import '../../../core/network/api_client.dart';
import '../../home/data/project_api_service.dart';
import '../../home/data/project_model.dart';
import '../../profile/data/profile_api_service.dart';
import '../../profile/data/profile_draft.dart';
import 'application_item.dart';

class ApplicationApiService {
  ApplicationApiService({ApiClient? api}) : _api = api ?? ApiClient() {
    _projects = ProjectApiService(api: _api);
    _profiles = ProfileApiService(api: _api);
  }
  final ApiClient _api;
  late final ProjectApiService _projects;
  late final ProfileApiService _profiles;
  final Map<String, String> _projectIds = {};

  Future<List<ApplicationItem>> load(bool received, {String? projectId}) async {
    final path = !received
        ? '/api/users/me/applications'
        : projectId == null
        ? '/api/users/me/received-applications'
        : '/api/projects/$projectId/applications';
    final response = await _api.get(path);
    if (response is! List) throw const ApiException('지원 내역 응답 형식을 확인해 주세요.');
    final projects = <int, Future<ProjectPost>>{};
    final profiles = <int, Future<UserProfile>>{};
    try {
      return await Future.wait(
        response.map((value) async {
          final json = value as Map<String, dynamic>;
          final id = (json['id'] as int).toString();
          final projectId = json['projectId'] as int;
          final positionId = (json['positionId'] as int).toString();
          final userId = json['userId'] as int;
          final status = ApplicationStatus.values.firstWhere(
            (value) => value.name.toUpperCase() == json['status'],
          );
          final project = await projects.putIfAbsent(
            projectId,
            () => _projects.fetchProject('$projectId'),
          );
          final roles = project.roles.where((role) => role.id == positionId);
          final applicant = received
              ? await profiles.putIfAbsent(
                  userId,
                  () => _profiles.fetchUser(userId),
                )
              : null;
          _projectIds[id] = '$projectId';
          return ApplicationItem(
            id: id,
            projectTitle: project.title,
            role: roles.isEmpty ? '모집 역할 정보 없음' : roles.first.roleName,
            status: status,
            applicantName: applicant?.name ?? '',
          );
        }),
      );
    } on TypeError {
      throw const ApiException('지원 내역 필드 형식을 확인해 주세요.');
    } on StateError {
      throw const ApiException('지원 상태를 확인해 주세요.');
    }
  }

  Future<void> decide(String id, ApplicationStatus status) async {
    final projectId = _projectIds[id];
    if (projectId == null) throw const ApiException('지원 내역을 다시 불러와 주세요.');
    if (status == ApplicationStatus.pending) {
      throw const ApiException('승인 또는 거절을 선택해 주세요.');
    }
    await _api.put(
      '/api/projects/$projectId/applications/$id/${status.name.toUpperCase()}',
      {},
    );
  }
}
