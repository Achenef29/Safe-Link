import '../models/referral.dart';

const demoReferrals = [
  Referral(
    id: 'REF-001',
    serviceName: 'Community Health Support',
    category: 'Health',
    createdAt: '10 Dec 2026',
    status: ReferralStatus.pending,
    assignedTo: 'Demo Service Provider',
    description: 'Synthetic demonstration referral for health support.',
  ),
  Referral(
    id: 'REF-002',
    serviceName: 'Psychosocial Support Centre',
    category: 'Psychosocial',
    createdAt: '09 Dec 2026',
    status: ReferralStatus.accepted,
    assignedTo: 'Demo Service Provider',
    description: 'Synthetic demonstration referral for psychosocial support.',
  ),
  Referral(
    id: 'REF-003',
    serviceName: 'Legal Aid Information Desk',
    category: 'Legal',
    createdAt: '08 Dec 2026',
    status: ReferralStatus.inProgress,
    assignedTo: 'Demo Case Worker',
    description: 'Synthetic demonstration referral for legal information.',
  ),
];
