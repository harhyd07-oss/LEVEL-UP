enum MealType { breakfast, lunch, dinner, snack }

enum MealQuality { poor, average, good }

class Meal {
  final String id;
  final MealType type;
  final MealQuality quality;
  final DateTime date;

  const Meal({
    required this.id,
    required this.type,
    required this.quality,
    required this.date,
  });
}
