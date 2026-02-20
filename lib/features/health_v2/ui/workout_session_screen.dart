import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'dart:async';
import 'dart:math';

import '../data/workout_session.dart';
import '../data/exercise_entry.dart';
import '../data/set_entry.dart';
import '../state/health_v2_provider.dart';
import '../utils/workout_xp_engine.dart';

class WorkoutSessionScreen extends ConsumerStatefulWidget {
  const WorkoutSessionScreen({super.key});

  @override
  ConsumerState<WorkoutSessionScreen> createState() =>
      _WorkoutSessionScreenState();
}

class _WorkoutSessionScreenState extends ConsumerState<WorkoutSessionScreen> {
  final List<ExerciseEntry> exercises = [];
  late DateTime startTime;
  late Timer timer;
  Duration elapsed = Duration.zero;

  @override
  void initState() {
    super.initState();
    startTime = DateTime.now();
    timer = Timer.periodic(const Duration(seconds: 1), (_) {
      setState(() {
        elapsed = DateTime.now().difference(startTime);
      });
    });
  }

  @override
  void dispose() {
    timer.cancel();
    super.dispose();
  }

  void addExercise() {
    setState(() {
      exercises.add(
        ExerciseEntry(
          id: Random().nextInt(999999).toString(),
          name: "New Exercise",
          sets: [],
          createdAt: DateTime.now(),
        ),
      );
    });
  }

  void addSet(int exerciseIndex) {
    setState(() {
      exercises[exerciseIndex].sets.add(
        SetEntry(
          id: Random().nextInt(999999).toString(),
          reps: 10,
          weight: 20,
          createdAt: DateTime.now(),
        ),
      );
    });
  }

  void finishWorkout() {
    timer.cancel();

    final session = WorkoutSession(
      id: Random().nextInt(999999).toString(),
      startTime: startTime,
      endTime: DateTime.now(),
      exercises: exercises,
      createdAt: DateTime.now(),
    );

    final previousSessions = ref.read(healthV2Provider).workouts;

    final result = WorkoutXPEngine.calculateXP(
      session: session,
      previousSessions: previousSessions,
    );

    // Save workout (this applies XP inside provider)
    ref.read(healthV2Provider.notifier).addWorkoutSession(session);

    // Show PR / XP dialog
    showDialog(
      context: context,
      builder: (_) => AlertDialog(
        title: Text(
          result.isPR ? "🔥 New Personal Record!" : "Workout Complete",
        ),
        content: Text(
          result.isPR
              ? "You earned ${result.xp} XP\n(PR Bonus Included)"
              : "You earned ${result.xp} XP",
        ),
        actions: [
          TextButton(
            onPressed: () {
              Navigator.pop(context); // close dialog
              Navigator.pop(context); // close workout screen
            },
            child: const Text("Nice"),
          ),
        ],
      ),
    );
  }

  double get totalVolume => exercises.fold(0, (sum, e) => sum + e.totalVolume);

  @override
  Widget build(BuildContext context) {
    final minutes = elapsed.inMinutes;
    final seconds = elapsed.inSeconds % 60;

    return Scaffold(
      appBar: AppBar(title: const Text("Workout")),
      body: Column(
        children: [
          const SizedBox(height: 16),

          Text(
            "${minutes.toString().padLeft(2, '0')}:${seconds.toString().padLeft(2, '0')}",
            style: const TextStyle(fontSize: 26, fontWeight: FontWeight.bold),
          ),

          const SizedBox(height: 4),

          Text(
            "Total Volume: ${totalVolume.toStringAsFixed(1)} kg",
            style: const TextStyle(fontSize: 14),
          ),

          const SizedBox(height: 12),
          const Divider(),

          Expanded(
            child: ListView.builder(
              padding: const EdgeInsets.all(16),
              itemCount: exercises.length,
              itemBuilder: (context, index) {
                final exercise = exercises[index];
                final bestVolume = ref
                    .read(healthV2Provider.notifier)
                    .bestVolumeForExercise(exercise.name);

                final lastVolume = ref
                    .read(healthV2Provider.notifier)
                    .lastWorkoutVolume(exercise.name);

                return Container(
                  margin: const EdgeInsets.only(bottom: 20),
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(16),
                    color: Theme.of(
                      context,
                    ).colorScheme.surfaceContainerHighest,
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Expanded(
                            child: TextFormField(
                              initialValue: exercise.name,
                              style: const TextStyle(
                                fontSize: 18,
                                fontWeight: FontWeight.bold,
                              ),
                              decoration: const InputDecoration(
                                border: InputBorder.none,
                              ),
                              onChanged: (value) {
                                exercise.name = value;
                              },
                            ),
                          ),
                          IconButton(
                            icon: const Icon(Icons.delete),
                            onPressed: () {
                              setState(() {
                                exercises.removeAt(index);
                              });
                            },
                          ),
                        ],
                      ),

                      const SizedBox(height: 8),
                      if (bestVolume > 0) ...[
                        Text(
                          "🔥 Best Volume: ${bestVolume.toStringAsFixed(1)} kg",
                          style: const TextStyle(
                            fontSize: 12,
                            color: Colors.orange,
                          ),
                        ),
                      ],

                      if (lastVolume != null) ...[
                        Text(
                          "📅 Last Workout: ${lastVolume.toStringAsFixed(1)} kg",
                          style: const TextStyle(
                            fontSize: 12,
                            color: Colors.grey,
                          ),
                        ),
                      ],

                      const SizedBox(height: 8),

                      const Row(
                        children: [
                          Expanded(
                            child: Text(
                              "Set",
                              style: TextStyle(fontWeight: FontWeight.bold),
                            ),
                          ),
                          Expanded(
                            child: Text(
                              "KG",
                              style: TextStyle(fontWeight: FontWeight.bold),
                            ),
                          ),
                          Expanded(
                            child: Text(
                              "Reps",
                              style: TextStyle(fontWeight: FontWeight.bold),
                            ),
                          ),
                          SizedBox(width: 40),
                        ],
                      ),

                      const SizedBox(height: 6),

                      ...exercise.sets.asMap().entries.map((entry) {
                        final setIndex = entry.key;
                        final set = entry.value;

                        return Row(
                          children: [
                            Expanded(child: Text("${setIndex + 1}")),
                            Expanded(
                              child: TextFormField(
                                initialValue: set.weight.toString(),
                                keyboardType: TextInputType.number,
                                decoration: const InputDecoration(
                                  isDense: true,
                                ),
                                onChanged: (value) {
                                  set.weight = double.tryParse(value) ?? 0;
                                },
                              ),
                            ),
                            Expanded(
                              child: TextFormField(
                                initialValue: set.reps.toString(),
                                keyboardType: TextInputType.number,
                                decoration: const InputDecoration(
                                  isDense: true,
                                ),
                                onChanged: (value) {
                                  set.reps = int.tryParse(value) ?? 0;
                                },
                              ),
                            ),
                            IconButton(
                              icon: const Icon(Icons.close),
                              onPressed: () {
                                setState(() {
                                  exercise.sets.removeAt(setIndex);
                                });
                              },
                            ),
                          ],
                        );
                      }),

                      const SizedBox(height: 8),

                      ElevatedButton(
                        onPressed: () => addSet(index),
                        child: const Text("Add Set"),
                      ),

                      const SizedBox(height: 8),

                      Text(
                        "Exercise Volume: ${exercise.totalVolume.toStringAsFixed(1)} kg",
                      ),
                    ],
                  ),
                );
              },
            ),
          ),
        ],
      ),

      bottomNavigationBar: Padding(
        padding: const EdgeInsets.all(16),
        child: ElevatedButton(
          onPressed: finishWorkout,
          style: ElevatedButton.styleFrom(
            minimumSize: const Size.fromHeight(50),
          ),
          child: const Text("Finish Workout"),
        ),
      ),

      floatingActionButton: FloatingActionButton(
        onPressed: addExercise,
        child: const Icon(Icons.add),
      ),
    );
  }
}
