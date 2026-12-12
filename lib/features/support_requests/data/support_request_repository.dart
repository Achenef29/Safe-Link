import 'package:flutter/foundation.dart';

import '../models/support_request.dart';

class SupportRequestRepository extends ChangeNotifier {
  SupportRequestRepository._();

  static final SupportRequestRepository instance = SupportRequestRepository._();

  final List<SupportRequest> _requests = [];

  List<SupportRequest> get requests => List.unmodifiable(_requests);

  void add(SupportRequest request) {
    _requests.insert(0, request);
    notifyListeners();
  }

  void update(SupportRequest request) {
    final index = _requests.indexWhere((item) => item.id == request.id);
    if (index == -1) return;

    _requests[index] = request;
    notifyListeners();
  }
}
