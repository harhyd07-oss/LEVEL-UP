import '../data/inventory_item.dart';

String buildRecipePrompt(List<InventoryItem> items) {
  final sorted = [...items]
    ..sort((a, b) => a.expiryDate.compareTo(b.expiryDate));

  final ingredientList = sorted
      .map(
        (i) =>
            '${i.name} (qty: ${i.quantity}, expires: ${i.expiryDate.toLocal().toIso8601String().split("T").first})',
      )
      .join(', ');

  return '''
You are a smart nutrition assistant.
Suggest a recipe using the following ingredients.
Prioritize ingredients that expire sooner.
Avoid wastage.
Provide a simple recipe.

Ingredients:
$ingredientList
''';
}
