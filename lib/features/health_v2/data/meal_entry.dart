class MealEntry {
  final String id;
  final int calories;
  final int protein;
  final int carbs;
  final int fats;
  final DateTime createdAt;

  MealEntry({
    required this.id,
    required this.calories,
    required this.protein,
    required this.carbs,
    required this.fats,
    required this.createdAt,
  });

  Map<String, dynamic> toMap() => {
    'id': id,
    'calories': calories,
    'protein': protein,
    'carbs': carbs,
    'fats': fats,
    'createdAt': createdAt.toIso8601String(),
  };

  factory MealEntry.fromMap(Map<String, dynamic> map) {
    return MealEntry(
      id: map['id'],
      calories: map['calories'],
      protein: map['protein'],
      carbs: map['carbs'],
      fats: map['fats'],
      createdAt: DateTime.parse(map['createdAt']),
    );
  }
}
