import '../local/database_helper.dart';
import '../models/task_model.dart';
import 'task_repository.dart';

class LocalTaskRepository implements TaskRepository {
  final DatabaseHelper _dbHelper = DatabaseHelper.instance;

  @override
  Future<TaskModel> createTask(TaskModel task) async {
    final db = await _dbHelper.database;
    await db.insert('tasks', task.toMap());
    return task;
  }

  @override
  Future<void> updateTask(TaskModel task) async {
    final db = await _dbHelper.database;
    await db.update('tasks', task.toMap(), where: 'id = ?', whereArgs: [task.id]);
  }

  @override
  Future<void> deleteTask(String taskId) async {
    final db = await _dbHelper.database;
    await db.delete('tasks', where: 'id = ?', whereArgs: [taskId]);
  }

  @override
  Future<void> setCompleted(String taskId, bool isCompleted) async {
    final db = await _dbHelper.database;
    await db.update(
      'tasks',
      {'is_completed': isCompleted ? 1 : 0},
      where: 'id = ?',
      whereArgs: [taskId],
    );
  }

  @override
  Future<List<TaskModel>> getTasksForDate(String userId, String dateKey) async {
    final db = await _dbHelper.database;
    final rows = await db.query(
      'tasks',
      where: 'user_id = ? AND date = ?',
      whereArgs: [userId, dateKey],
      orderBy: 'created_at DESC',
    );
    return rows.map(TaskModel.fromMap).toList();
  }

  @override
  Future<List<TaskModel>> getAllTasks(String userId) async {
    final db = await _dbHelper.database;
    final rows = await db.query(
      'tasks',
      where: 'user_id = ?',
      whereArgs: [userId],
      orderBy: 'date DESC, created_at DESC',
    );
    return rows.map(TaskModel.fromMap).toList();
  }
}
