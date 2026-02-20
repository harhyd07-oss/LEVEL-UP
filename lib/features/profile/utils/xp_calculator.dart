import '../../quests/state/quest_performance_provider.dart';

int calculateXP(QuestPerformance performance) {
  int xp = 5; // base XP

  // Effort bonus
  if (performance.attempts == 1) {
    xp += 3;
  } else if (performance.attempts == 2) {
    xp += 2;
  } else {
    xp += 1;
  }

  // Speed bonus
  final minutes = performance.timeTaken.inMinutes;
  if (minutes >= 5) {
    xp += 3;
  } else if (minutes >= 2 && minutes < 5) {
    xp += 2;
  } else {
    xp += 1;
  }

  // Consistency bonus
  if (performance.maintainedStreak) {
    xp += 3;
  }

  // Skip penalty
  if (performance.skipped) {
    xp -= 10;
  }

  // Safety net
  if (xp < 0) xp = 0;

  return xp;
}
