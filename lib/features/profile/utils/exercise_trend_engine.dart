import '../../health_v2/data/workout_session.dart';

enum ExerciseTrend { improving, plateau, declining, insufficientData }

class ExerciseTrendResult {
  final ExerciseTrend trend;
  final double lastVolume;
  final double bestVolume;

  ExerciseTrendResult({
    required this.trend,
    required this.lastVolume,
    required this.bestVolume,
  });
}

class ExerciseTrendEngine {
  static ExerciseTrendResult analyze({
    required String exerciseName,
    required List<WorkoutSession> sessions,
  }) {
    final volumes = <double>[];

    for (final session in sessions) {
      for (final exercise in session.exercises) {
        if (exercise.name == exerciseName) {
          volumes.add(exercise.totalVolume);
        }
      }
    }

    if (volumes.length < 2) {
      return ExerciseTrendResult(
        trend: ExerciseTrend.insufficientData,
        lastVolume: volumes.isNotEmpty ? volumes.last : 0,
        bestVolume: volumes.isNotEmpty
            ? volumes.reduce((a, b) => a > b ? a : b)
            : 0,
      );
    }

    final last = volumes.last;
    final best = volumes.reduce((a, b) => a > b ? a : b);
    final previous = volumes[volumes.length - 2];

    if (last > previous) {
      return ExerciseTrendResult(
        trend: ExerciseTrend.improving,
        lastVolume: last,
        bestVolume: best,
      );
    }

    if (last == previous) {
      return ExerciseTrendResult(
        trend: ExerciseTrend.plateau,
        lastVolume: last,
        bestVolume: best,
      );
    }

    return ExerciseTrendResult(
      trend: ExerciseTrend.declining,
      lastVolume: last,
      bestVolume: best,
    );
  }
}
