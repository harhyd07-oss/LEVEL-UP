import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../data/quest_model.dart';

final questProvider = StateNotifierProvider<QuestNotifier, List<Quest>>(
  (ref) => QuestNotifier(),
);

class QuestNotifier extends StateNotifier<List<Quest>> {
  QuestNotifier() : super([]);

  void addQuest(Quest quest) {
    state = [...state, quest];
  }

  bool setQuestCompleted(String id, bool newValue) {
    // Find the quest BEFORE updating state
    final quest = state.firstWhere((q) => q.id == id);

    // XP condition: false -> true
    final completedNow = !quest.isCompleted && newValue;

    // Update state (pure mapping, NO logic)
    state = [
      for (final q in state)
        if (q.id == id) q.copyWith(isCompleted: newValue) else q,
    ];

    return completedNow;
  }
}
