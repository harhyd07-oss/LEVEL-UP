import '../data/goal_model.dart';
import '../../quests/state/quest_performance_provider.dart';

String buildRecommendationPrompt({
  required List<Goal> goals,
  required List<QuestPerformance> performances,
}) {
  final goalSummary = goals
      .map(
        (g) =>
            "${g.title} (${g.currentValue}/${g.targetValue}, deadline: ${g.deadline.toLocal().toIso8601String().split('T').first})",
      )
      .join(", ");

  final performanceCount = performances.length;

  return """
You are a performance optimization assistant.

User Goals:
$goalSummary

Recent performance entries: $performanceCount

Based on progress and consistency, suggest a realistic next-step improvement.
Keep it short and actionable.
""";
}
