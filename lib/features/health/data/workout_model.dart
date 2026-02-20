enum WorkoutType { cardio, strength, flexibility, other }

class Workout {
  final String id;
  final WorkoutType type;
  final int durationMinutes; // simple & universal
  final DateTime date;

  const Workout({
    required this.id,
    required this.type,
    required this.durationMinutes,
    required this.date,
  });
}
