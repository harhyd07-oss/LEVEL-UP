class HealthHistoryDay {
  final DateTime date;
  final bool workoutDone;
  final int steps;
  final double waterLitres;
  final int streakCount;

  HealthHistoryDay({
    required this.date,
    required this.workoutDone,
    required this.steps,
    required this.waterLitres,
    required this.streakCount,
  });
}
