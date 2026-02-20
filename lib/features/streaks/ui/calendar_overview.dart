import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import '../state/calendar_provider.dart';

class CalendarOverview extends ConsumerWidget {
  const CalendarOverview({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final markedDays = ref.watch(calendarProvider);

    final now = DateTime.now();
    final months = [DateTime(now.year, now.month, 1)];

    return ListView.builder(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      itemCount: months.length,
      itemBuilder: (context, index) {
        return _MonthGrid(month: months[index], markedDays: markedDays);
      },
    );
  }
}

class _MonthGrid extends StatelessWidget {
  final DateTime month;
  final Set<String> markedDays;

  const _MonthGrid({required this.month, required this.markedDays});

  @override
  Widget build(BuildContext context) {
    final isCurrentMonth =
        month.year == DateTime.now().year &&
        month.month == DateTime.now().month;

    final daysInMonth = DateUtils.getDaysInMonth(month.year, month.month);

    return Padding(
      padding: const EdgeInsets.only(bottom: 16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            DateFormat('MMMM').format(month) +
                (isCurrentMonth ? ' (Current)' : ''),
            style: TextStyle(
              fontWeight: FontWeight.bold,
              color: isCurrentMonth ? Colors.deepOrange : null,
            ),
          ),

          const SizedBox(height: 8),
          Wrap(
            spacing: 6,
            runSpacing: 6,
            children: List.generate(daysInMonth, (index) {
              final day = index + 1;
              final date = DateTime(month.year, month.month, day);
              final key = DateFormat('yyyy-MM-dd').format(date);

              final isMarked = markedDays.contains(key);

              return Container(
                width: isMarked ? 20 : 14,
                height: isMarked ? 20 : 14,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: isMarked ? Colors.deepOrange : Colors.grey.shade300,
                  border: isMarked
                      ? Border.all(color: Colors.deepOrangeAccent, width: 2)
                      : null,
                ),
              );
            }),
          ),
        ],
      ),
    );
  }
}
