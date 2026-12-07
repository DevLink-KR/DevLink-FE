import 'package:devlink/features/home/data/project_model.dart';

/// 초기 UI 시각화를 위한 mock 데이터 목록
final List<ProjectPost> mockProjectPosts = [
  ProjectPost(
    id: 'proj-1',
    title: 'DevLink - 개발자 프로젝트 팀원 매칭 플랫폼',
    type: ProjectType.competition,
    description: '소프트웨어 계열 학생과 예비 개발자가 프로젝트에 필요한 팀원을 찾고 자신의 역량에 맞는 프로젝트에 참여할 수 있도록 지원하는 모바일 서비스입니다.',
    authorName: '이재용',
    createdAt: DateTime.now().subtract(const Duration(hours: 3)),
    deadline: DateTime.now().add(const Duration(days: 5)),
    location: '교내 소프트웨어실 / 줌',
    roles: const [
      ProjectRole(roleName: 'Flutter', requiredCount: 2, currentCount: 1),
      ProjectRole(roleName: 'Spring Boot', requiredCount: 1, currentCount: 1),
      ProjectRole(roleName: 'UI/UX 디자이너', requiredCount: 1, currentCount: 1),
    ],
    techStack: const ['Flutter', 'Spring Boot', 'Figma', 'MySQL'],
  ),
  ProjectPost(
    id: 'proj-2',
    title: '교내 캡스톤 디자인 - AI 스마트 캠퍼스 공지 알리미',
    type: ProjectType.course,
    description:
        '학교 홈페이지 공지사항을 실시간으로 수집하고 AI 요약 및 카테고리별 푸시 알림을 제공하는 앱 프로젝트입니다.',
    authorName: '김기중',
    createdAt: DateTime.now().subtract(const Duration(days: 1)),
    deadline: DateTime.now().add(const Duration(days: 2)),
    location: '전공실험실 B',
    roles: const [
      ProjectRole(
        roleName: 'Android (Kotlin)',
        requiredCount: 2,
        currentCount: 1,
      ),
      ProjectRole(roleName: '백엔드 (Node.js)', requiredCount: 1, currentCount: 0),
    ],
    techStack: const ['Kotlin', 'Node.js', 'PyTorch', 'Firebase'],
  ),
  ProjectPost(
    id: 'proj-3',
    title: 'SW 동아리 "CodeCraft" 2026-2학기 신규 프로젝트',
    type: ProjectType.club,
    description: '동아리 내에서 자유 주제로 웹/앱 서비스를 제작하고 전시회에 출품할 신규 팀원을 모집합니다.',
    authorName: '박서준',
    createdAt: DateTime.now().subtract(const Duration(days: 2)),
    deadline: DateTime.now().add(const Duration(days: 7)),
    location: '동아리실 302호',
    roles: const [
      ProjectRole(roleName: '프론트엔드 (React)', requiredCount: 3, currentCount: 1),
      ProjectRole(roleName: '백엔드 (Java)', requiredCount: 2, currentCount: 1),
      ProjectRole(roleName: '기획 / PM', requiredCount: 1, currentCount: 0),
    ],
    techStack: const ['React', 'Spring', 'TypeScript', 'Docker'],
  ),
  ProjectPost(
    id: 'proj-4',
    title: '전국 고교 해커톤 대비 헬스케어 루틴 앱 개발',
    type: ProjectType.competition,
    description: '학생들의 건강한 생활 습관 관리를 돕는 타이머 & 미션 인증 앱 개발 팀원을 구합니다.',
    authorName: '최유진',
    createdAt: DateTime.now().subtract(const Duration(days: 4)),
    deadline: DateTime.now().subtract(const Duration(days: 1)),
    location: '온라인 (디스코드)',
    roles: const [
      ProjectRole(roleName: 'Flutter', requiredCount: 2, currentCount: 2),
      ProjectRole(roleName: '디자이너', requiredCount: 1, currentCount: 1),
    ],
    techStack: const ['Flutter', 'Firebase'],
    isClosed: true,
  ),
];
