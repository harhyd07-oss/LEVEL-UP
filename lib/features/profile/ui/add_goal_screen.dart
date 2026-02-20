import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../data/goal_model.dart';
import '../state/goal_provider.dart';

class AddGoalScreen extends ConsumerStatefulWidget {
  const AddGoalScreen({super.key});

  @override
  ConsumerState<AddGoalScreen> createState() => _AddGoalScreenState();
}

class _AddGoalScreenState extends ConsumerState<AddGoalScreen> {
  final titleController = TextEditingController();
  final targetController = TextEditingController();

  GoalCategory selectedCategory = GoalCategory.health;
  DateTime deadline = DateTime.now().add(const Duration(days: 7));

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Add Goal')),
      body: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          children: [
            TextField(
              controller: titleController,
              decoration: const InputDecoration(labelText: 'Goal Title'),
            ),

            const SizedBox(height: 16),

            TextField(
              controller: targetController,
              keyboardType: TextInputType.number,
              decoration: const InputDecoration(labelText: 'Target Value'),
            ),

            const SizedBox(height: 16),

            DropdownButtonFormField<GoalCategory>(
              initialValue: selectedCategory,
              items: GoalCategory.values
                  .map(
                    (cat) =>
                        DropdownMenuItem(value: cat, child: Text(cat.name)),
                  )
                  .toList(),
              onChanged: (value) {
                if (value != null) {
                  setState(() => selectedCategory = value);
                }
              },
            ),

            const SizedBox(height: 16),

            ElevatedButton(
              onPressed: () async {
                final picked = await showDatePicker(
                  context: context,
                  initialDate: deadline,
                  firstDate: DateTime.now(),
                  lastDate: DateTime.now().add(const Duration(days: 365)),
                );

                if (picked != null) {
                  setState(() => deadline = picked);
                }
              },
              child: const Text('Select Deadline'),
            ),

            const Spacer(),

            ElevatedButton(
              onPressed: () {
                final now = DateTime.now();

                final goal = Goal(
                  id: now.toString(),
                  title: titleController.text.trim(),
                  category: selectedCategory,
                  createdAt: now,
                  startDate: now,
                  deadline: deadline,
                  targetValue: int.tryParse(targetController.text.trim()) ?? 0,
                  currentValue: 0,
                  isCompleted: false,
                );

                ref.read(goalProvider.notifier).addGoal(goal);

                Navigator.pop(context);
              },
              child: const Text('Create Goal'),
            ),
          ],
        ),
      ),
    );
  }
}
