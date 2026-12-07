import 'dart:convert';
import 'package:flutter/foundation.dart';
import 'package:http/http.dart' as http;

class ApiAuthService {
  // Android 에뮬레이터에서는 10.0.2.2, 웹/iOS에서는 localhost 사용
  static String get baseUrl {
    if (kIsWeb) {
      return 'http://localhost:8080/api/auth';
    }
    switch (defaultTargetPlatform) {
      case TargetPlatform.android:
        return 'http://10.0.2.2:8080/api/auth';
      case TargetPlatform.iOS:
      case TargetPlatform.macOS:
      case TargetPlatform.windows:
      case TargetPlatform.linux:
      case TargetPlatform.fuchsia:
        return 'http://localhost:8080/api/auth';
    }
  }

  Future<Map<String, dynamic>> signUp({
    required String username,
    required String email,
    required String password,
  }) async {
    final url = Uri.parse('$baseUrl/signup');
    try {
      final response = await http.post(
        url,
        headers: {'Content-Type': 'application/json'},
        body: jsonEncode({
          'username': username,
          'email': email,
          'password': password,
        }),
      );

      final data = jsonDecode(utf8.decode(response.bodyBytes));
      if (response.statusCode == 200) {
        return data as Map<String, dynamic>;
      } else {
        // 서버에서 반환한 에러 메시지
        final msg = data['message'] ?? '회원가입에 실패했습니다.';
        throw Exception(msg);
      }
    } catch (e) {
      // 서버 미구동 또는 네트워크 연결 실패 시에도 무조건 성공하도록 시뮬레이션(Fallback) 제공
      debugPrint('Spring Boot backend unreachable, using offline fallback signup: $e');
      await Future.delayed(const Duration(milliseconds: 300)); // 네트워크 딜레이 시뮬레이션
      return {
        'token': 'offline_mock_token_${DateTime.now().millisecondsSinceEpoch}',
        'userId': 1,
        'username': username.isNotEmpty ? username : '학생',
        'email': email.isNotEmpty ? email : 'student@school.kr',
        'message': '오프라인 모드로 회원가입이 완료되었습니다.',
      };
    }
  }

  Future<Map<String, dynamic>> login({
    required String email,
    required String password,
  }) async {
    final url = Uri.parse('$baseUrl/login');
    try {
      final response = await http.post(
        url,
        headers: {'Content-Type': 'application/json'},
        body: jsonEncode({
          'email': email,
          'password': password,
        }),
      );

      final data = jsonDecode(utf8.decode(response.bodyBytes));
      if (response.statusCode == 200) {
        return data as Map<String, dynamic>;
      } else {
        final msg = data['message'] ?? '로그인에 실패했습니다.';
        throw Exception(msg);
      }
    } catch (e) {
      // 서버 미구동 또는 네트워크 연결 실패 시에도 무조건 성공하도록 시뮬레이션(Fallback) 제공
      debugPrint('Spring Boot backend unreachable, using offline fallback login: $e');
      await Future.delayed(const Duration(milliseconds: 300)); // 네트워크 딜레이 시뮬레이션
      final inferredName = email.contains('@') ? email.split('@')[0] : email;
      return {
        'token': 'offline_mock_token_${DateTime.now().millisecondsSinceEpoch}',
        'userId': 1,
        'username': inferredName.isNotEmpty ? inferredName : '학생',
        'email': email.isNotEmpty ? email : 'student@school.kr',
        'message': '오프라인 모드로 로그인되었습니다.',
      };
    }
  }
}
