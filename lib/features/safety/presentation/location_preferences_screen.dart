import 'package:flutter/material.dart';

import '../data/safety_repository.dart';

class LocationPreferencesScreen extends StatelessWidget {
  const LocationPreferencesScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final repo = SafetyRepository.instance;

    return Scaffold(
      appBar: AppBar(title: const Text('Location settings')),
      body: SafeArea(
        child: ListenableBuilder(
          listenable: repo,
          builder: (context, _) {
            return ListView(
              padding: const EdgeInsets.all(20),
              children: [
                SwitchListTile(
                  contentPadding: EdgeInsets.zero,
                  title: const Text('Use location for nearby services'),
                  subtitle: const Text('Off unless you turn it on'),
                  value: repo.allowNearbyServices,
                  onChanged: repo.setAllowNearby,
                ),
                SwitchListTile(
                  contentPadding: EdgeInsets.zero,
                  title: const Text('Let my case worker see shared locations'),
                  value: repo.shareWithCaseWorker,
                  onChanged: repo.setShareWithCaseWorker,
                ),
                const SizedBox(height: 12),
                const Text('Default sharing time'),
                const SizedBox(height: 8),
                Wrap(
                  spacing: 8,
                  children: [
                    for (final m in const [15, 30, 60, 120])
                      ChoiceChip(
                        label: Text(m < 60 ? '$m min' : '${m ~/ 60} h'),
                        selected: repo.defaultShareMinutes == m,
                        onSelected: (_) => repo.setDefaultShareMinutes(m),
                      ),
                  ],
                ),
              ],
            );
          },
        ),
      ),
    );
  }
}
