enum SafetySessionType { locationShare, emergency }

enum SafetySessionStatus { active, acknowledged, ended }

class SafetySession {
  SafetySession({
    required this.id,
    required this.type,
    required this.startedAt,
    required this.endsAt,
    this.status = SafetySessionStatus.active,
    this.endedAt,
  });

  final String id;
  final SafetySessionType type;
  final DateTime startedAt;
  final DateTime endsAt;
  SafetySessionStatus status;
  DateTime? endedAt;

  bool get isEmergency => type == SafetySessionType.emergency;

  bool get isLive =>
      status != SafetySessionStatus.ended && endsAt.isAfter(DateTime.now());

  String get typeLabel =>
      isEmergency ? 'Emergency alert' : 'Location sharing';
}
