import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../state/quest_provider.dart';
import '../data/quest_model.dart';
import '../state/quest_performance_provider.dart';

import '../../profile/state/progress_provider.dart';
import '../../profile/state/goal_provider.dart';
import '../../profile/data/goal_model.dart';
import '../../profile/utils/xp_calculator.dart';

import '../../streaks/state/streak_provider.dart';
import '../../streaks/state/calendar_provider.dart';

class QuestsScreen extends ConsumerWidget {
  const QuestsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final quests = ref.watch(questProvider);
    final xp = ref.watch(progressProvider);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Quests'),
        actions: [
          Padding(
            padding: const EdgeInsets.all(12),
            child: Center(child: Text('XP: $xp')),
          ),
        ],
      ),
      body: quests.isEmpty
          ? const Center(child: Text('No quests yet'))
          : ListView.builder(
              itemCount: quests.length,
              itemBuilder: (context, index) {
                final quest = quests[index];

                return ListTile(
                  title: Text(quest.title),
                  trailing: Checkbox(
                    value: quest.isCompleted,

                    // 🔒 Prevent unchecking
                    onChanged: quest.isCompleted
                        ? null
                        : (value) {
                            if (value != true) return;

                            // 1️⃣ Mark quest completed (once)
                            final completed = ref
                                .read(questProvider.notifier)
                                .setQuestCompleted(quest.id, true);

                            if (!completed) return;

                            // 2️⃣ Create performance object
                            final startedAt = DateTime.now();
                            final completedAt = DateTime.now();

                            final performance = QuestPerformance(
                              questId: quest.id,
                              startedAt: startedAt,
                              completedAt: completedAt,
                              timeTaken: completedAt.difference(startedAt),
                              attempts: 1,
                              skipped: false,
                              maintainedStreak: true,
                              date: DateTime(
                                completedAt.year,
                                completedAt.month,
                                completedAt.day,
                              ),
                            );

                            // 3️⃣ Record performance
                            ref
                                .read(questPerformanceProvider.notifier)
                                .recordPerformanceFromObject(performance);

                            // 4️⃣ Calculate XP
                            final gainedXP = calculateXP(performance);

                            // 5️⃣ Apply XP
                            ref.read(progressProvider.notifier).addXP(gainedXP);

                            // 🆕 6️⃣ AUTO-LINK GOALS (PRODUCTIVITY)
                            ref
                                .read(goalProvider.notifier)
                                .updateFromCategory(
                                  GoalCategory.productivity,
                                  1,
                                );

                            // 7️⃣ Update streak + calendar
                            ref
                                .read(streakProvider.notifier)
                                .markTodayCompleted();

                            ref.read(calendarProvider.notifier).markToday();
                          },
                  ),
                );
              },
            ),
      floatingActionButton: FloatingActionButton(
        onPressed: () {
          ref
              .read(questProvider.notifier)
              .addQuest(
                Quest(
                  id: DateTime.now().toString(),
                  title: 'Sample Quest',
                  difficulty: QuestDifficulty.easy,
                  priority: QuestPriority.low,
                ),
              );
        },
        child: const Icon(Icons.add),
      ),
    );
  }
}
