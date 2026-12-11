enum AppointmentStatus {
  scheduled,
  confirmed,
  completed,
  rescheduled,
  cancelled,
}

enum AppointmentPriority {
  routine,
  elevated,
  urgent,
}

extension AppointmentStatusLabel on AppointmentStatus {
  String get label => switch (this) {
        AppointmentStatus.scheduled => 'Scheduled',
        AppointmentStatus.confirmed => 'Confirmed',
        AppointmentStatus.completed => 'Completed',
        AppointmentStatus.rescheduled => 'Rescheduled',
        AppointmentStatus.cancelled => 'Cancelled',
      };
}

extension AppointmentPriorityLabel on AppointmentPriority {
  String get label => switch (this) {
        AppointmentPriority.routine => 'Routine',
        AppointmentPriority.elevated => 'Elevated',
        AppointmentPriority.urgent => 'Urgent',
      };
}

class FollowUpAppointment {
  const FollowUpAppointment({
    required this.id,
    required this.caseId,
    required this.supportType,
    required this.scheduledAt,
    required this.assignedTeam,
    required this.status,
    required this.priority,
    required this.description,
  });

  final String id;
  final String caseId;
  final String supportType;
  final DateTime scheduledAt;
  final String assignedTeam;
  final AppointmentStatus status;
  final AppointmentPriority priority;
  final String description;

  FollowUpAppointment copyWith({
    DateTime? scheduledAt,
    String? assignedTeam,
    AppointmentStatus? status,
    AppointmentPriority? priority,
  }) {
    return FollowUpAppointment(
      id: id,
      caseId: caseId,
      supportType: supportType,
      scheduledAt: scheduledAt ?? this.scheduledAt,
      assignedTeam: assignedTeam ?? this.assignedTeam,
      status: status ?? this.status,
      priority: priority ?? this.priority,
      description: description,
    );
  }
}
