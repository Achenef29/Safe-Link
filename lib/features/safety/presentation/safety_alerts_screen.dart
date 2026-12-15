import 'package:flutter/material.dart';

import '../../../core/models/user_role.dart';
import '../../../core/theme/status_colors.dart';
import '../data/safety_repository.dart';
import '../models/safety_session.dart';
import '../safety_format.dart';

class SafetyAlertsScreen extends StatelessWidget {
  const SafetyAlertsScreen({super.key, required this.role});

  final UserRole role;

  @override
  Widget build(BuildContext context) {
    final repo = SafetyRepository.instance;

    return Scaffold(
      appBar: AppBar(title: const Text('Safety alerts')),
      body: SafeArea(
        child: ListenableBuilder(
          listenable: repo,
          builder: (context, _) {
            final live = repo.sessions.where((s) => s.isLive).toList();

            return ListView(
              padding: const EdgeInsets.all(20),
              children: [
                Text('Viewing as ${role.label}',
                    style: Theme.of(context).textTheme.bodySmall),
                const SizedBox(height: 12),
                if (live.isEmpty)
                  const Text(
                    'No survivors are sharing their location right now.',
                  )
                else
                  for (final s in live)
                    Card(
                      child: ListTile(
                        leading: Icon(
                          s.isEmergency
                              ? Icons.warning_amber_rounded
                              : Icons.my_location_rounded,
                          color: s.isEmergency
                              ? StatusColors.danger
                              : StatusColors.info,
                        ),
                        title: Text(s.typeLabel),
                        subtitle: Text(
                          'Started ${formatClock(s.startedAt)} - '
                          '${formatRemaining(s.endsAt)}',
                        ),
                        trailing: s.isEmergency &&
                                s.status == SafetySessionStatus.active
                            ? FilledButton(
                                onPressed: () => repo.acknowledge(s.id),
                                child: const Text('Acknowledge'),
                              )
                            : null,
                      ),
                    ),
              ],
            );
          },
        ),
      ),
    );
  }
}
