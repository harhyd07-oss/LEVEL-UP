import 'set_entry.dart';

class ExerciseEntry {
  final String id;
  String name;
  final List<SetEntry> sets;
  final DateTime createdAt;

  ExerciseEntry({
    required this.id,
    required this.name,
    required this.sets,
    required this.createdAt,
  });

  double get totalVolume => sets.fold(0, (sum, s) => sum + s.volume);

  int get totalReps => sets.fold(0, (sum, s) => sum + s.reps);

  Map<String, dynamic> toMap() => {
    'id': id,
    'name': name,
    'sets': sets.map((s) => s.toMap()).toList(),
    'createdAt': createdAt.toIso8601String(),
  };

  factory ExerciseEntry.fromMap(Map<String, dynamic> map) {
    return ExerciseEntry(
      id: map['id'],
      name: map['name'],
      sets: (map['sets'] as List).map((s) => SetEntry.fromMap(s)).toList(),
      createdAt: DateTime.parse(map['createdAt']),
    );
  }
}
