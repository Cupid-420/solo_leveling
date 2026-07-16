import 'package:flutter/material.dart';
import '../core/utils/app_date_utils.dart';
import '../core/utils/id_generator.dart';
import '../core/utils/streak_calculator.dart';
import '../data/models/habit_model.dart';
import '../data/repositories/habit_repository.dart';

/// A habit combined with the derived stats the UI needs (today's
/// state + current streak). Keeping this separate from HabitModel
/// keeps the persisted model free of values that are recomputed, not
/// stored.
class HabitWithStats {
  final HabitModel habit;
  final bool completedToday;
  final int streak;
  final Set<String> completedDates;

  const HabitWithStats({
    required this.habit,
    required this.completedToday,
    required this.streak,
    required this.completedDates,
  });
}

class HabitProvider extends ChangeNotifier {
  final HabitRepository _repository;
  HabitProvider(this._repository);

  List<HabitWithStats> _habits = [];
  List<HabitWithStats> get habits => _habits;

  bool _isLoading = false;
  bool get isLoading => _isLoading;

  Future<void> loadHabits(String userId) async {
    _isLoading = true;
    notifyListeners();
    try {
      final rawHabits = await _repository.getHabits(userId);
      final today = AppDateUtils.todayKey();

      final withStats = <HabitWithStats>[];
      for (final habit in rawHabits) {
        final completedDates = await _repository.getCompletedDates(habit.id);
        withStats.add(HabitWithStats(
          habit: habit,
          completedToday: completedDates.contains(today),
          streak: StreakCalculator.currentStreak(completedDates),
          completedDates: completedDates,
        ));
      }
      _habits = withStats;
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<void> addHabit({
    required String userId,
    required String title,
    required String description,
  }) async {
    final habit = HabitModel(
      id: IdGenerator.generate(),
      userId: userId,
      title: title.trim(),
      description: description.trim(),
      createdAt: DateTime.now().toIso8601String(),
    );
    await _repository.createHabit(habit);
    _habits = [
      HabitWithStats(
        habit: habit,
        completedToday: false,
        streak: 0,
        completedDates: {},
      ),
      ..._habits,
    ];
    notifyListeners();
  }

  Future<void> updateHabit(HabitModel habit) async {
    await _repository.updateHabit(habit);
    _habits = _habits
        .map((h) => h.habit.id == habit.id
            ? HabitWithStats(
                habit: habit,
                completedToday: h.completedToday,
                streak: h.streak,
                completedDates: h.completedDates,
              )
            : h)
        .toList();
    notifyListeners();
  }

  Future<void> deleteHabit(String habitId) async {
    await _repository.deleteHabit(habitId);
    _habits = _habits.where((h) => h.habit.id != habitId).toList();
    notifyListeners();
  }

  Future<void> toggleToday(String habitId) async {
    final today = AppDateUtils.todayKey();
    final nowCompleted = await _repository.toggleCompletion(habitId, today);

    _habits = _habits.map((h) {
      if (h.habit.id != habitId) return h;
      final updatedDates = {...h.completedDates};
      if (nowCompleted) {
        updatedDates.add(today);
      } else {
        updatedDates.remove(today);
      }
      return HabitWithStats(
        habit: h.habit,
        completedToday: nowCompleted,
        streak: StreakCalculator.currentStreak(updatedDates),
        completedDates: updatedDates,
      );
    }).toList();
    notifyListeners();
  }
}
