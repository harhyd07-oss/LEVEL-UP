import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import '../../../services/hive_service.dart';

final calendarProvider = StateNotifierProvider<CalendarNotifier, Set<String>>(
  (ref) => CalendarNotifier(),
);

class CalendarNotifier extends StateNotifier<Set<String>> {
  CalendarNotifier() : super(HiveService.getCalendarDays());

  void markToday() {
    final today = DateFormat('yyyy-MM-dd').format(DateTime.now());
    state = {...state, today};
    HiveService.setCalendarDays(state);
  }
}
