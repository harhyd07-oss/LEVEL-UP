import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import '../state/streak_provider.dart';
import 'calendar_overview.dart';

class StreaksScreen extends ConsumerWidget {
  const StreaksScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final streak = ref.watch(streakProvider);

    return Scaffold(
      appBar: AppBar(title: const Text('Streaks')),
      body: SingleChildScrollView(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _statCard(
                label: '🔥 Current Streak',
                value: '${streak.currentStreak} days',
              ),
              const SizedBox(height: 16),
              _statCard(
                label: '🏆 Best Streak',
                value: '${streak.bestStreak} days',
              ),
              const SizedBox(height: 16),
              _statCard(
                label: '📅 Last Active',
                value: streak.lastActiveDate == null
                    ? '—'
                    : DateFormat(
                        'dd-MM-yyyy',
                      ).format(DateTime.parse(streak.lastActiveDate!)),
              ),
              const SizedBox(height: 24),
              const Text(
                'Activity Overview',
                style: TextStyle(fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 16),
              CalendarOverview(),
              const SizedBox(height: 24),
              const Text(
                'Tip: Complete at least one quest per day to keep your streak alive.',
                style: TextStyle(color: Colors.grey),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _statCard({required String label, required String value}) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: Colors.grey.shade300),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(label, style: const TextStyle(fontSize: 14)),
          const SizedBox(height: 8),
          Text(
            value,
            style: const TextStyle(fontSize: 28, fontWeight: FontWeight.bold),
          ),
        ],
      ),
    );
  }
}
