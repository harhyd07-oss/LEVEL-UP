import '../data/goal_model.dart';
import '../data/recommendation_model.dart';

import '../../quests/state/quest_performance_provider.dart';
import '../../health_v2/state/health_v2_provider.dart';

import 'exercise_trend_engine.dart';

class RecommendationEngine {
  static List<Recommendation> generate({
    required List<Goal> goals,
    required List<QuestPerformance> performances,
    required HealthV2State healthState,
  }) {
    final List<Recommendation> recommendations = [];

    final workouts = healthState.workouts;
    final meals = healthState.meals;
    final target = healthState.macroTarget;

    final now = DateTime.now();
    final weekAgo = now.subtract(const Duration(days: 7));

    // =====================================================
    // 1️⃣ EXERCISE TREND INTELLIGENCE
    // =====================================================
    if (workouts.isNotEmpty) {
      final latestSession = workouts.last;

      if (latestSession.exercises.isNotEmpty) {
        final exerciseName = latestSession.exercises.first.name;

        final trend = ExerciseTrendEngine.analyze(
          exerciseName: exerciseName,
          sessions: workouts,
        );

        switch (trend.trend) {
          case ExerciseTrend.improving:
            recommendations.add(
              Recommendation(
                title: "Exercise Improving",
                description:
                    "$exerciseName volume is increasing. Consider progressive overload (+5%).",
                priority: RecommendationPriority.low,
                impactScore: 40,
                confidence: 0.7,
              ),
            );
            break;

          case ExerciseTrend.plateau:
            recommendations.add(
              Recommendation(
                title: "Plateau Detected",
                description:
                    "$exerciseName volume has stagnated. Add 2 reps or increase weight slightly.",
                priority: RecommendationPriority.high,
                impactScore: 75,
                confidence: 0.85,
              ),
            );
            break;

          case ExerciseTrend.declining:
            recommendations.add(
              Recommendation(
                title: "Performance Decline",
                description:
                    "$exerciseName performance dropped. Prioritize recovery or adjust intensity.",
                priority: RecommendationPriority.high,
                impactScore: 85,
                confidence: 0.9,
              ),
            );
            break;

          case ExerciseTrend.insufficientData:
            break;
        }
      }
    }

    // =====================================================
    // 2️⃣ 7-DAY WORKOUT TREND
    // =====================================================
    final recentWorkouts = workouts
        .where((w) => w.createdAt.isAfter(weekAgo))
        .toList();

    if (recentWorkouts.length >= 2) {
      final volumes = recentWorkouts.map((w) {
        return w.exercises.fold<double>(0, (sum, e) => sum + e.totalVolume);
      }).toList();

      final first = volumes.first;
      final last = volumes.last;

      final growth = ((last - first) / (first == 0 ? 1 : first)) * 100;

      if (growth > 5) {
        recommendations.add(
          Recommendation(
            title: "Strong Weekly Progress",
            description:
                "Workout volume increased by ${growth.toStringAsFixed(1)}% this week.",
            priority: RecommendationPriority.low,
            impactScore: 35,
            confidence: 0.8,
          ),
        );
      } else if (growth.abs() < 2) {
        recommendations.add(
          Recommendation(
            title: "Workout Plateau",
            description:
                "Weekly volume stagnated. Slight intensity increase recommended.",
            priority: RecommendationPriority.high,
            impactScore: 70,
            confidence: 0.85,
          ),
        );
      } else if (growth < -5) {
        final severity = growth.abs().clamp(0, 20);
        final score = 70 + severity;

        recommendations.add(
          Recommendation(
            title: "Weekly Performance Drop",
            description:
                "Volume decreased significantly. Ensure proper recovery.",
            priority: RecommendationPriority.high,
            impactScore: score.clamp(0, 100).toDouble(),
            confidence: 0.9,
          ),
        );
      }
    }

    // =====================================================
    // 3️⃣ 7-DAY PROTEIN CONSISTENCY
    // =====================================================
    final recentMeals = meals
        .where((m) => m.createdAt.isAfter(weekAgo))
        .toList();

    if (recentMeals.isNotEmpty) {
      final totalProtein = recentMeals.fold(0.0, (sum, m) => sum + m.protein);

      final avgProtein = totalProtein / 7;

      final deficit = (target.protein - avgProtein).clamp(0, target.protein);

      if (deficit > 0) {
        final deficitPercent = (deficit / target.protein) * 100;

        recommendations.add(
          Recommendation(
            title: "Low Weekly Protein",
            description:
                "Average protein intake is below optimal. Increase daily intake.",
            priority: RecommendationPriority.high,
            impactScore: deficitPercent.clamp(40, 95).toDouble(),
            confidence: 0.9,
          ),
        );
      }
    }

    // =====================================================
    // 4️⃣ GOAL VELOCITY ANALYSIS
    // =====================================================
    final activeGoals = goals
        .where((g) => !g.isCompleted && !g.isExpired)
        .toList();

    if (activeGoals.isNotEmpty) {
      final goal = activeGoals.first;

      final daysPassed = DateTime.now().difference(goal.createdAt).inDays;

      final progressRate = daysPassed == 0 ? 0 : goal.currentValue / daysPassed;

      final remaining = goal.targetValue - goal.currentValue;

      if (progressRate > 0) {
        final estimatedDaysNeeded = remaining / progressRate;

        final daysRemaining = goal.deadline.difference(DateTime.now()).inDays;

        if (estimatedDaysNeeded > daysRemaining) {
          final urgency =
              ((estimatedDaysNeeded - daysRemaining) /
                  (daysRemaining == 0 ? 1 : daysRemaining)) *
              100;

          recommendations.add(
            Recommendation(
              title: "Goal At Risk",
              description:
                  "At current pace, '${goal.title}' may miss deadline.",
              priority: RecommendationPriority.high,
              impactScore: urgency.clamp(60, 100).toDouble(),
              confidence: 0.85,
            ),
          );
        }
      }
    }

    // =====================================================
    // Fallback
    // =====================================================
    if (recommendations.isEmpty) {
      recommendations.add(
        Recommendation(
          title: "Balanced Performance",
          description: "Training, nutrition, and goals are aligned.",
          priority: RecommendationPriority.low,
          impactScore: 20,
          confidence: 0.6,
        ),
      );
    }

    // 🔥 SORT BY IMPACT SCORE (Highest First)
    recommendations.sort((a, b) => b.impactScore.compareTo(a.impactScore));

    return recommendations;
  }
}
