import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../data/workout_model.dart';
import '../data/meal_model.dart';

import '../../profile/state/progress_provider.dart';
import '../../profile/state/goal_provider.dart';
import '../../profile/data/goal_model.dart';

import '../../streaks/state/streak_provider.dart';
import '../../streaks/state/calendar_provider.dart';

import '../../../services/hive_service.dart';
import '../data/health_history_day.dart';

class HealthState {
  final List<Workout> workouts;
  final List<Meal> meals;

  const HealthState({required this.workouts, required this.meals});

  HealthState.initial()
    : workouts = HiveService.getWorkouts()
          .map(
            (w) => Workout(
              id: w['id'],
              type: WorkoutType.values[w['type']],
              durationMinutes: w['durationMinutes'],
              date: DateTime.parse(w['date']),
            ),
          )
          .toList(),
      meals = HiveService.getMeals()
          .map(
            (m) => Meal(
              id: m['id'],
              type: MealType.values[m['type']],
              quality: MealQuality.values[m['quality']],
              date: DateTime.parse(m['date']),
            ),
          )
          .toList();
}

final healthProvider = StateNotifierProvider<HealthNotifier, HealthState>(
  (ref) => HealthNotifier(ref),
);

class HealthNotifier extends StateNotifier<HealthState> {
  final Ref ref;
  HealthNotifier(this.ref) : super(HealthState.initial());

  // ===============================
  // WORKOUT
  // ===============================
  void addWorkout(Workout workout) {
    final updatedWorkouts = [...state.workouts, workout];

    state = HealthState(workouts: updatedWorkouts, meals: state.meals);

    HiveService.saveWorkouts(
      updatedWorkouts
          .map(
            (w) => {
              'id': w.id,
              'type': w.type.index,
              'durationMinutes': w.durationMinutes,
              'date': w.date.toIso8601String(),
            },
          )
          .toList(),
    );

    // XP logic
    final xp = workout.durationMinutes ~/ 5;
    if (xp > 0) {
      ref.read(progressProvider.notifier).addXP(xp);
    }

    // 🆕 AUTO-LINK GOALS (HEALTH)
    ref.read(goalProvider.notifier).updateFromCategory(GoalCategory.health, 1);

    // Streak + Calendar
    ref.read(streakProvider.notifier).markTodayCompleted();
    ref.read(calendarProvider.notifier).markToday();
  }

  // ===============================
  // MEAL
  // ===============================
  void addMeal(Meal meal) {
    final updatedMeals = [...state.meals, meal];

    state = HealthState(workouts: state.workouts, meals: updatedMeals);

    HiveService.saveMeals(
      updatedMeals
          .map(
            (m) => {
              'id': m.id,
              'type': m.type.index,
              'quality': m.quality.index,
              'date': m.date.toIso8601String(),
            },
          )
          .toList(),
    );

    int xp = 0;
    switch (meal.quality) {
      case MealQuality.poor:
        xp = 0;
        break;
      case MealQuality.average:
        xp = 2;
        break;
      case MealQuality.good:
        xp = 5;
        break;
    }

    if (xp > 0) {
      ref.read(progressProvider.notifier).addXP(xp);
    }

    // 🆕 AUTO-LINK GOALS (HEALTH)
    ref.read(goalProvider.notifier).updateFromCategory(GoalCategory.health, 1);

    // Streak + Calendar
    ref.read(streakProvider.notifier).markTodayCompleted();
    ref.read(calendarProvider.notifier).markToday();
  }

  // ===============================
  // HISTORY (UNCHANGED)
  // ===============================
  List<HealthHistoryDay> get history {
    final Map<DateTime, HealthHistoryDay> map = {};

    // workouts
    for (final workout in state.workouts) {
      final day = DateTime(
        workout.date.year,
        workout.date.month,
        workout.date.day,
      );

      map[day] = HealthHistoryDay(
        date: day,
        workoutDone: true,
        mealLogged: map[day]?.mealLogged ?? false,
      );
    }

    // meals
    for (final meal in state.meals) {
      final day = DateTime(meal.date.year, meal.date.month, meal.date.day);

      map[day] = HealthHistoryDay(
        date: day,
        workoutDone: map[day]?.workoutDone ?? false,
        mealLogged: true,
      );
    }

    final list = map.values.toList();
    list.sort((a, b) => b.date.compareTo(a.date));
    return list;
  }
}
