import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../state/goal_provider.dart';
import '../../quests/state/quest_performance_provider.dart';
import '../../health_v2/state/health_v2_provider.dart';

import '../data/recommendation_model.dart';
import '../utils/recommendation_engine.dart';
import '../utils/recommendation_ai_service.dart';
import '../utils/recommendation_prompt_builder.dart';

class RecommendationScreen extends ConsumerStatefulWidget {
  const RecommendationScreen({super.key});

  @override
  ConsumerState<RecommendationScreen> createState() =>
      _RecommendationScreenState();
}

class _RecommendationScreenState extends ConsumerState<RecommendationScreen> {
  List<Recommendation> recommendations = [];
  String? aiInsight;
  bool loading = true;

  @override
  void initState() {
    super.initState();
    _generate();
  }

  Future<void> _generate() async {
    setState(() => loading = true);

    final goals = ref.read(goalProvider).goals;
    final performances = ref.read(questPerformanceProvider).performances;
    final healthState = ref.read(healthV2Provider);

    final base = RecommendationEngine.generate(
      goals: goals,
      performances: performances,
      healthState: healthState,
    );

    final prompt = buildRecommendationPrompt(
      goals: goals,
      performances: performances,
    );

    final aiResult = await RecommendationAIService.generateRecommendation(
      prompt,
    );

    if (!mounted) return;

    setState(() {
      recommendations = base;
      aiInsight = aiResult;
      loading = false;
    });
  }

  Color _priorityColor(RecommendationPriority priority) {
    switch (priority) {
      case RecommendationPriority.high:
        return Colors.redAccent;
      case RecommendationPriority.medium:
        return Colors.orangeAccent;
      case RecommendationPriority.low:
        return Colors.greenAccent;
    }
  }

  IconData _priorityIcon(RecommendationPriority priority) {
    switch (priority) {
      case RecommendationPriority.high:
        return Icons.warning_rounded;
      case RecommendationPriority.medium:
        return Icons.trending_up;
      case RecommendationPriority.low:
        return Icons.check_circle_outline;
    }
  }

  @override
  Widget build(BuildContext context) {
    // Make it reactive — rebuild if data changes
    ref.watch(goalProvider);
    ref.watch(questPerformanceProvider);
    ref.watch(healthV2Provider);

    return Scaffold(
      appBar: AppBar(
        title: const Text("Recommendation"),
        actions: [
          IconButton(icon: const Icon(Icons.refresh), onPressed: _generate),
        ],
      ),
      body: loading
          ? const Center(child: CircularProgressIndicator())
          : RefreshIndicator(
              onRefresh: _generate,
              child: ListView(
                padding: const EdgeInsets.all(16),
                children: [
                  if (recommendations.isEmpty)
                    const Padding(
                      padding: EdgeInsets.only(top: 40),
                      child: Center(
                        child: Text(
                          "No recommendations available yet.",
                          style: TextStyle(color: Colors.grey),
                        ),
                      ),
                    ),

                  // 🔥 Structured Recommendations
                  ...recommendations.map((rec) {
                    return Card(
                      margin: const EdgeInsets.only(bottom: 16),
                      elevation: 2,
                      child: ListTile(
                        leading: Icon(
                          _priorityIcon(rec.priority),
                          color: _priorityColor(rec.priority),
                        ),
                        title: Text(
                          rec.title,
                          style: const TextStyle(fontWeight: FontWeight.bold),
                        ),
                        subtitle: Text(rec.description),
                      ),
                    );
                  }),

                  // 🤖 AI Insight Section
                  if (aiInsight != null && aiInsight!.isNotEmpty) ...[
                    const SizedBox(height: 30),
                    const Divider(),
                    const SizedBox(height: 12),
                    const Text(
                      "AI Insight",
                      style: TextStyle(
                        fontWeight: FontWeight.bold,
                        fontSize: 18,
                      ),
                    ),
                    const SizedBox(height: 12),
                    Container(
                      padding: const EdgeInsets.all(16),
                      decoration: BoxDecoration(
                        borderRadius: BorderRadius.circular(12),
                        color: Theme.of(
                          context,
                        ).colorScheme.surfaceContainerHighest,
                      ),
                      child: Text(
                        aiInsight!,
                        style: const TextStyle(fontSize: 15),
                      ),
                    ),
                  ],
                ],
              ),
            ),
    );
  }
}
