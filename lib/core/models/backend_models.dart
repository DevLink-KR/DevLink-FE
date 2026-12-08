enum BackendRole {
  frontend('FRONTEND', '프론트엔드'),
  backend('BACKEND', '백엔드'),
  fullstack('FULLSTACK', '풀스택'),
  mobile('MOBILE', '앱 개발'),
  ai('AI', 'AI 개발');

  const BackendRole(this.code, this.label);
  final String code;
  final String label;
  static BackendRole fromCode(String code) =>
      values.firstWhere((role) => role.code == code);
}

class Skill {
  const Skill({required this.id, required this.name});
  final int id;
  final String name;
  factory Skill.fromJson(Map<String, dynamic> json) =>
      Skill(id: json['id'] as int, name: json['name'] as String);
}
