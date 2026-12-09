import 'dart:async';
import 'dart:convert';

import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/foundation.dart';
import 'package:http/http.dart' as http;

class ApiException implements Exception {
  const ApiException(this.message, {this.statusCode});
  final String message;
  final int? statusCode;
  @override
  String toString() => message;
}

class UnauthorizedApiEvent {
  const UnauthorizedApiEvent(this.userId);

  final String? userId;
}

class ApiClient {
  ApiClient({
    this.client,
    Future<String?> Function()? tokenProvider,
    String? baseUrl,
  }) : _tokenProvider = tokenProvider ?? _firebaseToken,
       _baseUrl = baseUrl ?? defaultBaseUrl;

  final http.Client? client;
  final Future<String?> Function() _tokenProvider;
  final String _baseUrl;

  static final StreamController<UnauthorizedApiEvent> _unauthorizedController =
      StreamController<UnauthorizedApiEvent>.broadcast(sync: true);

  static Stream<UnauthorizedApiEvent> get unauthorizedResponses =>
      _unauthorizedController.stream;

  static String? _currentFirebaseUserId() {
    try {
      return FirebaseAuth.instance.currentUser?.uid;
    } catch (_) {
      return null;
    }
  }

  static String get defaultBaseUrl {
    const configured = String.fromEnvironment('API_BASE_URL');
    if (configured.isNotEmpty) return configured;
    return !kIsWeb && defaultTargetPlatform == TargetPlatform.android
        ? 'http://10.0.2.2:8080'
        : 'http://localhost:8080';
  }

  static Future<String?> _firebaseToken() =>
      FirebaseAuth.instance.currentUser?.getIdToken() ?? Future.value();

  Future<dynamic> get(String path) => _request('GET', path);

  Future<dynamic> post(
    String path,
    Map<String, dynamic> body, {
    bool authenticated = true,
  }) => _request('POST', path, body: body, authenticated: authenticated);

  Future<dynamic> put(String path, Map<String, dynamic> body) =>
      _request('PUT', path, body: body);

  Future<dynamic> patch(String path, Map<String, dynamic> body) =>
      _request('PATCH', path, body: body);

  Future<dynamic> _request(
    String method,
    String path, {
    Map<String, dynamic>? body,
    bool authenticated = true,
  }) async {
    final requestUserId = authenticated ? _currentFirebaseUserId() : null;
    final base = Uri.parse(_baseUrl);
    if (!base.hasAuthority ||
        !['http', 'https'].contains(base.scheme) ||
        base.hasQuery ||
        base.hasFragment) {
      throw const ApiException('API_BASE_URL에 올바른 서버 주소를 설정해 주세요.');
    }
    final url = Uri.parse('${_baseUrl.replaceFirst(RegExp(r'/+$'), '')}$path');
    final headers = {
      'Accept': 'application/json',
      if (body != null) 'Content-Type': 'application/json',
    };
    if (authenticated) {
      final token = await _tokenProvider();
      if (token == null || token.isEmpty) {
        throw const ApiException('로그인이 필요해요.', statusCode: 401);
      }
      headers['Authorization'] = 'Bearer $token';
    }
    final requestClient = client ?? http.Client();
    try {
      final request = http.Request(method, url)..headers.addAll(headers);
      if (body != null) request.body = jsonEncode(body);
      final response = await http.Response.fromStream(
        await requestClient.send(request).timeout(const Duration(seconds: 10)),
      ).timeout(const Duration(seconds: 10));
      if (response.statusCode < 200 || response.statusCode >= 300) {
        final serverMessage = _errorMessage(response.bodyBytes);
        if (response.statusCode == 401 && authenticated) {
          _unauthorizedController.add(UnauthorizedApiEvent(requestUserId));
        }
        final message = switch (response.statusCode) {
          401 => '로그인이 만료됐어요. 다시 로그인해 주세요.',
          403 => '이 작업을 수행할 권한이 없어요.',
          404 => '서버에서 요청한 API를 찾지 못했어요.',
          _ => serverMessage ?? '서버 요청에 실패했어요. 잠시 후 다시 시도해 주세요.',
        };
        throw ApiException(message, statusCode: response.statusCode);
      }
      if (response.bodyBytes.isEmpty) return null;
      return jsonDecode(utf8.decode(response.bodyBytes));
    } on TimeoutException {
      throw const ApiException('서버 응답이 늦어요. 다시 시도해 주세요.');
    } on http.ClientException {
      throw const ApiException('서버에 연결하지 못했어요. 서버 주소와 연결 상태를 확인해 주세요.');
    } on FormatException {
      throw const ApiException('서버 응답 형식을 확인해 주세요.');
    } finally {
      if (client == null) requestClient.close();
    }
  }

  String? _errorMessage(List<int> bodyBytes) {
    if (bodyBytes.isEmpty) return null;
    try {
      final body = jsonDecode(utf8.decode(bodyBytes));
      if (body is Map<String, dynamic>) {
        final detail = body['detail'];
        if (detail is String && detail.trim().isNotEmpty) return detail.trim();
        final message = body['message'];
        if (message is String && message.trim().isNotEmpty) {
          return message.trim();
        }
      }
    } on FormatException {
      return null;
    }
    return null;
  }
}
