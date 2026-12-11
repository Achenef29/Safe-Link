import '../models/case_record.dart';

const demoCases = [
  CaseRecord(
    id: 'CASE-001',
    supportArea: 'Health and wellbeing',
    openedAt: '10 Dec 2026',
    status: CaseStatus.supportActive,
    priority: CasePriority.elevated,
    assignedTeam: 'Demo Support Team A',
    nextFollowUp: '15 Dec 2026',
    summary: 'Synthetic demonstration record for coordinated health support.',
  ),
  CaseRecord(
    id: 'CASE-002',
    supportArea: 'Psychosocial support',
    openedAt: '09 Dec 2026',
    status: CaseStatus.underReview,
    priority: CasePriority.routine,
    assignedTeam: 'Demo Support Team B',
    nextFollowUp: '16 Dec 2026',
    summary: 'Synthetic demonstration record for psychosocial support.',
  ),
  CaseRecord(
    id: 'CASE-003',
    supportArea: 'Legal information',
    openedAt: '08 Dec 2026',
    status: CaseStatus.followUp,
    priority: CasePriority.urgent,
    assignedTeam: 'Demo Support Team A',
    nextFollowUp: '12 Dec 2026',
    summary: 'Synthetic demonstration record for legal information.',
  ),
  CaseRecord(
    id: 'CASE-004',
    supportArea: 'Shelter information',
    openedAt: '07 Dec 2026',
    status: CaseStatus.open,
    priority: CasePriority.routine,
    assignedTeam: 'Demo Support Team C',
    nextFollowUp: '17 Dec 2026',
    summary: 'Synthetic demonstration record for accommodation information.',
  ),
];
