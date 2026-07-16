/// Priority levels a task can have.
enum TaskPriority { low, medium, high }

/// Helpers to convert TaskPriority to/from the plain string we store in
/// the database (SQLite has no native enum type).
extension TaskPriorityX on TaskPriority {
  String get label {
    switch (this) {
      case TaskPriority.low:
        return 'Low';
      case TaskPriority.medium:
        return 'Medium';
      case TaskPriority.high:
        return 'High';
    }
  }

  String get dbValue => name; // 'low' | 'medium' | 'high'

  static TaskPriority fromDb(String value) {
    return TaskPriority.values.firstWhere(
      (p) => p.name == value,
      orElse: () => TaskPriority.medium,
    );
  }
}

/// A single daily task belonging to a user.
///
/// `date` is the calendar day (yyyy-MM-dd) this task is scheduled for,
/// which is what lets the dashboard show "today's tasks" and the
/// calendar screen show tasks per day.
class TaskModel {
  final String id;
  final String userId;
  final String title;
  final String description;
  final TaskPriority priority;
  final bool isCompleted;
  final String date; // yyyy-MM-dd
  final String createdAt; // ISO-8601

  const TaskModel({
    required this.id,
    required this.userId,
    required this.title,
    this.description = '',
    this.priority = TaskPriority.medium,
    this.isCompleted = false,
    required this.date,
    required this.createdAt,
  });

  TaskModel copyWith({
    String? title,
    String? description,
    TaskPriority? priority,
    bool? isCompleted,
    String? date,
  }) {
    return TaskModel(
      id: id,
      userId: userId,
      title: title ?? this.title,
      description: description ?? this.description,
      priority: priority ?? this.priority,
      isCompleted: isCompleted ?? this.isCompleted,
      date: date ?? this.date,
      createdAt: createdAt,
    );
  }

  Map<String, dynamic> toMap() => {
        'id': id,
        'user_id': userId,
        'title': title,
        'description': description,
        'priority': priority.dbValue,
        'is_completed': isCompleted ? 1 : 0,
        'date': date,
        'created_at': createdAt,
      };

  factory TaskModel.fromMap(Map<String, dynamic> map) => TaskModel(
        id: map['id'] as String,
        userId: map['user_id'] as String,
        title: map['title'] as String,
        description: map['description'] as String? ?? '',
        priority: TaskPriorityX.fromDb(map['priority'] as String? ?? 'medium'),
        isCompleted: (map['is_completed'] as int? ?? 0) == 1,
        date: map['date'] as String,
        createdAt: map['created_at'] as String,
      );
}
