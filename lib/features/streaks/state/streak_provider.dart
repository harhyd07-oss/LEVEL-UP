import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import '../../../services/hive_service.dart';

final streakProvider = StateNotifierProvider<StreakNotifier, StreakState>(
  (ref) => StreakNotifier(),
);

class StreakState {
  final int currentStreak;
  final int bestStreak;
  final String? lastActiveDate;

  const StreakState({
    required this.currentStreak,
    required this.bestStreak,
    required this.lastActiveDate,
  });

  StreakState.initial()
    : currentStreak = 0,
      bestStreak = 0,
      lastActiveDate = null;

  factory StreakState.fromHive(Map<String, dynamic> data) {
    return StreakState(
      currentStreak: data['current'] ?? 0,
      bestStreak: data['best'] ?? 0,
      lastActiveDate: data['lastDate'],
    );
  }

  StreakState copyWith({
    int? currentStreak,
    int? bestStreak,
    String? lastActiveDate,
  }) {
    return StreakState(
      currentStreak: currentStreak ?? this.currentStreak,
      bestStreak: bestStreak ?? this.bestStreak,
      lastActiveDate: lastActiveDate ?? this.lastActiveDate,
    );
  }
}

class StreakNotifier extends StateNotifier<StreakState> {
  StreakNotifier()
    : super(
        HiveService.getStreak() == null
            ? StreakState.initial()
            : StreakState.fromHive(HiveService.getStreak()!),
      );

  void markTodayCompleted() {
    final today = DateFormat('yyyy-MM-dd').format(DateTime.now());

    if (state.lastActiveDate == today) return;

    if (state.lastActiveDate == null) {
      state = state.copyWith(
        currentStreak: 1,
        bestStreak: 1,
        lastActiveDate: today,
      );
    } else {
      final last = DateTime.parse(state.lastActiveDate!);
      final diff = DateTime.parse(today).difference(last).inDays;

      if (diff == 1) {
        final newStreak = state.currentStreak + 1;
        state = state.copyWith(
          currentStreak: newStreak,
          bestStreak: newStreak > state.bestStreak
              ? newStreak
              : state.bestStreak,
          lastActiveDate: today,
        );
      } else {
        state = state.copyWith(currentStreak: 1, lastActiveDate: today);
      }
    }

    HiveService.setStreak(
      current: state.currentStreak,
      best: state.bestStreak,
      lastDate: state.lastActiveDate,
    );
  }
}
