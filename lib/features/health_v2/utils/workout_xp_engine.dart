import '../data/workout_session.dart';

class WorkoutXPResult {
  final int xp;
  final bool isPR;

  WorkoutXPResult({required this.xp, required this.isPR});
}

class WorkoutXPEngine {
  static WorkoutXPResult calculateXP({
    required WorkoutSession session,
    required List<WorkoutSession> previousSessions,
  }) {
    final volumeScore = session.totalVolume / 200;

    final minutes = session.duration.inMinutes;
    final durationScore = minutes * 1.5;

    int xp = (volumeScore + durationScore).round();

    final isPR = _isNewPR(session, previousSessions);

    if (isPR) {
      xp += 15; // PR bonus
    }

    return WorkoutXPResult(xp: xp, isPR: isPR);
  }

  static bool _isNewPR(WorkoutSession current, List<WorkoutSession> previous) {
    for (final exercise in current.exercises) {
      final previousBest = _bestVolumeForExercise(exercise.name, previous);

      if (exercise.totalVolume > previousBest) {
        return true;
      }
    }
    return false;
  }

  static double _bestVolumeForExercise(
    String name,
    List<WorkoutSession> sessions,
  ) {
    double best = 0;

    for (final session in sessions) {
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
}
