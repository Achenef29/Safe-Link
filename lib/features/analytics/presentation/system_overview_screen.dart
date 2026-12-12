import 'package:flutter/material.dart';

import '../../../core/models/user_role.dart';
import '../../user_management/data/user_repository.dart';
import '../../services/data/service_repository.dart';
import '../../services/models/service_record.dart';
import '../../support_requests/data/support_request_repository.dart';
import '../../support_requests/models/support_request.dart';
import '../../case_management/data/demo_cases.dart';
import '../../case_management/models/case_record.dart';
import '../../follow_ups/data/demo_appointments.dart';
import '../../follow_ups/models/follow_up_appointment.dart';

class SystemOverviewScreen extends StatelessWidget {
  const SystemOverviewScreen({super.key, required this.role});

  final UserRole role;

  static const teal = Color(0xFF176B67);
  static const ink = Color(0xFF173A38);

  @override
  Widget build(BuildContext context) {
    if (role != UserRole.administrator) {
      return Scaffold(
        appBar: AppBar(title: const Text('System overview')),
        body: const Center(
          child: Padding(
            padding: EdgeInsets.all(24),
            child: Text(
              'Administrator access is required to view system analytics.',
              textAlign: TextAlign.center,
            ),
          ),
        ),
      );
    }

    return AnimatedBuilder(
      animation: Listenable.merge([
        UserRepository.instance,
        ServiceRepository.instance,
        SupportRequestRepository.instance,
      ]),
      builder: (context, _) {
        final users = UserRepository.instance.users;
        final services = ServiceRepository.instance.services;
        final requests = SupportRequestRepository.instance.requests;
        const cases = demoCases;
        final appointments = demoAppointments;

        final activeUsers = users.where((user) => user.isActive).length;
        final verifiedServices =
            services.where((service) => service.isVerified).length;
        final availableServices = services
            .where((service) =>
                service.availability == ServiceAvailability.available)
            .length;

        final now = DateTime.now();
        final overdueAppointments = appointments.where((appointment) {
          final unfinished =
              appointment.status != AppointmentStatus.completed &&
                  appointment.status != AppointmentStatus.cancelled;
          return unfinished && appointment.scheduledAt.isBefore(now);
        }).length;

        return Scaffold(
          appBar: AppBar(
            title: const Text(
              'System overview',
              style: TextStyle(fontWeight: FontWeight.w800),
            ),
          ),
          body: RefreshIndicator(
            onRefresh: () async {
              await Future<void>.delayed(
                const Duration(milliseconds: 250),
              );
            },
            child: ListView(
              padding: const EdgeInsets.all(20),
              children: [
                Container(
                  padding: const EdgeInsets.all(20),
                  decoration: BoxDecoration(
                    gradient: const LinearGradient(
                      colors: [teal, ink],
                      begin: Alignment.topLeft,
                      end: Alignment.bottomRight,
                    ),
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: const Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Icon(
                        Icons.analytics_outlined,
                        color: Colors.white,
                        size: 32,
                      ),
                      SizedBox(height: 14),
                      Text(
                        'Platform administration',
                        style: TextStyle(
                          color: Colors.white,
                          fontSize: 22,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      SizedBox(height: 6),
                      Text(
                        'A summary of SAFE-LINK demonstration records and activity.',
                        style: TextStyle(
                          color: Colors.white70,
                          height: 1.4,
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 22),
                const _SectionHeading('Platform snapshot'),
                const SizedBox(height: 12),
                GridView.count(
                  crossAxisCount:
                      MediaQuery.sizeOf(context).width > 700 ? 4 : 2,
                  shrinkWrap: true,
                  physics: const NeverScrollableScrollPhysics(),
                  crossAxisSpacing: 12,
                  mainAxisSpacing: 12,
                  childAspectRatio: 1.55,
                  children: [
                    _MetricCard(
                      title: 'Demo accounts',
                      value: users.length,
                      icon: Icons.people_outline,
                      color: teal,
                    ),
                    _MetricCard(
                      title: 'Active accounts',
                      value: activeUsers,
                      icon: Icons.verified_user_outlined,
                      color: Colors.green.shade700,
                    ),
                    _MetricCard(
                      title: 'Services',
                      value: services.length,
                      icon: Icons.medical_services_outlined,
                      color: Colors.blue.shade700,
                    ),
                    _MetricCard(
                      title: 'Verified services',
                      value: verifiedServices,
                      icon: Icons.verified_outlined,
                      color: Colors.deepPurple,
                    ),
                    _MetricCard(
                      title: 'Support requests',
                      value: requests.length,
                      icon: Icons.support_agent_outlined,
                      color: Colors.orange.shade800,
                    ),
                    _MetricCard(
                      title: 'Demo cases',
                      value: cases.length,
                      icon: Icons.folder_outlined,
                      color: Colors.indigo,
                    ),
                    _MetricCard(
                      title: 'Appointments',
                      value: appointments.length,
                      icon: Icons.calendar_month_outlined,
                      color: Colors.teal.shade700,
                    ),
                    _MetricCard(
                      title: 'Overdue follow-ups',
                      value: overdueAppointments,
                      icon: Icons.event_busy_outlined,
                      color: overdueAppointments > 0
                          ? Colors.red.shade700
                          : Colors.green.shade700,
                    ),
                  ],
                ),
                const SizedBox(height: 24),
                _BreakdownSection(
                  title: 'User accounts',
                  subtitle: 'Account status',
                  counts: {
                    'Active': activeUsers,
                    'Inactive': users.length - activeUsers,
                  },
                ),
                _BreakdownSection(
                  title: 'Service directory',
                  subtitle: 'Verification status',
                  counts: {
                    'Verified': verifiedServices,
                    'Pending verification': services.length - verifiedServices,
                    'Available': availableServices,
                    'Limited capacity': services
                        .where((s) =>
                            s.availability == ServiceAvailability.limited)
                        .length,
                    'Unavailable': services
                        .where((s) =>
                            s.availability == ServiceAvailability.unavailable)
                        .length,
                  },
                ),
                _BreakdownSection(
                  title: 'Support requests',
                  subtitle: 'Current request status',
                  counts: {
                    for (final status in SupportRequestStatus.values)
                      status.label:
                          requests.where((r) => r.status == status).length,
                  },
                ),
                _BreakdownSection(
                  title: 'Request priorities',
                  subtitle: 'Support request urgency',
                  counts: {
                    for (final priority in SupportRequestPriority.values)
                      priority.label:
                          requests.where((r) => r.priority == priority).length,
                  },
                ),
                _BreakdownSection(
                  title: 'Case management',
                  subtitle: 'Demonstration case status',
                  counts: {
                    for (final status in CaseStatus.values)
                      status.label:
                          cases.where((c) => c.status == status).length,
                  },
                ),
                _BreakdownSection(
                  title: 'Follow-up appointments',
                  subtitle: 'Demonstration appointment status',
                  counts: {
                    for (final status in AppointmentStatus.values)
                      status.label:
                          appointments.where((a) => a.status == status).length,
                  },
                ),
                const SizedBox(height: 16),
                Container(
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: Colors.amber.withValues(alpha: 0.10),
                    border: Border.all(
                      color: Colors.amber.withValues(alpha: 0.5),
                    ),
                    borderRadius: BorderRadius.circular(14),
                  ),
                  child: const Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Icon(Icons.info_outline, color: Colors.orange),
                      SizedBox(width: 10),
                      Expanded(
                        child: Text(
                          'Demonstration analytics only. These figures use synthetic records, not real platform usage or survivor statistics. User, service and support-request figures update from shared in-memory repositories. Case and appointment figures use the original demo datasets and do not reflect edits made inside those screens. All changes are temporary and reset when the app restarts.',
                          style: TextStyle(height: 1.45),
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 24),
              ],
            ),
          ),
        );
      },
    );
  }
}

class _SectionHeading extends StatelessWidget {
  const _SectionHeading(this.title);

  final String title;

  @override
  Widget build(BuildContext context) {
    return Text(
      title,
      style: Theme.of(context).textTheme.titleLarge?.copyWith(
            color: SystemOverviewScreen.ink,
            fontWeight: FontWeight.bold,
          ),
    );
  }
}

class _MetricCard extends StatelessWidget {
  const _MetricCard({
    required this.title,
    required this.value,
    required this.icon,
    required this.color,
  });

  final String title;
  final int value;
  final IconData icon;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return Card(
      elevation: 0,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(16),
        side: BorderSide(color: color.withValues(alpha: 0.18)),
      ),
      child: Padding(
        padding: const EdgeInsets.all(14),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Icon(icon, color: color, size: 25),
            Text(
              '$value',
              style: Theme.of(context).textTheme.headlineMedium?.copyWith(
                    fontWeight: FontWeight.bold,
                    color: SystemOverviewScreen.ink,
                  ),
            ),
            Text(
              title,
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
              style: Theme.of(context).textTheme.bodySmall?.copyWith(
                    color: Colors.black54,
                  ),
            ),
          ],
        ),
      ),
    );
  }
}

class _BreakdownSection extends StatelessWidget {
  const _BreakdownSection({
    required this.title,
    required this.subtitle,
    required this.counts,
  });

  final String title;
  final String subtitle;
  final Map<String, int> counts;

  @override
  Widget build(BuildContext context) {
    final total = counts.values.fold<int>(0, (sum, value) => sum + value);

    return Card(
      margin: const EdgeInsets.only(bottom: 14),
      elevation: 0,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(16),
        side: BorderSide(color: Colors.grey.shade200),
      ),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              title,
              style: Theme.of(context).textTheme.titleMedium?.copyWith(
                    fontWeight: FontWeight.bold,
                    color: SystemOverviewScreen.ink,
                  ),
            ),
            const SizedBox(height: 3),
            Text(
              subtitle,
              style: Theme.of(context).textTheme.bodySmall?.copyWith(
                    color: Colors.black54,
                  ),
            ),
            const SizedBox(height: 14),
            for (final entry in counts.entries) ...[
              Row(
                children: [
                  Expanded(
                    child: Text(
                      entry.key,
                      style: Theme.of(context).textTheme.bodyMedium,
                    ),
                  ),
                  Text(
                    '${entry.value}',
                    style: const TextStyle(fontWeight: FontWeight.bold),
                  ),
                ],
              ),
              const SizedBox(height: 7),
              ClipRRect(
                borderRadius: BorderRadius.circular(20),
                child: LinearProgressIndicator(
                  value: total == 0 ? 0 : entry.value / total,
                  minHeight: 7,
                  backgroundColor: Colors.grey.shade200,
                  color: SystemOverviewScreen.teal,
                ),
              ),
              const SizedBox(height: 13),
            ],
          ],
        ),
      ),
    );
  }
}
