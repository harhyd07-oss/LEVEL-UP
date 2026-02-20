class StreakTracker {
  // Stores dates (yyyy-mm-dd) when at least one task was completed
  final Set<DateTime> _completedDays = {};

  /// Normalize a DateTime to remove time (keep only date)
  DateTime _normalize(DateTime date) {
    return DateTime(date.year, date.month, date.day);
  }

  /// Mark today as completed (called when user completes at least one task)
  void markTodayComplete() {
    final today = _normalize(DateTime.now());
    _completedDays.add(today);
  }

  /// Check if a specific day had at least one task completed
  bool wasCompletedOn(DateTime date) {
    return _completedDays.contains(_normalize(date));
  }

  /// Calculate current streak (consecutive days up to today)
  int currentStreak() {
    int streak = 0;
    DateTime day = _normalize(DateTime.now());

    while (_completedDays.contains(day)) {
      streak++;
      day = day.subtract(const Duration(days: 1));
    }

    return streak;
  }

  /// Get all completed days (read-only copy)
  Set<DateTime> get completedDays {
    return Set.unmodifiable(_completedDays);
  }

  /// Optional: clear old data (keep last N months)
  void retainLastMonths(int months) {
    final cutoff = DateTime.now().subtract(Duration(days: 30 * months));

    _completedDays.removeWhere((day) => day.isBefore(_normalize(cutoff)));
  }

  /// Convert streak data to savable format
  List<String> toList() {
    return _completedDays.map((d) => d.toIso8601String()).toList();
  }

  /// Restore streak data from saved format
  void loadFromList(List<String> savedDays) {
    _completedDays.clear();
    for (final day in savedDays) {
      _completedDays.add(DateTime.parse(day));
    }
  }
}
