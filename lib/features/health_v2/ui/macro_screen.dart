import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../state/health_v2_provider.dart';
import '../data/meal_entry.dart';

class MacroScreen extends ConsumerStatefulWidget {
  const MacroScreen({super.key});

  @override
  ConsumerState<MacroScreen> createState() => _MacroScreenState();
}

class _MacroScreenState extends ConsumerState<MacroScreen> {
  final _calController = TextEditingController();
  final _proteinController = TextEditingController();
  final _carbController = TextEditingController();
  final _fatController = TextEditingController();

  @override
  Widget build(BuildContext context) {
    final state = ref.watch(healthV2Provider);
    final target = state.macroTarget;

    final today = DateTime.now();

    final todayMeals = state.meals
        .where(
          (m) =>
              m.createdAt.year == today.year &&
              m.createdAt.month == today.month &&
              m.createdAt.day == today.day,
        )
        .toList();

    final totalCalories = todayMeals.fold(0, (sum, m) => sum + m.calories);

    final totalProtein = todayMeals.fold(0, (sum, m) => sum + m.protein);

    final totalCarbs = todayMeals.fold(0, (sum, m) => sum + m.carbs);

    final totalFats = todayMeals.fold(0, (sum, m) => sum + m.fats);

    return Scaffold(
      appBar: AppBar(title: const Text("Macro Tracker")),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Column(
          children: [
            // =========================
            // DAILY SUMMARY CARD
            // =========================
            Card(
              elevation: 4,
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  children: [
                    _macroRow("Calories", totalCalories, target.calories),
                    _macroRow("Protein", totalProtein, target.protein),
                    _macroRow("Carbs", totalCarbs, target.carbs),
                    _macroRow("Fats", totalFats, target.fats),
                  ],
                ),
              ),
            ),

            const SizedBox(height: 30),

            // =========================
            // ADD MEAL FORM
            // =========================
            const Text(
              "Add Meal",
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 16),

            _inputField("Calories", _calController),
            _inputField("Protein (g)", _proteinController),
            _inputField("Carbs (g)", _carbController),
            _inputField("Fats (g)", _fatController),

            const SizedBox(height: 20),

            ElevatedButton(
              onPressed: () {
                final calories = int.tryParse(_calController.text) ?? 0;
                final protein = int.tryParse(_proteinController.text) ?? 0;
                final carbs = int.tryParse(_carbController.text) ?? 0;
                final fats = int.tryParse(_fatController.text) ?? 0;

                if (calories <= 0) return;

                ref
                    .read(healthV2Provider.notifier)
                    .addMealEntry(
                      MealEntry(
                        id: DateTime.now().toString(),
                        calories: calories,
                        protein: protein,
                        carbs: carbs,
                        fats: fats,
                        createdAt: DateTime.now(),
                      ),
                    );

                _calController.clear();
                _proteinController.clear();
                _carbController.clear();
                _fatController.clear();
              },
              child: const Text("Add"),
            ),
          ],
        ),
      ),
    );
  }

  Widget _inputField(String label, TextEditingController controller) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: TextField(
        controller: controller,
        keyboardType: TextInputType.number,
        decoration: InputDecoration(
          labelText: label,
          border: const OutlineInputBorder(),
        ),
      ),
    );
  }

  Widget _macroRow(String label, int current, int target) {
    final progress = target == 0 ? 0.0 : (current / target).clamp(0.0, 1.2);

    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 6),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text("$label: $current / $target"),
          const SizedBox(height: 4),
          LinearProgressIndicator(value: progress > 1 ? 1 : progress),
        ],
      ),
    );
  }
}
