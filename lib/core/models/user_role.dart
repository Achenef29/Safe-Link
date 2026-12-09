enum UserRole {
  survivor,
  serviceProvider,
  caseWorker,
  administrator,
}

extension UserRoleExtension on UserRole {
  String get label {
    switch (this) {
      case UserRole.survivor:
        return 'Survivor';
      case UserRole.serviceProvider:
        return 'Service Provider';
      case UserRole.caseWorker:
        return 'Case Worker';
      case UserRole.administrator:
        return 'Administrator';
    }
  }

  String get description {
    switch (this) {
      case UserRole.survivor:
        return 'Find support and access available services.';
      case UserRole.serviceProvider:
        return 'Manage services and referral requests.';
      case UserRole.caseWorker:
        return 'Coordinate cases and follow-up activities.';
      case UserRole.administrator:
        return 'Manage users and oversee the platform.';
    }
  }

  String get dashboardTitle {
    switch (this) {
      case UserRole.survivor:
        return 'Your support space';
      case UserRole.serviceProvider:
        return 'Provider workspace';
      case UserRole.caseWorker:
        return 'Case management';
      case UserRole.administrator:
        return 'Administration';
    }
  }
}
