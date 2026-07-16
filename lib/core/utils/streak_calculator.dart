import 'app_date_utils.dart';

/// Computes a "current streak" from a set of completed dates, the same
/// way for both habits and goals so their streak numbers behave
/// consistently everywhere in the app.
///
/// [completedDateKeys] should be the yyyy-MM-dd keys that were marked
/// done. The streak counts backward from today; if today isn't done
/// yet, it counts backward from yesterday instead (so you don't lose
/// your streak just because you haven't checked in yet this morning).
class StreakCalculator {
  static int currentStreak(Set<String> completedDateKeys) {
    if (completedDateKeys.isEmpty) return 0;

    DateTime cursor = DateTime.now();
    cursor = DateTime(cursor.year, cursor.month, cursor.day);

    final todayKey = AppDateUtils.keyFor(cursor);
    if (!completedDateKeys.contains(todayKey)) {
      cursor = cursor.subtract(const Duration(days: 1));
    }

    int streak = 0;
    while (completedDateKeys.contains(AppDateUtils.keyFor(cursor))) {
      streak++;
      cursor = cursor.subtract(const Duration(days: 1));
    }
    return streak;
  }

  /// Longest streak ever seen in the given dates (useful for a future
  /// "best streak" stat on the analytics dashboard).
  static int bestStreak(Set<String> completedDateKeys) {
    if (completedDateKeys.isEmpty) return 0;
    final sortedDates = completedDateKeys.map(AppDateUtils.parseKey).toList()
      ..sort();

    int best = 1;
    int current = 1;
    for (int i = 1; i < sortedDates.length; i++) {
      final diff = sortedDates[i].difference(sortedDates[i - 1]).inDays;
      if (diff == 1) {
        current++;
        best = current > best ? current : best;
      } else if (diff > 1) {
        current = 1;
      }
    }
    return best;
  }
}
