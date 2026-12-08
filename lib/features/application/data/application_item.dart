enum ApplicationStatus {
  pending('검토 중'),
  accepted('수락됨'),
  rejected('거절됨');

  const ApplicationStatus(this.label);
  final String label;
}

class ApplicationItem {
  const ApplicationItem({
    required this.id,
    required this.projectTitle,
    required this.role,
    required this.status,
    this.applicantName = '',
    this.message = '',
  });
  final String id;
  final String projectTitle;
  final String role;
  final ApplicationStatus status;
  final String applicantName;
  final String message;

  ApplicationItem withStatus(ApplicationStatus value) => ApplicationItem(
    id: id,
    projectTitle: projectTitle,
    role: role,
    status: value,
    applicantName: applicantName,
    message: message,
  );
}
