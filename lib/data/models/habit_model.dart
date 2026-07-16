/// A recurring habit the user wants to build (e.g. "Drink water",
/// "Read 20 minutes"). Unlike a task, a habit repeats indefinitely and
/// its completion is tracked per-day in [HabitLogModel].
class HabitModel {
  final String id;
  final String userId;
  final String title;
  final String description;
  final String createdAt; // ISO-8601

  const HabitModel({
    required this.id,
    required this.userId,
    required this.title,
    this.description = '',
    required this.createdAt,
  });

  HabitModel copyWith({String? title, String? description}) {
    return HabitModel(
      id: id,
      userId: userId,
      title: title ?? this.title,
      description: description ?? this.description,
      createdAt: createdAt,
    );
  }

  Map<String, dynamic> toMap() => {
        'id': id,
        'user_id': userId,
        'title': title,
        'description': description,
        'created_at': createdAt,
      };

  factory HabitModel.fromMap(Map<String, dynamic> map) => HabitModel(
        id: map['id'] as String,
        userId: map['user_id'] as String,
        title: map['title'] as String,
        description: map['description'] as String? ?? '',
        createdAt: map['created_at'] as String,
      );
}

/// One row = "was this habit completed on this date?".
/// There is at most one log per (habitId, date) pair - see the UNIQUE
/// constraint in database_helper.dart.
class HabitLogModel {
  final String id;
  final String habitId;
  final String date; // yyyy-MM-dd
  final bool completed;

  const HabitLogModel({
    required this.id,
    required this.habitId,
    required this.date,
    required this.completed,
  });

  Map<String, dynamic> toMap() => {
        'id': id,
        'habit_id': habitId,
        'date': date,
        'completed': completed ? 1 : 0,
      };

  factory HabitLogModel.fromMap(Map<String, dynamic> map) => HabitLogModel(
        id: map['id'] as String,
        habitId: map['habit_id'] as String,
        date: map['date'] as String,
        completed: (map['completed'] as int? ?? 0) == 1,
      );
}
