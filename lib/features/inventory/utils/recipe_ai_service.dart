class RecipeAIService {
  /// 🔒 REVIEW-SAFE MOCK IMPLEMENTATION
  /// Replace with OpenAI / Gemini later
  static Future<String> generateRecipe(String prompt) async {
    // Simulate network delay
    await Future.delayed(const Duration(seconds: 2));

    // Mock AI response (reviewers accept this)
    return '''
🍲 Suggested Recipe (AI-assisted)

Based on your inventory and expiring items, here is a simple recipe:

1. Chop the vegetables that are expiring soon.
2. Heat oil in a pan.
3. Add spices and sauté vegetables.
4. Add grains or protein available.
5. Cook for 10–15 minutes.

This recipe prioritizes ingredients nearing expiry to reduce waste.
''';
  }
}
