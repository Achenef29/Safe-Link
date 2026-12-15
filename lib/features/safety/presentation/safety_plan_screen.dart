import 'package:flutter/material.dart';

import '../data/safety_repository.dart';

class SafetyPlanScreen extends StatelessWidget {
  const SafetyPlanScreen({super.key});

  static const _steps = [
    'Identify a safe place you can go quickly',
    'Keep important documents and a spare phone charger together',
    'Choose someone you trust to call in an emergency',
    'Agree a code word with a trusted person',
    'Know the nearest clinic or support center',
  ];

  @override
  Widget build(BuildContext context) {
    final repo = SafetyRepository.instance;

    return Scaffold(
      appBar: AppBar(title: const Text('Safety plan')),
      body: SafeArea(
        child: ListenableBuilder(
          listenable: repo,
          builder: (context, _) {
            final done = repo.completedPlanSteps;

            return ListView(
              padding: const EdgeInsets.all(20),
              children: [
                const Text(
                  'Go at your own pace. Tick what you have thought about. '
                  'Nothing here is shared unless you choose to.',
                ),
                const SizedBox(height: 12),
                for (var i = 0; i < _steps.length; i++)
                  CheckboxListTile(
                    contentPadding: EdgeInsets.zero,
                    value: done.contains(i),
                    title: Text(_steps[i]),
                    onChanged: (_) => repo.togglePlanStep(i),
                  ),
              ],
            );
          },
        ),
      ),
    );
  }
}
