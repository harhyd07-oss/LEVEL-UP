import '../../quests/state/quest_performance_provider.dart';

enum BadgeType { consistency, effort, improvement }

class BadgeResult {
  final BadgeType type;
  final String title;
  final String description;

  const BadgeResult({
    required this.type,
    required this.title,
    required this.description,
  });
}

/// ===============================
/// BADGE EVALUATOR
/// ===============================

List<BadgeResult> evaluateBadges(List<QuestPerformance> performances) {
  final List<BadgeResult> badges = [];

  if (performances.isEmpty) return badges;

  // -------------------------------
  // 1️⃣ CONSISTENCY BADGE
  // -------------------------------
  final streakDays = performances
      .where((p) => p.maintainedStreak)
      .map((p) => p.date)
      .toSet()
      .length;

  final skippedCount = performances.where((p) => p.skipped).length;

  if (streakDays >= 5 && skippedCount <= 1) {
    badges.add(
      const BadgeResult(
        type: BadgeType.consistency,
        title: 'Consistency Master',
        description: 'Maintained streak with minimal skips.',
      ),
    );
  }

  // -------------------------------
  // 2️⃣ EFFORT BADGE
  // -------------------------------
  final highEffortCount = performances.where((p) {
    return p.attempts >= 2 || p.timeTaken.inMinutes >= 5;
  }).length;

  if (highEffortCount >= 3) {
    badges.add(
      const BadgeResult(
        type: BadgeType.effort,
        title: 'Never Give Up',
        description: 'Completed quests despite higher effort.',
      ),
    );
  }

  // -------------------------------
  // 3️⃣ IMPROVEMENT BADGE
  // -------------------------------
  if (performances.length >= 4) {
    final sorted = [...performances]
      ..sort((a, b) => a.completedAt.compareTo(b.completedAt));

    final firstAvg =
        sorted
            .take(2)
            .map((p) => p.timeTaken.inMinutes)
            .reduce((a, b) => a + b) /
        2;

    final lastAvg =
        sorted
            .skip(sorted.length - 2)
            .map((p) => p.timeTaken.inMinutes)
            .reduce((a, b) => a + b) /
        2;

    if (lastAvg < firstAvg) {
      badges.add(
        const BadgeResult(
          type: BadgeType.improvement,
          title: 'Getting Stronger',
          description: 'Performance improved over time.',
        ),
      );
    }
  }

  return badges;
}
