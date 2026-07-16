import '../../core/utils/id_generator.dart';
import '../local/database_helper.dart';
import '../models/habit_model.dart';
import 'habit_repository.dart';

class LocalHabitRepository implements HabitRepository {
  final DatabaseHelper _dbHelper = DatabaseHelper.instance;

  @override
  Future<HabitModel> createHabit(HabitModel habit) async {
    final db = await _dbHelper.database;
    await db.insert('habits', habit.toMap());
    return habit;
  }

  @override
  Future<void> updateHabit(HabitModel habit) async {
    final db = await _dbHelper.database;
    await db.update('habits', habit.toMap(), where: 'id = ?', whereArgs: [habit.id]);
  }

  @override
  Future<void> deleteHabit(String habitId) async {
    final db = await _dbHelper.database;
    await db.delete('habits', where: 'id = ?', whereArgs: [habitId]);
  }

  @override
  Future<List<HabitModel>> getHabits(String userId) async {
    final db = await _dbHelper.database;
    final rows = await db.query(
      'habits',
      where: 'user_id = ?',
      whereArgs: [userId],
      orderBy: 'created_at DESC',
    );
    return rows.map(HabitModel.fromMap).toList();
  }

  @override
  Future<bool> toggleCompletion(String habitId, String dateKey) async {
    final db = await _dbHelper.database;
    final existing = await db.query(
      'habit_logs',
      where: 'habit_id = ? AND date = ?',
      whereArgs: [habitId, dateKey],
      limit: 1,
    );

    if (existing.isEmpty) {
      await db.insert('habit_logs', {
        'id': IdGenerator.generate(),
        'habit_id': habitId,
        'date': dateKey,
        'completed': 1,
      });
      return true;
    }

    final currentlyCompleted = (existing.first['completed'] as int) == 1;
    final next = !currentlyCompleted;
    await db.update(
      'habit_logs',
      {'completed': next ? 1 : 0},
      where: 'habit_id = ? AND date = ?',
      whereArgs: [habitId, dateKey],
    );
    return next;
  }

  @override
  Future<Set<String>> getCompletedDates(String habitId) async {
    final db = await _dbHelper.database;
    final rows = await db.query(
      'habit_logs',
      columns: ['date'],
      where: 'habit_id = ? AND completed = 1',
      whereArgs: [habitId],
    );
    return rows.map((r) => r['date'] as String).toSet();
  }

  @override
  Future<bool> isCompletedOn(String habitId, String dateKey) async {
    final db = await _dbHelper.database;
    final rows = await db.query(
      'habit_logs',
      where: 'habit_id = ? AND date = ? AND completed = 1',
      whereArgs: [habitId, dateKey],
      limit: 1,
    );
    return rows.isNotEmpty;
  }
}
