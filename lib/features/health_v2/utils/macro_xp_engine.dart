import '../data/meal_entry.dart';
import '../data/macro_target.dart';

class MacroXPEngine {
  static int calculateDailyXP({
    required List<MealEntry> meals,
    required MacroTarget target,
  }) {
    if (meals.isEmpty) return 0;

    final totalCalories = meals.fold(0, (sum, m) => sum + m.calories);

    final totalProtein = meals.fold(0, (sum, m) => sum + m.protein);

    final totalCarbs = meals.fold(0, (sum, m) => sum + m.carbs);

    final totalFats = meals.fold(0, (sum, m) => sum + m.fats);

    int xp = 0;

    // 🔥 1. Calorie adherence (within 10%)
    final calorieDiff = (totalCalories - target.calories).abs();

    if (calorieDiff <= target.calories * 0.1) {
      xp += 20;
    }

    // 🔥 2. Protein target hit
    if (totalProtein >= target.protein) {
      xp += 15;
    }

    // 🔥 3. Balanced macro ratio (simple heuristic)
    final totalMacros = totalProtein + totalCarbs + totalFats;

    if (totalMacros > 0) {
      final proteinRatio = totalProtein / totalMacros;

      if (proteinRatio >= 0.25) {
        xp += 10;
      }
    }

    return xp;
  }
}
