import '../models/task_model.dart';

/// Contract for task storage. See auth_repository.dart for the
/// rationale behind this interface + local-implementation pattern.
abstract class TaskRepository {
  Future<TaskModel> createTask(TaskModel task);
  Future<void> updateTask(TaskModel task);
  Future<void> deleteTask(String taskId);
  Future<void> setCompleted(String taskId, bool isCompleted);

  /// All tasks for a user scheduled on a specific yyyy-MM-dd date.
  Future<List<TaskModel>> getTasksForDate(String userId, String dateKey);

  /// All tasks for a user, newest first (used for search/history).
  Future<List<TaskModel>> getAllTasks(String userId);
}
