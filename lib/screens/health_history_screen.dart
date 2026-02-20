import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../features/health_v2/state/health_v2_provider.dart';
import '../features/health_v2/data/workout_session.dart';
import '../features/health_v2/data/exercise_entry.dart';
import '../features/health_v2/data/set_entry.dart';

import '../widgets/calendar_strip.dart';

class HealthHistoryScreen extends ConsumerWidget {
  const HealthHistoryScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final state = ref.watch(healthV2Provider);
    final sessions = state.workouts.reversed.toList();

    return Scaffold(
      appBar: AppBar(title: const Text('Health History')),
      body: Column(
        children: [
          const CalendarStrip(),
          const Divider(),

          // ===========================
          // SESSION LIST
          // ===========================
          Expanded(
            child: sessions.isEmpty
                ? const Center(
                    child: Text(
                      "No workouts yet.\nStart training.",
                      textAlign: TextAlign.center,
                    ),
                  )
                : ListView.builder(
                    padding: const EdgeInsets.all(16),
                    itemCount: sessions.length,
                    itemBuilder: (_, index) {
                      final session = sessions[index];
                      final duration = session.endTime.difference(
                        session.startTime,
                      );

                      final totalVolume = session.exercises.fold<double>(
                        0,
                        (sum, e) => sum + e.totalVolume,
                      );

                      return Container(
                        margin: const EdgeInsets.only(bottom: 20),
                        decoration: BoxDecoration(
                          borderRadius: BorderRadius.circular(16),
                          boxShadow: [
                            BoxShadow(
                              color: const Color(
                                0xFF7B61FF,
                              ).withValues(alpha: 0.2),
                              blurRadius: 12,
                              spreadRadius: 1,
                            ),
                          ],
                        ),
                        child: Card(
                          margin: EdgeInsets.zero,
                          child: ExpansionTile(
                            tilePadding: const EdgeInsets.all(16),
                            childrenPadding: const EdgeInsets.symmetric(
                              horizontal: 16,
                            ),
                            title: Text(
                              "${session.startTime.day}/${session.startTime.month}/${session.startTime.year}",
                              style: const TextStyle(
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                            subtitle: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                const SizedBox(height: 6),
                                Text("⏱ Duration: ${duration.inMinutes} min"),
                                Text(
                                  "🏋 Volume: ${totalVolume.toStringAsFixed(1)} kg",
                                ),
                                Text(
                                  "💪 Exercises: ${session.exercises.length}",
                                ),
                              ],
                            ),

                            // ===========================
                            // EXPANDED DETAILS
                            // ===========================
                            children: session.exercises.map((exercise) {
                              return Padding(
                                padding: const EdgeInsets.only(bottom: 16),
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      exercise.name,
                                      style: const TextStyle(
                                        fontWeight: FontWeight.bold,
                                        fontSize: 15,
                                      ),
                                    ),
                                    const SizedBox(height: 6),
                                    ...exercise.sets.asMap().entries.map((
                                      entry,
                                    ) {
                                      final setIndex = entry.key;
                                      final set = entry.value;

                                      return Text(
                                        "Set ${setIndex + 1}: "
                                        "${set.weight} kg × ${set.reps}",
                                      );
                                    }),
                                  ],
                                ),
                              );
                            }).toList(),
                          ),
                        ),
                      );
                    },
                  ),
          ),
        ],
      ),
    );
  }
}
