import 'package:flutter/foundation.dart';

import '../models/service_record.dart';
import 'demo_services.dart';

class ServiceRepository extends ChangeNotifier {
  ServiceRepository._() : _services = List.of(demoServices);

  static final ServiceRepository instance = ServiceRepository._();

  final List<ServiceRecord> _services;

  List<ServiceRecord> get services => List.unmodifiable(_services);

  void save(ServiceRecord service) {
    final index = _services.indexWhere((item) => item.id == service.id);

    if (index == -1) {
      _services.add(service);
    } else {
      _services[index] = service;
    }

    notifyListeners();
  }

  void resetDemoData() {
    _services
      ..clear()
      ..addAll(demoServices);

    notifyListeners();
  }
}
