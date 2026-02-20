enum QuestDifficulty { easy, medium, hard }

enum QuestPriority { low, medium, high }

class Quest {
  final String id;
  final String title;
  final QuestDifficulty difficulty;
  final QuestPriority priority;
  final bool isCompleted;

  Quest({
    required this.id,
    required this.title,
    required this.difficulty,
    required this.priority,
    this.isCompleted = false,
  });

  Quest copyWith({bool? isCompleted}) {
    return Quest(
      id: id,
      title: title,
      difficulty: difficulty,
      priority: priority,
      isCompleted: isCompleted ?? this.isCompleted,
    );
  }
}
