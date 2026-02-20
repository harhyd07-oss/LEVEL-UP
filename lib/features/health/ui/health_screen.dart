import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../screens/health_history_screen.dart';
import '../../health_v2/ui/workout_session_screen.dart';
import '../../health_v2/ui/macro_screen.dart';

class HealthScreen extends ConsumerWidget {
  const HealthScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return Scaffold(
      appBar: AppBar(title: const Text('Health')),
      body: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            const Text(
              'Optimize your body performance',
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
            ),

            const SizedBox(height: 32),

            // =========================
            // WORKOUT
            // =========================
            ElevatedButton.icon(
              icon: const Icon(Icons.fitness_center),
              label: const Text('Start Workout'),
              onPressed: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (_) => const WorkoutSessionScreen(),
                  ),
                );
              },
            ),

            const SizedBox(height: 16),

            // =========================
            // MACRO TRACKER
            // =========================
            ElevatedButton.icon(
              icon: const Icon(Icons.restaurant),
              label: const Text('Macro Tracker'),
              onPressed: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(builder: (_) => const MacroScreen()),
                );
              },
            ),

            const SizedBox(height: 32),

            const Text(
              'Workouts and nutrition both contribute to XP and goals.',
              style: TextStyle(color: Colors.grey),
            ),

            const SizedBox(height: 32),

            // =========================
            // HISTORY
            // =========================
            OutlinedButton.icon(
              icon: const Icon(Icons.history),
              label: const Text('View Health History'),
              onPressed: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (_) => const HealthHistoryScreen(),
                  ),
                );
              },
            ),
          ],
        ),
      ),
    );
  }
}
