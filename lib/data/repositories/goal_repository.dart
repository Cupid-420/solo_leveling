import '../models/goal_model.dart';

abstract class GoalRepository {
  Future<GoalModel> createGoal(GoalModel goal);
  Future<void> updateGoal(GoalModel goal);
  Future<void> deleteGoal(String goalId);
  Future<List<GoalModel>> getGoals(String userId);

  Future<bool> toggleCompletion(String goalId, String dateKey);
  Future<Set<String>> getCompletedDates(String goalId);
  Future<bool> isCompletedOn(String goalId, String dateKey);
}
