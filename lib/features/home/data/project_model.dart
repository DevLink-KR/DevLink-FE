import '../../../core/models/backend_models.dart';

enum ProjectType {
  club('동아리'),
  competition('교내 대회'),
  course('수업 프로젝트'),
  other('자율 프로젝트'),
  unknown('프로젝트');

  final String label;
  const ProjectType(this.label);
}

class ProjectRole {
  final String? id;
  final BackendRole? backendRole;
  final String? description;
  final String roleName;
  final int requiredCount;
  final int? currentCount;

  const ProjectRole({
    this.id,
    this.backendRole,
    this.description,
    required this.roleName,
    required this.requiredCount,
    this.currentCount,
  });

  bool get isFilled =>
      requiredCount <= 0 ||
      (currentCount != null && currentCount! >= requiredCount);

  bool get hasAvailableSeat => currentCount != null && !isFilled;

  String get availabilityLabel {
    final count = currentCount;
    if (count == null) return '모집 $requiredCount명 · 남은 자리 확인 불가';
    final remaining = requiredCount - count;
    return '$count/$requiredCount명 · 남은 자리 ${remaining < 0 ? 0 : remaining}명';
  }

  String get countLabel => currentCount == null
      ? '모집 $requiredCount명'
      : '$currentCount/$requiredCount명';
}

class ProjectPost {
  final String id;
  final String? ownerId;
  final String? category;
  final List<Skill> skills;
  final String title;
  final ProjectType type;
  final String description;
  final String authorName;
  final String schoolName;
  final DateTime? createdAt;
  final DateTime? deadline;
  final String location;
  final String? schedule;
  final List<ProjectRole> roles;
  final List<String> techStack;
  final bool isClosed;

  const ProjectPost({
    required this.id,
    this.ownerId,
    this.category,
    this.skills = const [],
    required this.title,
    required this.type,
    required this.description,
    required this.authorName,
    this.schoolName = '우리 학교',
    required this.createdAt,
    required this.deadline,
    required this.location,
    this.schedule,
    required this.roles,
    required this.techStack,
    this.isClosed = false,
  });

  ProjectPost copyWith({bool? isClosed}) => ProjectPost(
    id: id,
    ownerId: ownerId,
    category: category,
    skills: skills,
    title: title,
    type: type,
    description: description,
    authorName: authorName,
    schoolName: schoolName,
    createdAt: createdAt,
    deadline: deadline,
    location: location,
    schedule: schedule,
    roles: roles,
    techStack: techStack,
    isClosed: isClosed ?? this.isClosed,
  );

  bool get isOpen {
    if (isClosed) return false;
    final now = DateTime.now();
    return deadline == null ||
        !deadline!.isBefore(DateTime(now.year, now.month, now.day));
  }

  String get dDayText {
    if (isClosed) return '모집 마감';
    if (deadline == null) return '마감일 미지정';
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    final target = DateTime(deadline!.year, deadline!.month, deadline!.day);
    final diff = target.difference(today).inDays;

    if (diff < 0) return '모집 마감';
    if (diff == 0) return 'D-DAY';
    return 'D-$diff';
  }
}
