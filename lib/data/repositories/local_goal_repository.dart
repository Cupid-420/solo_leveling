import '../../core/utils/id_generator.dart';
import '../local/database_helper.dart';
import '../models/goal_model.dart';
import 'goal_repository.dart';

class LocalGoalRepository implements GoalRepository {
  final DatabaseHelper _dbHelper = DatabaseHelper.instance;

  @override
  Future<GoalModel> createGoal(GoalModel goal) async {
    final db = await _dbHelper.database;
    await db.insert('goals', goal.toMap());
    return goal;
  }

  @override
  Future<void> updateGoal(GoalModel goal) async {
    final db = await _dbHelper.database;
    await db.update('goals', goal.toMap(), where: 'id = ?', whereArgs: [goal.id]);
  }

  @override
  Future<void> deleteGoal(String goalId) async {
    final db = await _dbHelper.database;
    await db.delete('goals', where: 'id = ?', whereArgs: [goalId]);
  }

  @override
  Future<List<GoalModel>> getGoals(String userId) async {
    final db = await _dbHelper.database;
    final rows = await db.query(
      'goals',
      where: 'user_id = ?',
      whereArgs: [userId],
      orderBy: 'start_date DESC',
    );
    return rows.map(GoalModel.fromMap).toList();
  }

  @override
  Future<bool> toggleCompletion(String goalId, String dateKey) async {
    final db = await _dbHelper.database;
    final existing = await db.query(
      'goal_logs',
      where: 'goal_id = ? AND date = ?',
      whereArgs: [goalId, dateKey],
      limit: 1,
    );

    if (existing.isEmpty) {
      await db.insert('goal_logs', {
        'id': IdGenerator.generate(),
        'goal_id': goalId,
        'date': dateKey,
        'completed': 1,
      });
      return true;
    }

    final currentlyCompleted = (existing.first['completed'] as int) == 1;
    final next = !currentlyCompleted;
    await db.update(
      'goal_logs',
      {'completed': next ? 1 : 0},
      where: 'goal_id = ? AND date = ?',
      whereArgs: [goalId, dateKey],
    );
    return next;
  }

  @override
  Future<Set<String>> getCompletedDates(String goalId) async {
    final db = await _dbHelper.database;
    final rows = await db.query(
      'goal_logs',
      columns: ['date'],
      where: 'goal_id = ? AND completed = 1',
      whereArgs: [goalId],
    );
    return rows.map((r) => r['date'] as String).toSet();
  }

  @override
  Future<bool> isCompletedOn(String goalId, String dateKey) async {
    final db = await _dbHelper.database;
    final rows = await db.query(
      'goal_logs',
      where: 'goal_id = ? AND date = ? AND completed = 1',
      whereArgs: [goalId, dateKey],
      limit: 1,
    );
    return rows.isNotEmpty;
  }
}
