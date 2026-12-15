import 'package:flutter/material.dart';

import '../data/safety_repository.dart';

class NearbyServicesScreen extends StatelessWidget {
  const NearbyServicesScreen({super.key});

  static const _services = [
    ('Community health clinic', '1.2 km'),
    ('Women\'s support center', '2.4 km'),
    ('Legal aid office', '3.1 km'),
    ('Safe shelter (location withheld)', 'Contact to arrange'),
  ];

  @override
  Widget build(BuildContext context) {
    final repo = SafetyRepository.instance;

    return Scaffold(
      appBar: AppBar(title: const Text('Services near me')),
      body: SafeArea(
        child: ListenableBuilder(
          listenable: repo,
          builder: (context, _) {
            if (!repo.allowNearbyServices) {
              return ListView(
                padding: const EdgeInsets.all(20),
                children: [
                  const Text(
                    'To sort services by distance, SAFE-LINK needs to use '
                    'your location. This is optional and you can turn it '
                    'off in Location settings.',
                  ),
                  const SizedBox(height: 16),
                  FilledButton(
                    onPressed: () => repo.setAllowNearby(true),
                    child: const Text('Allow for nearby services'),
                  ),
                ],
              );
            }

            return ListView(
              padding: const EdgeInsets.all(20),
              children: [
                for (final s in _services)
                  Card(
                    child: ListTile(
                      leading: const Icon(Icons.place_outlined),
                      title: Text(s.$1),
                      subtitle: Text(s.$2),
                    ),
                  ),
                const SizedBox(height: 8),
                Text(
                  'Demonstration data.',
                  style: Theme.of(context).textTheme.bodySmall,
                ),
              ],
            );
          },
        ),
      ),
    );
  }
}
