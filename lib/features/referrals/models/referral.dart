enum ReferralStatus {
  pending,
  accepted,
  inProgress,
  completed,
}

extension ReferralStatusLabel on ReferralStatus {
  String get label {
    switch (this) {
      case ReferralStatus.pending:
        return 'Pending';
      case ReferralStatus.accepted:
        return 'Accepted';
      case ReferralStatus.inProgress:
        return 'In Progress';
      case ReferralStatus.completed:
        return 'Completed';
    }
  }
}

class Referral {
  const Referral({
    required this.id,
    required this.serviceName,
    required this.category,
    required this.createdAt,
    required this.status,
    required this.assignedTo,
    required this.description,
  });

  final String id;
  final String serviceName;
  final String category;
  final String createdAt;
  final ReferralStatus status;
  final String assignedTo;
  final String description;

  Referral copyWith({
    ReferralStatus? status,
  }) {
    return Referral(
      id: id,
      serviceName: serviceName,
      category: category,
      createdAt: createdAt,
      status: status ?? this.status,
      assignedTo: assignedTo,
      description: description,
    );
  }
}
