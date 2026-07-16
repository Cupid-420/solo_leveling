import '../models/habit_model.dart';

abstract class HabitRepository {
  Future<HabitModel> createHabit(HabitModel habit);
  Future<void> updateHabit(HabitModel habit);
  Future<void> deleteHabit(String habitId);
  Future<List<HabitModel>> getHabits(String userId);

  /// Flips whether [habitId] is marked done on [dateKey] and returns
  /// the new completed state.
  Future<bool> toggleCompletion(String habitId, String dateKey);

  /// All dates (yyyy-MM-dd) this habit has been marked done on -
  /// used to compute streaks and calendar highlights.
  Future<Set<String>> getCompletedDates(String habitId);

  /// Whether [habitId] is marked done on [dateKey] (used by list UIs
  /// that only need "today"'s state without loading full history).
  Future<bool> isCompletedOn(String habitId, String dateKey);
}
