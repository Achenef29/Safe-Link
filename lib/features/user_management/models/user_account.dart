import '../../../core/models/user_role.dart';

class UserAccount {
  const UserAccount({
    required this.id,
    required this.name,
    required this.email,
    required this.role,
    required this.isActive,
    required this.createdLabel,
  });

  final String id;
  final String name;
  final String email;
  final UserRole role;
  final bool isActive;
  final String createdLabel;

  UserAccount copyWith({
    UserRole? role,
    bool? isActive,
  }) {
    return UserAccount(
      id: id,
      name: name,
      email: email,
      role: role ?? this.role,
      isActive: isActive ?? this.isActive,
      createdLabel: createdLabel,
    );
  }
}
