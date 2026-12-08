import '../../../core/models/backend_models.dart';

class ProfileDraft {
  const ProfileDraft({
    this.interest = '',
    this.desiredRole,
    this.skills = const [],
  });
  final String interest;
  final BackendRole? desiredRole;
  final List<Skill> skills;
  Map<String, dynamic> toJson() {
    if (desiredRole == null) throw StateError('희망 역할을 선택해 주세요.');
    return {
      'interest': interest,
      'desiredRole': desiredRole!.code,
      'skillIds': skills.map((skill) => skill.id).toList(),
    };
  }
}

class UserProfile {
  const UserProfile({
    required this.id,
    required this.username,
    required this.name,
    required this.email,
    required this.profile,
  });
  final int id;
  final String username;
  final String name;
  final String email;
  final ProfileDraft profile;
  factory UserProfile.fromJson(Map<String, dynamic> json) => UserProfile(
    id: json['id'] as int,
    username: json['username'] as String,
    name: json['name'] as String,
    email: json['email'] as String,
    profile: ProfileDraft(
      interest: json['interest'] as String? ?? '',
      desiredRole: json['desiredRole'] == null
          ? null
          : BackendRole.fromCode(json['desiredRole'] as String),
      skills: (json['skills'] as List)
          .map((skill) => Skill.fromJson(skill as Map<String, dynamic>))
          .toList(),
    ),
  );
}
