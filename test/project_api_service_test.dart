import 'dart:convert';

import 'package:devlink/core/network/api_client.dart';
import 'package:devlink/features/home/data/project_api_service.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';

void main() {
  test('페이지 응답, 기술 ID와 승인 인원을 백엔드 DTO대로 읽는다', () async {
    final api = ApiClient(
      baseUrl: 'https://devlink.example',
      tokenProvider: () async => 'test-firebase-token',
      client: MockClient((request) async {
        expect(request.url.queryParameters['size'], '100');
        expect(request.headers['Authorization'], 'Bearer test-firebase-token');
        final page = int.parse(request.url.queryParameters['page']!);
        return http.Response(
          jsonEncode({
            'totalPages': 2,
            'content': [
              {
                'id': page + 1,
                'ownerId': 2,
                'title': 'Project',
                'description': 'Description',
                'category': 'course',
                'status': page == 0 ? 'OPEN' : 'CLOSED',
                'positions': [
                  {'id': 3, 'role': 'MOBILE', 'capacity': 2, 'accepted': 1},
                ],
                'skills': [
                  {'id': 4, 'name': 'Dart'},
                ],
              },
            ],
          }),
          200,
        );
      }),
    );
    final posts = await ProjectApiService(api: api).fetchProjects();
    expect(posts.length, 2);
    expect(posts.first.ownerId, '2');
    expect(posts.first.authorName, isEmpty);
    expect(posts.first.createdAt, isNull);
    expect(posts.first.deadline, isNull);
    expect(posts.first.roles.single.countLabel, '1/2명');
    expect(posts.first.skills.single.id, 4);
    expect(posts.first.techStack, ['Dart']);
    expect(posts.last.isClosed, true);
  });

  test('잘못된 모집 필드는 형식 오류를 반환한다', () async {
    final api = ApiClient(
      tokenProvider: () async => 'test',
      client: MockClient(
        (_) async => http.Response(
          jsonEncode({
            'totalPages': 1,
            'content': [
              {'id': 1},
            ],
          }),
          200,
        ),
      ),
    );
    await expectLater(
      ProjectApiService(api: api).fetchProjects(),
      throwsA(isA<ApiException>()),
    );
  });

  test('로그인하지 않은 요청과 서버 인증 실패를 성공으로 처리하지 않는다', () async {
    final unsigned = ApiClient(
      tokenProvider: () async => null,
      client: MockClient((_) async {
        fail('인증 없이 요청하면 안 됩니다.');
      }),
    );
    await expectLater(
      unsigned.get('/api/projects'),
      throwsA(isA<ApiException>().having((e) => e.statusCode, 'status', 401)),
    );
    final rejected = ApiClient(
      tokenProvider: () async => 'expired',
      client: MockClient((_) async => http.Response('', 401)),
    );
    await expectLater(
      rejected.get('/api/projects'),
      throwsA(isA<ApiException>().having((e) => e.statusCode, 'status', 401)),
    );
  });

  test('작성 API는 201 응답도 성공으로 처리한다', () async {
    final api = ApiClient(
      tokenProvider: () async => 'test',
      client: MockClient((request) async {
        expect(request.method, 'POST');
        return http.Response('{}', 201);
      }),
    );
    expect(await api.post('/api/projects', {'title': 'Test'}), isEmpty);
  });

  test('목록 대신 객체가 오면 응답 형식 오류를 반환한다', () async {
    final api = ApiClient(
      tokenProvider: () async => 'test',
      client: MockClient((_) async => http.Response('{}', 200)),
    );
    await expectLater(
      ProjectApiService(api: api).fetchProjects(),
      throwsA(
        isA<ApiException>().having(
          (error) => error.message,
          'message',
          '프로젝트 목록 응답 형식을 확인해 주세요.',
        ),
      ),
    );
  });
}
