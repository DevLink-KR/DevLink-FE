import 'package:firebase_auth/firebase_auth.dart';

import '../../../core/models/backend_models.dart';
import '../../../core/network/api_client.dart';
import 'profile_draft.dart';

class ProfileApiService {
  ProfileApiService({ApiClient? api})
    : _api = api ?? ApiClient(),
      _syncApi =
          api ??
          ApiClient(
            tokenProvider: () async =>
                FirebaseAuth.instance.currentUser?.getIdToken(true),
          );
  final ApiClient _api;
  final ApiClient _syncApi;
  Future<UserProfile> sync() async =>
      _profile(await _syncApi.post('/api/auth/sync', {}));
  Future<UserProfile> fetch() async =>
      _profile(await _api.get('/api/users/me'));
  Future<UserProfile> fetchUser(int id) async =>
      _profile(await _api.get('/api/users/$id'));
  Future<UserProfile> update(ProfileDraft profile) async =>
      _profile(await _api.put('/api/users/me', profile.toJson()));
  Future<List<Skill>> skills() async {
    final value = await _api.get('/api/skills');
    if (value is! List) throw const ApiException('기술 목록 응답 형식을 확인해 주세요.');
    return value
        .map((entry) => Skill.fromJson(entry as Map<String, dynamic>))
        .toList();
  }

  UserProfile _profile(dynamic value) {
    try {
      return UserProfile.fromJson(value as Map<String, dynamic>);
    } on TypeError {
      throw const ApiException('프로필 응답 형식을 확인해 주세요.');
    } on StateError {
      throw const ApiException('프로필 역할 정보를 확인해 주세요.');
    }
  }
}
