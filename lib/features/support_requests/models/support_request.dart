enum SupportRequestStatus {
  pending,
  underReview,
  accepted,
  inProgress,
  completed,
  declined,
}

extension SupportRequestStatusLabel on SupportRequestStatus {
  String get label => switch (this) {
        SupportRequestStatus.pending => 'Pending review',
        SupportRequestStatus.underReview => 'Under review',
        SupportRequestStatus.accepted => 'Accepted',
        SupportRequestStatus.inProgress => 'Support in progress',
        SupportRequestStatus.completed => 'Completed',
        SupportRequestStatus.declined => 'Declined',
      };
}

enum SupportRequestPriority { routine, elevated, urgent }

extension SupportRequestPriorityLabel on SupportRequestPriority {
  String get label => switch (this) {
        SupportRequestPriority.routine => 'Routine',
        SupportRequestPriority.elevated => 'Elevated',
        SupportRequestPriority.urgent => 'Urgent',
      };
}

class SupportRequest {
  const SupportRequest({
    required this.id,
    required this.supportCategory,
    required this.description,
    required this.preferredContact,
    required this.preferredTime,
    required this.createdAt,
    required this.status,
    required this.priority,
    required this.assignedTeam,
  });

  final String id;
  final String supportCategory;
  final String description;
  final String preferredContact;
  final String preferredTime;
  final String createdAt;
  final SupportRequestStatus status;
  final SupportRequestPriority priority;
  final String assignedTeam;

  SupportRequest copyWith({
    SupportRequestStatus? status,
    SupportRequestPriority? priority,
    String? assignedTeam,
  }) {
    return SupportRequest(
      id: id,
      supportCategory: supportCategory,
      description: description,
      preferredContact: preferredContact,
      preferredTime: preferredTime,
      createdAt: createdAt,
      status: status ?? this.status,
      priority: priority ?? this.priority,
      assignedTeam: assignedTeam ?? this.assignedTeam,
    );
  }
}
