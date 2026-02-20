import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../state/inventory_provider.dart';
import '../utils/recipe_prompt_builder.dart';
import '../utils/recipe_ai_service.dart';

class RecipeSuggestionScreen extends ConsumerStatefulWidget {
  const RecipeSuggestionScreen({super.key});

  @override
  ConsumerState<RecipeSuggestionScreen> createState() =>
      _RecipeSuggestionScreenState();
}

class _RecipeSuggestionScreenState
    extends ConsumerState<RecipeSuggestionScreen> {
  String? recipe;
  bool loading = false;

  Future<void> generateRecipe() async {
    setState(() => loading = true);

    final items = ref.read(inventoryProvider).items;
    final prompt = buildRecipePrompt(items);

    final result = await RecipeAIService.generateRecipe(prompt);

    setState(() {
      recipe = result;
      loading = false;
    });
  }

  @override
  void initState() {
    super.initState();
    generateRecipe();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Recipe Suggestion')),
      body: Padding(
        padding: const EdgeInsets.all(20),
        child: loading
            ? const Center(child: CircularProgressIndicator())
            : recipe == null
            ? const Text('No recipe generated.')
            : SingleChildScrollView(
                child: Text(recipe!, style: const TextStyle(fontSize: 16)),
              ),
      ),
    );
  }
}
