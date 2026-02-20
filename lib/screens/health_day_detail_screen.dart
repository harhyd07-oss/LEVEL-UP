import 'package:flutter/material.dart';

import '../features/health/data/health_history_day.dart';

class HealthDayDetailScreen extends StatelessWidget {
  final HealthHistoryDay day;

  const HealthDayDetailScreen({super.key, required this.day});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('SYSTEM LOG')),
      body: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // SYSTEM header
            const Text(
              'SYSTEM LOG',
              style: TextStyle(
                letterSpacing: 2,
                fontSize: 12,
                color: Color(0xFF00E5FF), // cyan
              ),
            ),

            const SizedBox(height: 8),

            // Date
            Text(
              '${day.date.day}/${day.date.month}/${day.date.year}',
              style: Theme.of(context).textTheme.titleLarge,
            ),

            const SizedBox(height: 12),

            const Divider(color: Color(0xFF1E2545), thickness: 1),

            const SizedBox(height: 24),

            // Workout status
            Row(
              children: [
                Icon(
                  Icons.fitness_center,
                  size: 28,
                  color: day.workoutDone
                      ? const Color(0xFF00E5FF)
                      : Colors.redAccent,
                ),
                const SizedBox(width: 12),
                Text(
                  day.workoutDone ? 'Workout completed' : 'Workout missed',
                  style: const TextStyle(fontSize: 16),
                ),
              ],
            ),

            const SizedBox(height: 20),

            // Meal status
            Row(
              children: [
                Icon(
                  Icons.restaurant,
                  size: 28,
                  color: day.mealLogged
                      ? const Color(0xFF7B61FF)
                      : Colors.redAccent,
                ),
                const SizedBox(width: 12),
                Text(
                  day.mealLogged ? 'Meal logged' : 'Meal missed',
                  style: const TextStyle(fontSize: 16),
                ),
              ],
            ),

            const Spacer(),

            // SYSTEM footer
            const Text(
              'SYSTEM STATUS: STABLE',
              style: TextStyle(
                letterSpacing: 1.5,
                fontSize: 11,
                color: Colors.white54,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
