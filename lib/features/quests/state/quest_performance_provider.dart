import 'package:flutter_riverpod/flutter_riverpod.dart';

/// ===============================
/// MODEL
/// ===============================

class QuestPerformance {
  final String questId;

  // Time related
  final DateTime startedAt;
  final DateTime completedAt;
  final Duration timeTaken;

  // Effort related
  final int attempts;
  final bool skipped;

  // Consistency related
  final bool maintainedStreak;

  // Normalized date (yyyy-mm-dd)
  final DateTime date;

  QuestPerformance({
    required this.questId,
    required this.startedAt,
    required this.completedAt,
    required this.timeTaken,
    required this.attempts,
    required this.skipped,
    required this.maintainedStreak,
    required this.date,
  });
}

/// ===============================
/// STATE
/// ===============================

class QuestPerformanceState {
  final List<QuestPerformance> performances;

  const QuestPerformanceState({required this.performances});

  factory QuestPerformanceState.initial() {
    return const QuestPerformanceState(performances: []);
  }
}

/// ===============================
/// PROVIDER
/// ===============================

final questPerformanceProvider =
    StateNotifierProvider<QuestPerformanceNotifier, QuestPerformanceState>(
      (ref) => QuestPerformanceNotifier(),
    );

/// ===============================
/// NOTIFIER
/// ===============================

class QuestPerformanceNotifier extends StateNotifier<QuestPerformanceState> {
  QuestPerformanceNotifier() : super(QuestPerformanceState.initial());

  /// Call this when a quest is STARTED
  DateTime startQuest() {
    return DateTime.now();
  }

  /// Call this when a quest is COMPLETED or SKIPPED
  /// (kept for backward compatibility / future use)
  void recordPerformance({
    required String questId,
    required DateTime startedAt,
    required int attempts,
    required bool skipped,
    required bool maintainedStreak,
  }) {
    final completedAt = DateTime.now();

    final performance = QuestPerformance(
      questId: questId,
      startedAt: startedAt,
      completedAt: completedAt,
      timeTaken: completedAt.difference(startedAt),
      attempts: attempts,
      skipped: skipped,
      maintainedStreak: maintainedStreak,
      date: DateTime(completedAt.year, completedAt.month, completedAt.day),
    );

    state = QuestPerformanceState(
      performances: [...state.performances, performance],
    );
  }

  /// ✅ REQUIRED METHOD
  /// Used when performance object is already constructed
  void recordPerformanceFromObject(QuestPerformance performance) {
    state = QuestPerformanceState(
      performances: [...state.performances, performance],
    );
  }

  /// Get all performances for a specific quest
  List<QuestPerformance> getPerformancesForQuest(String questId) {
    return state.performances.where((p) => p.questId == questId).toList();
  }

  /// Get performances for a specific day
  List<QuestPerformance> getPerformancesForDay(DateTime day) {
    return state.performances.where((p) {
      return p.date.year == day.year &&
          p.date.month == day.month &&
          p.date.day == day.day;
    }).toList();
  }
}
