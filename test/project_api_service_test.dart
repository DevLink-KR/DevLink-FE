import 'dart:convert';

import 'package:devlink/core/network/api_client.dart';
import 'package:devlink/features/home/data/project_api_service.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';

void main() {
  test('프로젝트 엔티티 응답에 토큰을 전송하고 없는 날짜를 생성하지 않는다', () async {
    final client = MockClient((request) async {
      expect(request.url.toString(), 'https://devlink.example/api/projects');
      expect(request.headers['Authorization'], 'Bearer test-firebase-token');
      return http.Response(
        jsonEncode([
          {
            'id': 1,
            'title': 'Test project',
            'category': 'course',
            'status': 'RECRUITING',
            'owner': {'id': 2, 'username': 'Test owner'},
            'positions': [
              {'role': 'MOBILE', 'capacity': 2},
            ],
            'skills': [
              {
                'skill': {'name': 'Dart'},
              },
            ],
          },
        ]),
        200,
      );
    });
    final api = ApiClient(
      client: client,
      baseUrl: 'https://devlink.example/',
      tokenProvider: () async => 'test-firebase-token',
    );
    final posts = await ProjectApiService(api: api).fetchProjects();
    expect(posts.single.authorName, 'Test owner');
    expect(posts.single.createdAt, isNull);
    expect(posts.single.deadline, isNull);
    expect(posts.single.dDayText, '마감일 미지정');
    expect(posts.single.roles.single.roleName, '앱 개발');
    expect(posts.single.roles.single.countLabel, '모집 2명');
    expect(posts.single.techStack, ['Dart']);
  });

  test('기존 목록 응답의 기술 문자열과 마감 상태도 지원한다', () async {
    final api = ApiClient(
      tokenProvider: () async => 'test',
      client: MockClient(
        (_) async => http.Response(
          jsonEncode([
            {
              'id': 3,
              'title': 'Legacy',
              'type': 'club',
              'techStack': 'Dart, Flutter',
              'deadline': '2020-01-01',
            },
          ]),
          200,
        ),
      ),
    );
    final post = (await ProjectApiService(api: api).fetchProjects()).single;
    expect(post.techStack, ['Dart', 'Flutter']);
    expect(post.isOpen, false);
    expect(post.dDayText, '모집 마감');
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
    expect(
      await ProjectApiService(api: api).createProject(
        title: 'Test',
        type: 'club',
        description: 'Test',
        authorName: 'Test',
        deadline: '2027-01-01',
        location: '',
        techStack: '',
      ),
      true,
    );
  });
}
