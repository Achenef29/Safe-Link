import 'package:flutter/material.dart';

import '../../../core/theme/status_colors.dart';
import '../../../shared/widgets/hold_to_confirm_button.dart';
import '../data/safety_repository.dart';
import '../models/safety_session.dart';
import '../safety_format.dart';

class SafetyCenterScreen extends StatefulWidget {
  const SafetyCenterScreen({super.key});

  @override
  State<SafetyCenterScreen> createState() => _SafetyCenterScreenState();
}

class _SafetyCenterScreenState extends State<SafetyCenterScreen> {
  late int minutes = SafetyRepository.instance.defaultShareMinutes;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final repo = SafetyRepository.instance;

    return Scaffold(
      appBar: AppBar(title: const Text('Safety center')),
      body: SafeArea(
        child: ListenableBuilder(
          listenable: repo,
          builder: (context, _) {
            final live = repo.liveSession;

            return ListView(
              padding: const EdgeInsets.all(20),
              children: [
                if (live != null) ...[
                  Card(
                    child: Padding(
                      padding: const EdgeInsets.all(16),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            live.isEmergency
                                ? 'Emergency alert is active'
                                : 'You are sharing your location',
                            style: theme.textTheme.titleMedium,
                          ),
                          const SizedBox(height: 6),
                          Text(formatRemaining(live.endsAt)),
                          if (live.status == SafetySessionStatus.acknowledged)
                            const Padding(
                              padding: EdgeInsets.only(top: 6),
                              child: Text('A case worker has seen your alert.'),
                            ),
                          const SizedBox(height: 12),
                          FilledButton.icon(
                            onPressed: () => repo.stopSession(live.id),
                            icon: const Icon(Icons.stop_circle_outlined),
                            label: const Text('Stop sharing'),
                          ),
                        ],
                      ),
                    ),
                  ),
                ] else ...[
                  Text('Share your location',
                      style: theme.textTheme.titleMedium),
                  const SizedBox(height: 4),
                  const Text(
                    'Choose how long a case worker can see your location. '
                    'You can stop at any time.',
                  ),
                  const SizedBox(height: 12),
                  Wrap(
                    spacing: 8,
                    children: [
                      for (final m in const [15, 30, 60, 120])
                        ChoiceChip(
                          label: Text(m < 60 ? '$m min' : '${m ~/ 60} h'),
                          selected: minutes == m,
                          onSelected: (_) => setState(() => minutes = m),
                        ),
                    ],
                  ),
                  const SizedBox(height: 12),
                  FilledButton.icon(
                    onPressed: () => repo.startSession(
                      SafetySessionType.locationShare,
                      Duration(minutes: minutes),
                    ),
                    icon: const Icon(Icons.my_location_rounded),
                    label: const Text('Start sharing'),
                  ),
                  const SizedBox(height: 24),
                  HoldToConfirmButton(
                    label: 'Send emergency alert',
                    hint: 'Press and hold',
                    onConfirmed: () => repo.startSession(
                      SafetySessionType.emergency,
                      const Duration(hours: 1),
                    ),
                  ),
                ],
                const SizedBox(height: 24),
                Text('What was shared', style: theme.textTheme.titleMedium),
                const SizedBox(height: 8),
                if (repo.sessions.isEmpty)
                  const Text('Nothing has been shared yet.')
                else
                  for (final s in repo.sessions)
                    ListTile(
                      contentPadding: EdgeInsets.zero,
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
                        '${s.isLive ? formatRemaining(s.endsAt) : 'Ended'}',
                      ),
                    ),
                const SizedBox(height: 16),
                Text(
                  'Demonstration only: no real location is collected.',
                  style: theme.textTheme.bodySmall,
                ),
              ],
            );
          },
        ),
      ),
    );
  }
}
