import 'package:hive_flutter/hive_flutter.dart';

class HiveService {
  static const String xpBox = 'xp_box';
  static const String streakBox = 'streak_box';
  static const String calendarBox = 'calendar_box';
  static const String healthBox = 'health_box';

  static Future<void> init() async {
    await Hive.openBox<int>(xpBox);
    await Hive.openBox<Map>(streakBox);
    await Hive.openBox<List>(calendarBox);
    await Hive.openBox<List>(healthBox);
  }

  // ---------- XP ----------
  static int getXP() {
    return Hive.box<int>(xpBox).get('xp', defaultValue: 0)!;
  }

  static void setXP(int xp) {
    Hive.box<int>(xpBox).put('xp', xp);
  }

  // ---------- STREAK ----------
  static Map<String, dynamic>? getStreak() {
    final raw = Hive.box<Map>(streakBox).get('streak');
    if (raw == null) return null;
    return Map<String, dynamic>.from(raw);
  }

  static void setStreak({
    required int current,
    required int best,
    required String? lastDate,
  }) {
    Hive.box<Map>(
      streakBox,
    ).put('streak', {'current': current, 'best': best, 'lastDate': lastDate});
  }

  // ---------- CALENDAR ----------
  static Set<String> getCalendarDays() {
    final list = Hive.box<List>(calendarBox).get('days', defaultValue: [])!;
    return list.cast<String>().toSet();
  }

  static void setCalendarDays(Set<String> days) {
    Hive.box<List>(calendarBox).put('days', days.toList());
  }

  // ---------- HEALTH ----------
  static List<Map<String, dynamic>> getWorkouts() {
    final list = Hive.box<List>(healthBox).get('workouts', defaultValue: [])!;
    return list.cast<Map<String, dynamic>>();
  }

  static List<Map<String, dynamic>> getMeals() {
    final list = Hive.box<List>(healthBox).get('meals', defaultValue: [])!;
    return list.cast<Map<String, dynamic>>();
  }

  static void saveWorkouts(List<Map<String, dynamic>> workouts) {
    Hive.box<List>(healthBox).put('workouts', workouts);
  }

  static void saveMeals(List<Map<String, dynamic>> meals) {
    Hive.box<List>(healthBox).put('meals', meals);
  }
}
