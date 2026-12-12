import '../../../core/models/user_role.dart';
import '../models/user_account.dart';

const demoUsers = <UserAccount>[
  UserAccount(
    id: 'USR-001',
    name: 'Demo Survivor',
    email: 'survivor@example.demo',
    role: UserRole.survivor,
    isActive: true,
    createdLabel: 'Demo account',
  ),
  UserAccount(
    id: 'USR-002',
    name: 'Demo Health Provider',
    email: 'provider@example.demo',
    role: UserRole.serviceProvider,
    isActive: true,
    createdLabel: 'Demo account',
  ),
  UserAccount(
    id: 'USR-003',
    name: 'Demo Case Worker',
    email: 'caseworker@example.demo',
    role: UserRole.caseWorker,
    isActive: true,
    createdLabel: 'Demo account',
  ),
  UserAccount(
    id: 'USR-004',
    name: 'Demo Administrator',
    email: 'admin@example.demo',
    role: UserRole.administrator,
    isActive: true,
    createdLabel: 'Demo account',
  ),
  UserAccount(
    id: 'USR-005',
    name: 'Sample Provider',
    email: 'sample.provider@example.demo',
    role: UserRole.serviceProvider,
    isActive: false,
    createdLabel: 'Demo account',
  ),
  UserAccount(
    id: 'USR-006',
    name: 'Sample Case Worker',
    email: 'sample.worker@example.demo',
    role: UserRole.caseWorker,
    isActive: true,
    createdLabel: 'Demo account',
  ),
];
