enum RecommendationPriority { high, medium, low }

class Recommendation {
  final String title;
  final String description;
  final RecommendationPriority priority;

  final double impactScore; // 0 – 100
  final double confidence; // 0 – 1

  const Recommendation({
    required this.title,
    required this.description,
    required this.priority,
    required this.impactScore,
    required this.confidence,
  });
}
