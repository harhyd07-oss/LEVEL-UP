import 'exercise_entry.dart';

class WorkoutSession {
  final String id;
  final DateTime startTime;
  final DateTime endTime;
  final List<ExerciseEntry> exercises;
  final DateTime createdAt;

  WorkoutSession({
    required this.id,
    required this.startTime,
    required this.endTime,
    required this.exercises,
    required this.createdAt,
  });

  Duration get duration => endTime.difference(startTime);

  double get totalVolume => exercises.fold(0, (sum, e) => sum + e.totalVolume);

  int get totalReps => exercises.fold(0, (sum, e) => sum + e.totalReps);

  Map<String, dynamic> toMap() => {
    'id': id,
    'startTime': startTime.toIso8601String(),
    'endTime': endTime.toIso8601String(),
    'exercises': exercises.map((e) => e.toMap()).toList(),
    'createdAt': createdAt.toIso8601String(),
  };

  factory WorkoutSession.fromMap(Map<String, dynamic> map) {
    return WorkoutSession(
      id: map['id'],
      startTime: DateTime.parse(map['startTime']),
      endTime: DateTime.parse(map['endTime']),
      exercises: (map['exercises'] as List)
          .map((e) => ExerciseEntry.fromMap(e))
          .toList(),
      createdAt: DateTime.parse(map['createdAt']),
    );
  }
}
