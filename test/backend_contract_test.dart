import 'package:devlink/features/application/data/application_api_service.dart';
import 'package:devlink/features/application/data/application_item.dart';
import 'package:devlink/features/home/data/project_api_service.dart';

import 'dart:convert';

import 'package:devlink/core/models/backend_models.dart';
import 'package:devlink/core/network/api_client.dart';
import 'package:devlink/features/application/data/project_application.dart';
import 'package:devlink/features/profile/data/profile_api_service.dart';
import 'package:devlink/features/profile/data/profile_draft.dart';
import 'package:devlink/features/projects/data/project_draft.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';

void main() {
  test('등록 요청은 백엔드의 역할 코드·인원·기술 ID만 전달한다', () {
    const draft = ProjectDraft(
      title: '제목',
      category: 'course',
      description: '소개',
      positions: [PositionDraft(role: BackendRole.mobile, capacity: 2)],
      skillIds: [1],
    );
    expect(draft.toJson(), {
      'title': '제목',
      'category': 'course',
      'description': '소개',
      'positions': [
        {'role': 'MOBILE', 'capacity': 2},
      ],
      'skillIds': [1],
    });
    expect(
      const ApplicationDraft(
        projectId: '1',
        positionId: '2',
        roleName: '앱 개발',
      ).toJson(),
      {'positionId': 2},
    );
  });
  test('회원 연결과 프로필 수정은 Firebase 토큰과 실제 DTO를 사용한다', () async {
    final methods = <String>[];
    final api = ApiClient(
      baseUrl: 'https://devlink.example',
      tokenProvider: () async => 'firebase-token',
      client: MockClient((request) async {
        methods.add(request.method);
        expect(request.headers['Authorization'], 'Bearer firebase-token');
        if (request.method == 'PUT') {
          expect(request.url.path, '/api/users/me');
          expect(jsonDecode(request.body), {
            'interest': '앱',
            'desiredRole': 'MOBILE',
            'skillIds': [1],
          });
        } else {
          expect(request.url.path, '/api/auth/sync');
        }
        return http.Response(
          jsonEncode({
            'id': 1,
            'username': 'fb_uid',
            'name': '사용자',
            'email': 'test@example.invalid',
            'interest': '앱',
            'desiredRole': 'MOBILE',
            'skills': [
              {'id': 1, 'name': 'Dart'},
            ],
          }),
          200,
          headers: {'content-type': 'application/json; charset=utf-8'},
        );
      }),
    );
    final service = ProfileApiService(api: api);
    expect((await service.sync()).name, '사용자');
    expect(
      (await service.update(
        const ProfileDraft(
          interest: '앱',
          desiredRole: BackendRole.mobile,
          skills: [Skill(id: 1, name: 'Dart')],
        ),
      )).profile.skills.single.id,
      1,
    );
    expect(methods, ['POST', 'PUT']);
  });
  test('내 모집 글 수정과 마감은 새 PATCH API에 연결된다', () async {
    final calls = <String>[];
    final api = ApiClient(
      baseUrl: 'https://devlink.example',
      tokenProvider: () async => 'test',
      client: MockClient((request) async {
        calls.add('${request.method} ${request.url.path}');
        expect(request.headers['Authorization'], 'Bearer test');
        if (request.method == 'GET') {
          return http.Response(
            jsonEncode([
              {
                'id': 3,
                'ownerId': 1,
                'title': 'Project',
                'description': 'Description',
                'category': 'course',
                'status': 'OPEN',
                'skills': [],
                'positions': [
                  {'id': 4, 'role': 'MOBILE', 'capacity': 2, 'accepted': 0},
                ],
              },
            ]),
            200,
          );
        }
        final body = jsonDecode(request.body) as Map<String, dynamic>;
        if (request.url.path.endsWith('/status')) {
          expect(body, {'status': 'CLOSED'});
        } else {
          expect(body['positions'], [
            {'role': 'MOBILE', 'capacity': 3},
          ]);
        }
        return http.Response('{}', 200);
      }),
    );
    final service = ProjectApiService(api: api);
    expect((await service.fetchMine()).single.id, '3');
    await service.update(
      '3',
      const ProjectDraft(
        title: 'Project',
        category: 'course',
        description: 'Description',
        positions: [PositionDraft(role: BackendRole.mobile, capacity: 3)],
      ),
    );
    await service.close('3');
    expect(calls, [
      'GET /api/users/me/projects',
      'PATCH /api/projects/3',
      'PATCH /api/projects/3/status',
    ]);
  });

  test('받은 지원을 조회하고 프로젝트별 승인 경로를 사용한다', () async {
    var projectCalls = 0;
    final api = ApiClient(
      baseUrl: 'https://devlink.example',
      tokenProvider: () async => 'test',
      client: MockClient((request) async {
        final path = request.url.path;
        if (path == '/api/users/me/received-applications') {
          return http.Response(
            jsonEncode([
              {
                'id': 5,
                'projectId': 3,
                'positionId': 4,
                'userId': 2,
                'status': 'PENDING',
              },
              {
                'id': 6,
                'projectId': 3,
                'positionId': 4,
                'userId': 7,
                'status': 'PENDING',
              },
            ]),
            200,
          );
        }
        if (path == '/api/projects/3') {
          projectCalls++;
          return http.Response(
            jsonEncode({
              'id': 3,
              'ownerId': 1,
              'title': 'Project',
              'description': 'Description',
              'category': 'course',
              'status': 'OPEN',
              'skills': [],
              'positions': [
                {'id': 4, 'role': 'MOBILE', 'capacity': 2, 'accepted': 0},
              ],
            }),
            200,
          );
        }
        if (request.method == 'PUT') {
          expect(path, '/api/projects/3/applications/5/ACCEPTED');
          return http.Response('{}', 200);
        }
        return http.Response(
          jsonEncode({
            'id': 2,
            'username': 'applicant',
            'name': 'Applicant',
            'email': 'applicant@example.invalid',
            'interest': null,
            'desiredRole': null,
            'skills': [],
          }),
          200,
        );
      }),
    );
    final service = ApplicationApiService(api: api);
    final items = await service.load(true);
    expect(items.length, 2);
    expect(items.first.projectTitle, 'Project');
    expect(items.first.applicantName, 'Applicant');
    expect(projectCalls, 1);
    await service.decide('5', ApplicationStatus.accepted);
  });
}
