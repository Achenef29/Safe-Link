import 'package:flutter/material.dart';

import '../data/safety_repository.dart';

class SurvivorProfileScreen extends StatelessWidget {
  const SurvivorProfileScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final repo = SafetyRepository.instance;

    return Scaffold(
      appBar: AppBar(title: const Text('My profile & privacy')),
      body: SafeArea(
        child: ListenableBuilder(
          listenable: repo,
          builder: (context, _) {
            return ListView(
              padding: const EdgeInsets.all(20),
              children: [
                const Text(
                  'Choose which details your case worker can see. '
                  'You can change this at any time.',
                ),
                const SizedBox(height: 12),
                for (final e in repo.profileSharing.entries)
                  SwitchListTile(
                    contentPadding: EdgeInsets.zero,
                    title: Text(e.key),
                    value: e.value,
                    onChanged: (v) => repo.setProfileSharing(e.key, v),
                  ),
              ],
            );
          },
        ),
      ),
    );
  }
}
