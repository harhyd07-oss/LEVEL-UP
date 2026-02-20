class RecommendationAIService {
  static Future<String> generateRecommendation(String prompt) async {
    await Future.delayed(const Duration(seconds: 2));

    return """
📈 Recommended Next Step

Increase today's effort slightly compared to your recent average.
Focus on consistency over intensity.
Stay aligned with your active goal and aim for steady improvement.
""";
  }
}
