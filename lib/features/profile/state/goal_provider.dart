import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../data/goal_model.dart';
import 'progress_provider.dart';

/// ===============================
/// STATE
/// ===============================

class GoalState {
  final List<Goal> goals;

  const GoalState({required this.goals});

  factory GoalState.initial() {
    return const GoalState(goals: []);
  }

  List<Goal> get activeGoals =>
      goals.where((g) => !g.isCompleted && !g.isExpired).toList();

  List<Goal> get completedGoals => goals.where((g) => g.isCompleted).toList();

  List<Goal> get expiredGoals => goals.where((g) => g.isExpired).toList();
}

/// ===============================
/// PROVIDER
/// ===============================

final goalProvider = StateNotifierProvider<GoalNotifier, GoalState>(
  (ref) => GoalNotifier(ref),
);

/// ===============================
/// NOTIFIER
/// ===============================

class GoalNotifier extends StateNotifier<GoalState> {
  final Ref ref;

  GoalNotifier(this.ref) : super(GoalState.initial());

  /// Add new goal
  void addGoal(Goal goal) {
    state = GoalState(goals: [...state.goals, goal]);
  }

  /// Update goal progress
  void updateProgress(String goalId, int increment) {
    state = GoalState(
      goals: state.goals.map((goal) {
        if (goal.id == goalId && !goal.isCompleted) {
          final newValue = goal.currentValue + increment;

          final completed = newValue >= goal.targetValue;

          if (completed) {
            _awardBonusXP(goal);
          }

          return goal.copyWith(currentValue: newValue, isCompleted: completed);
        }
        return goal;
      }).toList(),
    );
  }

  /// Internal: Award bonus XP safely
  void _awardBonusXP(Goal goal) {
    // Bonus logic (balanced)
    final bonusXP = goal.targetValue * 2;

    ref.read(progressProvider.notifier).addXP(bonusXP);
  }

  /// Remove goal
  void removeGoal(String goalId) {
    state = GoalState(goals: state.goals.where((g) => g.id != goalId).toList());
  }

  /// Auto-update goals based on category
  void updateFromCategory(GoalCategory category, int value) {
    state = GoalState(
      goals: state.goals.map((goal) {
        if (goal.category == category && !goal.isCompleted && !goal.isExpired) {
          final newValue = goal.currentValue + value;
          final completed = newValue >= goal.targetValue;

          if (completed) {
            _awardBonusXP(goal);
          }

          return goal.copyWith(currentValue: newValue, isCompleted: completed);
        }
        return goal;
      }).toList(),
    );
  }
}
