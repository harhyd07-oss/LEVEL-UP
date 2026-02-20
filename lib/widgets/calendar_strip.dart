import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';

import '../features/streaks/state/calendar_provider.dart';

class CalendarStrip extends ConsumerStatefulWidget {
  const CalendarStrip({super.key});

  @override
  ConsumerState<CalendarStrip> createState() => _CalendarStripState();
}

class _CalendarStripState extends ConsumerState<CalendarStrip>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;
  late final Animation<double> _pulse;

  @override
  void initState() {
    super.initState();

    _controller = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 2),
    )..repeat(reverse: true);

    _pulse = Tween<double>(
      begin: 0.3,
      end: 0.7,
    ).animate(CurvedAnimation(parent: _controller, curve: Curves.easeInOut));
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final markedDays = ref.watch(calendarProvider);

    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);

    final startOfMonth = DateTime(today.year, today.month, 1);
    final daysInMonth = DateUtils.getDaysInMonth(today.year, today.month);

    return SizedBox(
      height: 70,
      child: ListView.builder(
        scrollDirection: Axis.horizontal,
        itemCount: daysInMonth,
        itemBuilder: (_, index) {
          final date = startOfMonth.add(Duration(days: index));
          final dayOnly = DateTime(date.year, date.month, date.day);
          final key = DateFormat('yyyy-MM-dd').format(dayOnly);

          final isMarked = markedDays.contains(key);
          final isToday = dayOnly.isAtSameMomentAs(today);

          Color dotColor;
          if (isMarked) {
            dotColor = const Color(0xFF00E5FF); // cyan
          } else if (isToday) {
            dotColor = const Color(0xFF7B61FF); // purple
          } else if (dayOnly.isBefore(today)) {
            dotColor = Colors.redAccent;
          } else {
            dotColor = Colors.grey.shade700;
          }

          return Padding(
            padding: const EdgeInsets.symmetric(horizontal: 6),
            child: AnimatedBuilder(
              animation: _controller,
              builder: (context, child) {
                return Container(
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    boxShadow: isMarked
                        ? [
                            BoxShadow(
                              color: isToday
                                  ? const Color(
                                      0xFF7B61FF,
                                    ).withValues(alpha: _pulse.value)
                                  : const Color(
                                      0xFF00E5FF,
                                    ).withValues(alpha: 0.6),
                              blurRadius: isToday ? 16 : 10,
                              spreadRadius: 1,
                            ),
                          ]
                        : [],
                  ),
                  child: CircleAvatar(
                    radius: 18,
                    backgroundColor: dotColor,
                    child: Text(
                      '${index + 1}',
                      style: const TextStyle(color: Colors.black),
                    ),
                  ),
                );
              },
            ),
          );
        },
      ),
    );
  }
}
