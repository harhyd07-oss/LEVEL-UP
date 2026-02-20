import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../data/workout_session.dart';
import '../data/meal_entry.dart';
import '../data/macro_target.dart';

import '../utils/workout_xp_engine.dart';
import '../utils/macro_xp_engine.dart';

import '../../profile/state/progress_provider.dart';
import '../../profile/state/goal_provider.dart';
import '../../profile/data/goal_model.dart';

class HealthV2State {
  final List<WorkoutSession> workouts;
  final List<MealEntry> meals;
  final MacroTarget macroTarget;
  final DateTime? lastMacroXPDate;

  const HealthV2State({
    required this.workouts,
    required this.meals,
    required this.macroTarget,
    required this.lastMacroXPDate,
  });

  factory HealthV2State.initial() {
    return HealthV2State(
      workouts: const [],
      meals: const [],
      macroTarget: const MacroTarget(
        calories: 2200,
        protein: 120,
        carbs: 250,
        fats: 70,
      ),
      lastMacroXPDate: null,
    );
  }
}

final healthV2Provider = StateNotifierProvider<HealthV2Notifier, HealthV2State>(
  (ref) => HealthV2Notifier(ref),
);

class HealthV2Notifier extends StateNotifier<HealthV2State> {
  final Ref ref;

  HealthV2Notifier(this.ref) : super(HealthV2State.initial());

  // ============================
  // WORKOUT SESSION
  // ============================
  void addWorkoutSession(WorkoutSession session) {
    final previousSessions = state.workouts;

    final result = WorkoutXPEngine.calculateXP(
      session: session,
      previousSessions: previousSessions,
    );

    final xp = result.xp;

    state = HealthV2State(
      workouts: [...state.workouts, session],
      meals: state.meals,
      macroTarget: state.macroTarget,
      lastMacroXPDate: state.lastMacroXPDate,
    );

    ref.read(progressProvider.notifier).addXP(xp);

    ref.read(goalProvider.notifier).updateFromCategory(GoalCategory.health, 1);
  }

  // ============================
  // ADD MEAL ENTRY
  // ============================
  void addMealEntry(MealEntry meal) {
    state = HealthV2State(
      workouts: state.workouts,
      meals: [...state.meals, meal],
      macroTarget: state.macroTarget,
      lastMacroXPDate: state.lastMacroXPDate,
    );

    _checkAndApplyDailyMacroXP();

    ref.read(goalProvider.notifier).updateFromCategory(GoalCategory.health, 1);
  }

  // ============================
  // DAILY MACRO XP
  // ============================
  void _checkAndApplyDailyMacroXP() {
    final today = DateTime.now();
    final normalizedToday = DateTime(today.year, today.month, today.day);

    if (state.lastMacroXPDate != null &&
        state.lastMacroXPDate!.year == normalizedToday.year &&
        state.lastMacroXPDate!.month == normalizedToday.month &&
        state.lastMacroXPDate!.day == normalizedToday.day) {
      return;
    }

    final todayMeals = state.meals.where((meal) {
      return meal.createdAt.year == normalizedToday.year &&
          meal.createdAt.month == normalizedToday.month &&
          meal.createdAt.day == normalizedToday.day;
    }).toList();

    final xp = MacroXPEngine.calculateDailyXP(
      meals: todayMeals,
      target: state.macroTarget,
    );

    if (xp > 0) {
      ref.read(progressProvider.notifier).addXP(xp);

      state = HealthV2State(
        workouts: state.workouts,
        meals: state.meals,
        macroTarget: state.macroTarget,
        lastMacroXPDate: normalizedToday,
      );
    }
  }

  // ============================
  // UPDATE TARGET
  // ============================
  void updateMacroTarget(MacroTarget target) {
    state = HealthV2State(
      workouts: state.workouts,
      meals: state.meals,
      macroTarget: target,
      lastMacroXPDate: state.lastMacroXPDate,
    );
  }

  // ============================
  // 🔥 EXERCISE HISTORY HELPERS
  // ============================

  double bestVolumeForExercise(String name) {
    double best = 0;

    for (final session in state.workouts) {
      for (final exercise in session.exercises) {
        if (exercise.name == name) {
          if (exercise.totalVolume > best) {
            best = exercise.totalVolume;
          }
        }
      }
    }

    return best;
  }

  double? lastWorkoutVolume(String name) {
    if (state.workouts.isEmpty) return null;

    final lastSession = state.workouts.last;

    for (final exercise in lastSession.exercises) {
      if (exercise.name == name) {
        return exercise.totalVolume;
      }
    }

    return null;
  }
}
