import 'package:flutter/material.dart';
import '../core/utils/app_date_utils.dart';
import '../core/utils/id_generator.dart';
import '../data/models/task_model.dart';
import '../data/repositories/task_repository.dart';

/// Manages tasks for a single selected date (defaults to today). The
/// dashboard and calendar screens can point this at any date; the
/// tasks list screen normally just uses today.
class TaskProvider extends ChangeNotifier {
  final TaskRepository _repository;
  TaskProvider(this._repository);

  List<TaskModel> _tasks = [];
  List<TaskModel> get tasks => _tasks;

  String _selectedDate = AppDateUtils.todayKey();
  String get selectedDate => _selectedDate;

  bool _isLoading = false;
  bool get isLoading => _isLoading;

  int get completedCount => _tasks.where((t) => t.isCompleted).length;
  int get totalCount => _tasks.length;
  double get completionRate => totalCount == 0 ? 0 : completedCount / totalCount;

  Future<void> loadForDate(String userId, {String? dateKey}) async {
    _selectedDate = dateKey ?? AppDateUtils.todayKey();
    _isLoading = true;
    notifyListeners();
    try {
      _tasks = await _repository.getTasksForDate(userId, _selectedDate);
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<void> addTask({
    required String userId,
    required String title,
    required String description,
    required TaskPriority priority,
    String? dateKey,
  }) async {
    final task = TaskModel(
      id: IdGenerator.generate(),
      userId: userId,
      title: title.trim(),
      description: description.trim(),
      priority: priority,
      date: dateKey ?? _selectedDate,
      createdAt: DateTime.now().toIso8601String(),
    );
    await _repository.createTask(task);
    if (task.date == _selectedDate) {
      _tasks = [task, ..._tasks];
      notifyListeners();
    }
  }

  Future<void> updateTask(TaskModel task) async {
    await _repository.updateTask(task);
    _tasks = _tasks.map((t) => t.id == task.id ? task : t).toList();
    notifyListeners();
  }

  Future<void> deleteTask(String taskId) async {
    await _repository.deleteTask(taskId);
    _tasks = _tasks.where((t) => t.id != taskId).toList();
    notifyListeners();
  }

  Future<void> toggleCompleted(TaskModel task) async {
    final next = !task.isCompleted;
    await _repository.setCompleted(task.id, next);
    _tasks = _tasks
        .map((t) => t.id == task.id ? t.copyWith(isCompleted: next) : t)
        .toList();
    notifyListeners();
  }
}
