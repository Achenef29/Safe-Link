import 'package:flutter/foundation.dart';

import '../models/user_account.dart';
import 'demo_users.dart';

class UserRepository extends ChangeNotifier {
  UserRepository._() : _users = List.of(demoUsers);

  static final UserRepository instance = UserRepository._();

  final List<UserAccount> _users;

  List<UserAccount> get users => List.unmodifiable(_users);

  void update(UserAccount updatedUser) {
    final index = _users.indexWhere((user) => user.id == updatedUser.id);
    if (index == -1) return;

    _users[index] = updatedUser;
    notifyListeners();
  }

  void resetDemoData() {
    _users
      ..clear()
      ..addAll(demoUsers);
    notifyListeners();
  }
}
