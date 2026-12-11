enum CaseStatus { open, underReview, supportActive, followUp, closed }

enum CasePriority { routine, elevated, urgent }

extension CaseStatusLabel on CaseStatus {
  String get label => switch (this) {
        CaseStatus.open => 'Open',
        CaseStatus.underReview => 'Under review',
        CaseStatus.supportActive => 'Support active',
        CaseStatus.followUp => 'Follow-up',
        CaseStatus.closed => 'Closed',
      };
}

extension CasePriorityLabel on CasePriority {
  String get label => switch (this) {
        CasePriority.routine => 'Routine',
        CasePriority.elevated => 'Elevated',
        CasePriority.urgent => 'Urgent',
      };
}

class CaseRecord {
  const CaseRecord({
    required this.id,
    required this.supportArea,
    required this.openedAt,
    required this.status,
    required this.priority,
    required this.assignedTeam,
    required this.nextFollowUp,
    required this.summary,
  });

  final String id;
  final String supportArea;
  final String openedAt;
  final CaseStatus status;
  final CasePriority priority;
  final String assignedTeam;
  final String nextFollowUp;
  final String summary;

  CaseRecord copyWith({
    CaseStatus? status,
    CasePriority? priority,
  }) {
    return CaseRecord(
      id: id,
      supportArea: supportArea,
      openedAt: openedAt,
      status: status ?? this.status,
      priority: priority ?? this.priority,
      assignedTeam: assignedTeam,
      nextFollowUp: nextFollowUp,
      summary: summary,
    );
  }
}
