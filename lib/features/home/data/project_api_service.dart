import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:http/http.dart' as http;

import 'project_model.dart';

class ProjectApiService {
  static String get baseUrl {
    if (kIsWeb) {
      return 'http://localhost:8080/api/projects';
    }
    switch (defaultTargetPlatform) {
      case TargetPlatform.android:
        return 'http://10.0.2.2:8080/api/projects';
      case TargetPlatform.iOS:
      case TargetPlatform.macOS:
      case TargetPlatform.windows:
      case TargetPlatform.linux:
      case TargetPlatform.fuchsia:
        return 'http://localhost:8080/api/projects';
    }
  }

  Future<List<ProjectPost>> fetchProjects() async {
    final url = Uri.parse(baseUrl);
    try {
      final response = await http
          .get(url, headers: {'Content-Type': 'application/json'})
          .timeout(const Duration(seconds: 10));
      if (response.statusCode == 200) {
        final List<dynamic> data = jsonDecode(utf8.decode(response.bodyBytes));
        return data.map((json) {
          final typeStr = json['type'] as String? ?? 'competition';
          ProjectType pType = ProjectType.competition;
          if (typeStr == 'club') pType = ProjectType.club;
          if (typeStr == 'course') pType = ProjectType.course;

          final tech = json['techStack'];
          final techList = tech is List
              ? tech.cast<String>()
              : (tech as String? ?? '')
                    .split(',')
                    .where((item) => item.trim().isNotEmpty)
                    .map((item) => item.trim())
                    .toList();

          return ProjectPost(
            id: json['id'].toString(),
            title: json['title'] as String? ?? '제목 없음',
            type: pType,
            description: json['description'] as String? ?? '',
            authorName: json['authorName'] as String? ?? '익명',
            schoolName: json['schoolName'] as String? ?? '우리 학교',
            createdAt: DateTime.parse(json['createdAt'] as String),
            deadline: DateTime.parse(json['deadline'] as String),
            location: json['location'] as String? ?? '',
            roles: (json['roles'] as List<dynamic>? ?? [])
                .map(
                  (role) => ProjectRole(
                    roleName: role['roleName'] as String,
                    requiredCount: role['requiredCount'] as int,
                    currentCount: role['currentCount'] as int? ?? 0,
                  ),
                )
                .toList(),
            isClosed: json['isClosed'] as bool? ?? false,
            techStack: techList,
          );
        }).toList();
      }
    } catch (e) {
      rethrow;
    }
    throw Exception('프로젝트 목록을 불러오지 못했어요.');
  }

  Future<bool> createProject({
    required String title,
    required String type,
    required String description,
    required String authorName,
    required String deadline,
    required String location,
    required String techStack,
  }) async {
    final url = Uri.parse(baseUrl);
    try {
      final response = await http.post(
        url,
        headers: {'Content-Type': 'application/json'},
        body: jsonEncode({
          'title': title,
          'type': type,
          'description': description,
          'authorName': authorName,
          'schoolName': '우리 학교',
          'deadline': deadline,
          'location': location,
          'techStack': techStack,
        }),
      );
      return response.statusCode == 200;
    } catch (e) {
      debugPrint('Failed to create project on backend: $e');
      return false;
    }
  }
}
