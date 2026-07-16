import 'package:flutter/material.dart';
import '../core/utils/app_date_utils.dart';
import '../core/utils/id_generator.dart';
import '../core/utils/streak_calculator.dart';
import '../data/models/goal_model.dart';
import '../data/repositories/goal_repository.dart';

/// A goal challenge combined with derived stats the UI needs.
class GoalWithStats {
  final GoalModel goal;
  final bool completedToday;
  final int streak;
  final Set<String> completedDates;

  const GoalWithStats({
    required this.goal,
    required this.completedToday,
    required this.streak,
    required this.completedDates,
  });

  /// Completion percentage across the whole challenge so far -
  /// (days completed) / (total days in the challenge).
  double get completionPercent {
    final total = goal.totalDays;
    if (total <= 0) return 0;
    return (completedDates.length / total).clamp(0.0, 1.0);
  }
}

class GoalProvider extends ChangeNotifier {
  final GoalRepository _repository;
  GoalProvider(this._repository);

  List<GoalWithStats> _goals = [];
  List<GoalWithStats> get goals => _goals;

  List<GoalWithStats> get activeGoals =>
      _goals.where((g) => g.goal.isActive).toList();

  bool _isLoading = false;
  bool get isLoading => _isLoading;

  Future<void> loadGoals(String userId) async {
    _isLoading = true;
    notifyListeners();
    try {
      final rawGoals = await _repository.getGoals(userId);
      final today = AppDateUtils.todayKey();

      final withStats = <GoalWithStats>[];
      for (final goal in rawGoals) {
        final completedDates = await _repository.getCompletedDates(goal.id);
        withStats.add(GoalWithStats(
          goal: goal,
          completedToday: completedDates.contains(today),
          streak: StreakCalculator.currentStreak(completedDates),
          completedDates: completedDates,
        ));
      }
      _goals = withStats;
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<void> addGoal({
    required String userId,
    required String title,
    required String description,
    required DateTime startDate,
    required DateTime endDate,
  }) async {
    final goal = GoalModel(
      id: IdGenerator.generate(),
      userId: userId,
      title: title.trim(),
      description: description.trim(),
      startDate: AppDateUtils.keyFor(startDate),
      endDate: AppDateUtils.keyFor(endDate),
      createdAt: DateTime.now().toIso8601String(),
    );
    await _repository.createGoal(goal);
    _goals = [
      GoalWithStats(
        goal: goal,
        completedToday: false,
        streak: 0,
        completedDates: {},
      ),
      ..._goals,
    ];
    notifyListeners();
  }

  Future<void> deleteGoal(String goalId) async {
    await _repository.deleteGoal(goalId);
    _goals = _goals.where((g) => g.goal.id != goalId).toList();
    notifyListeners();
  }

  Future<void> toggleToday(String goalId) async {
    final today = AppDateUtils.todayKey();
    final nowCompleted = await _repository.toggleCompletion(goalId, today);

    _goals = _goals.map((g) {
      if (g.goal.id != goalId) return g;
      final updatedDates = {...g.completedDates};
      if (nowCompleted) {
        updatedDates.add(today);
      } else {
        updatedDates.remove(today);
      }
      return GoalWithStats(
        goal: g.goal,
        completedToday: nowCompleted,
        streak: StreakCalculator.currentStreak(updatedDates),
        completedDates: updatedDates,
      );
    }).toList();
    notifyListeners();
  }
}
