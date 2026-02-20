class SetEntry {
  final String id;
  int reps;
  double weight;
  final DateTime createdAt;

  SetEntry({
    required this.id,
    required this.reps,
    required this.weight,
    required this.createdAt,
  });

  double get volume => reps * weight;

  Map<String, dynamic> toMap() => {
    'id': id,
    'reps': reps,
    'weight': weight,
    'createdAt': createdAt.toIso8601String(),
  };

  factory SetEntry.fromMap(Map<String, dynamic> map) {
    return SetEntry(
      id: map['id'],
      reps: map['reps'],
      weight: map['weight'],
      createdAt: DateTime.parse(map['createdAt']),
    );
  }
}
