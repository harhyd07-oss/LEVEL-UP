import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../state/progress_provider.dart';
import '../../../core/xp/level_utils.dart';
import '../../../core/xp/reward_utils.dart';

import '../../quests/state/quest_performance_provider.dart';
import '../utils/badge_evaluator.dart';

import '../state/goal_provider.dart';
import 'add_goal_screen.dart';

class ProfileScreen extends ConsumerWidget {
  const ProfileScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    // ===============================
    // XP + LEVEL LOGIC
    // ===============================
    final xp = ref.watch(progressProvider);

    final level = calculateLevel(xp);
    final reward = rewardForLevel(level);
    final xpToNext = xpForNextLevel(xp);

    final currentLevelStartXp = totalXpToReachLevel(level);
    final xpIntoLevel = xp - currentLevelStartXp;
    final xpForThisLevel = xpRequiredForLevel(level);

    final progress = xpForThisLevel == 0 ? 0.0 : xpIntoLevel / xpForThisLevel;

    // ===============================
    // BADGE LOGIC
    // ===============================
    final performances = ref.watch(questPerformanceProvider).performances;

    final badges = evaluateBadges(performances);

    // ===============================
    // GOAL LOGIC
    // ===============================
    final goalState = ref.watch(goalProvider);

    return Scaffold(
      appBar: AppBar(title: const Text('Profile')),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(24),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // ===============================
            // LEVEL SECTION
            // ===============================
            Text(
              'Level $level',
              style: const TextStyle(fontSize: 32, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 16),

            LinearProgressIndicator(
              value: progress.clamp(0.0, 1.0),
              minHeight: 10,
            ),
            const SizedBox(height: 8),

            Text(
              '$xpIntoLevel / $xpForThisLevel XP',
              style: const TextStyle(fontSize: 14),
            ),
            Text(
              '$xpToNext XP to next level',
              style: const TextStyle(fontSize: 14),
            ),

            const SizedBox(height: 24),

            Text('Total XP: $xp', style: const TextStyle(color: Colors.grey)),

            const SizedBox(height: 32),

            const Text(
              'Complete quests and health actions to level up.',
              style: TextStyle(color: Colors.grey),
            ),

            // ===============================
            // LEVEL REWARD
            // ===============================
            if (reward != null) ...[
              const SizedBox(height: 32),
              const Text(
                'Unlocked Reward',
                style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 8),
              Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(color: Colors.orange),
                ),
                child: Text(reward, style: const TextStyle(fontSize: 20)),
              ),
            ],

            // ===============================
            // BADGES SECTION
            // ===============================
            const SizedBox(height: 40),
            const Text(
              'Badges Earned',
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 12),

            if (badges.isEmpty)
              const Text(
                'No badges yet. Keep pushing.',
                style: TextStyle(color: Colors.grey),
              )
            else
              Wrap(
                spacing: 12,
                runSpacing: 12,
                children: badges.map((badge) {
                  return Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 16,
                      vertical: 12,
                    ),
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(color: Colors.deepPurpleAccent),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Text(
                          badge.title,
                          style: const TextStyle(fontWeight: FontWeight.bold),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          badge.description,
                          style: const TextStyle(
                            fontSize: 12,
                            color: Colors.grey,
                          ),
                        ),
                      ],
                    ),
                  );
                }).toList(),
              ),

            // ===============================
            // GOALS SECTION
            // ===============================
            const SizedBox(height: 40),
            const Text(
              'Goals',
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 12),

            if (goalState.goals.isEmpty)
              const Text('No goals yet.', style: TextStyle(color: Colors.grey))
            else
              Column(
                children: goalState.goals.map((goal) {
                  return Card(
                    margin: const EdgeInsets.only(bottom: 12),
                    child: ListTile(
                      title: Text(goal.title),
                      subtitle: Text(
                        'Progress: ${goal.currentValue}/${goal.targetValue}',
                      ),
                      trailing: goal.isCompleted
                          ? const Icon(Icons.check_circle, color: Colors.green)
                          : goal.isExpired
                          ? const Icon(Icons.cancel, color: Colors.red)
                          : IconButton(
                              icon: const Icon(Icons.add),
                              onPressed: () {
                                ref
                                    .read(goalProvider.notifier)
                                    .updateProgress(goal.id, 1);
                              },
                            ),
                    ),
                  );
                }).toList(),
              ),

            const SizedBox(height: 16),

            SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                onPressed: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(builder: (_) => const AddGoalScreen()),
                  );
                },
                child: const Text('Add Goal'),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
