enum GoalCategory { health, study, productivity, custom }

class Goal {
  final String id;
  final String title;
  final GoalCategory category;

  // Numeric target
  final int targetValue;
  final int currentValue;

  final DateTime createdAt;
  final DateTime startDate;
  final DateTime deadline;

  final bool isCompleted;

  const Goal({
    required this.id,
    required this.title,
    required this.category,
    required this.createdAt,
    required this.startDate,
    required this.deadline,
    required this.targetValue,
    required this.currentValue,
    required this.isCompleted,
  });

  // =========================
  // Computed Properties
  // =========================

  double get progress => targetValue == 0 ? 0 : currentValue / targetValue;

  bool get isExpired => DateTime.now().isAfter(deadline) && !isCompleted;

  // =========================
  // Copy With
  // =========================

  Goal copyWith({int? currentValue, bool? isCompleted}) {
    return Goal(
      id: id,
      title: title,
      category: category,
      createdAt: createdAt,
      startDate: startDate,
      deadline: deadline,
      targetValue: targetValue,
      currentValue: currentValue ?? this.currentValue,
      isCompleted: isCompleted ?? this.isCompleted,
    );
  }
}
