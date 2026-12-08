import '../../../core/network/api_client.dart';

class ApiAuthService {
  ApiAuthService({ApiClient? api}) : _api = api ?? ApiClient();
  final ApiClient _api;

  Future<Map<String, dynamic>> signUp({
    required String username,
    required String email,
    required String password,
  }) async {
    final result = await _api.post('/api/auth/signup', {
      'username': username,
      'email': email,
      'password': password,
    }, authenticated: false);
    return _response(result);
  }

  Future<Map<String, dynamic>> login({
    required String email,
    required String password,
  }) async {
    final result = await _api.post('/api/auth/login', {
      'email': email,
      'password': password,
    }, authenticated: false);
    return _response(result);
  }

  Map<String, dynamic> _response(dynamic value) {
    if (value is! Map<String, dynamic>) {
      throw const ApiException('인증 응답 형식을 확인해 주세요.');
    }
    return value;
  }
}
