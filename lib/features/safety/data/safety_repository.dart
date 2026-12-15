import 'dart:async';

import 'package:flutter/foundation.dart';

import '../models/safety_session.dart';

class TrustedContact {
  const TrustedContact({required this.name, required this.phone});

  final String name;
  final String phone;
}

/// In-memory demo store for safety features. Replace the bodies with API
/// calls when a backend exists; the screens only talk to this class.
class SafetyRepository extends ChangeNotifier {
  SafetyRepository._();

  static final SafetyRepository instance = SafetyRepository._();

  final List<SafetySession> _sessions = [];
  final List<TrustedContact> _contacts = [];
  final Set<int> _completedPlanSteps = {};
  final Map<String, bool> _profileSharing = {
    'Display name': true,
    'Phone number': false,
    'General location': false,
    'Case notes': false,
  };

  Timer? _expiry;
  int _counter = 0;

  bool allowNearbyServices = false;
  bool shareWithCaseWorker = true;
  int defaultShareMinutes = 30;

  List<SafetySession> get sessions => List.unmodifiable(_sessions);
  List<TrustedContact> get contacts => List.unmodifiable(_contacts);
  Set<int> get completedPlanSteps => Set.unmodifiable(_completedPlanSteps);
  Map<String, bool> get profileSharing => Map.unmodifiable(_profileSharing);

  SafetySession? get liveSession {
    SafetySession? found;
    for (final s in _sessions) {
      if (!s.isLive) continue;
      if (s.isEmergency) return s;
      found ??= s;
    }
    return found;
  }

  void startSession(SafetySessionType type, Duration duration) {
    final current = liveSession;
    if (current != null) _end(current);

    final now = DateTime.now();
    _sessions.insert(
      0,
      SafetySession(
        id: 'session-${++_counter}',
        type: type,
        startedAt: now,
        endsAt: now.add(duration),
      ),
    );
    _expiry?.cancel();
    _expiry = Timer(duration, notifyListeners);
    notifyListeners();
  }

  void stopSession(String id) {
    for (final s in _sessions) {
      if (s.id == id) _end(s);
    }
    _expiry?.cancel();
    notifyListeners();
  }

  void acknowledge(String id) {
    for (final s in _sessions) {
      if (s.id == id && s.status == SafetySessionStatus.active) {
        s.status = SafetySessionStatus.acknowledged;
      }
    }
    notifyListeners();
  }

  void _end(SafetySession s) {
    s.status = SafetySessionStatus.ended;
    s.endedAt = DateTime.now();
  }

  void addContact(TrustedContact c) {
    _contacts.add(c);
    notifyListeners();
  }

  void removeContact(TrustedContact c) {
    _contacts.remove(c);
    notifyListeners();
  }

  void togglePlanStep(int index) {
    if (!_completedPlanSteps.add(index)) _completedPlanSteps.remove(index);
    notifyListeners();
  }

  void setProfileSharing(String field, bool value) {
    _profileSharing[field] = value;
    notifyListeners();
  }

  void setAllowNearby(bool v) {
    allowNearbyServices = v;
    notifyListeners();
  }

  void setShareWithCaseWorker(bool v) {
    shareWithCaseWorker = v;
    notifyListeners();
  }

  void setDefaultShareMinutes(int v) {
    defaultShareMinutes = v;
    notifyListeners();
  }
}
