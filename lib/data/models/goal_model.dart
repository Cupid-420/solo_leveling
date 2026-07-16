import 'package:intl/intl.dart';

/// A time-boxed challenge/goal, e.g. "30 Days Java Challenge".
/// Progress is tracked day-by-day via [GoalLogModel], the same pattern
/// as habits, which is what lets us compute a completion percentage
/// and "days remaining" without storing those as separate fields that
/// could go stale.
class GoalModel {
  final String id;
  final String userId;
  final String title;
  final String description;
  final String startDate; // yyyy-MM-dd
  final String endDate; // yyyy-MM-dd
  final String createdAt; // ISO-8601

  const GoalModel({
    required this.id,
    required this.userId,
    required this.title,
    this.description = '',
    required this.startDate,
    required this.endDate,
    required this.createdAt,
  });

  /// Total number of days in the challenge, inclusive of both ends.
  /// "30 Days Java Challenge" from Jan 1 to Jan 30 -> 30.
  int get totalDays {
    final start = DateTime.parse(startDate);
    final end = DateTime.parse(endDate);
    return end.difference(start).inDays + 1;
  }

  /// Days left counting from today, clamped to [0, totalDays].
  int get daysRemaining {
    final end = DateTime.parse(endDate);
    final today = DateTime.now();
    final todayDateOnly = DateTime(today.year, today.month, today.day);
    final diff = end.difference(todayDateOnly).inDays;
    if (diff < 0) return 0;
    return diff;
  }

  bool get isActive {
    final today = DateFormat('yyyy-MM-dd').format(DateTime.now());
    return today.compareTo(startDate) >= 0 && today.compareTo(endDate) <= 0;
  }

  bool get isFinished {
    final today = DateFormat('yyyy-MM-dd').format(DateTime.now());
    return today.compareTo(endDate) > 0;
  }

  Map<String, dynamic> toMap() => {
        'id': id,
        'user_id': userId,
        'title': title,
        'description': description,
        'start_date': startDate,
        'end_date': endDate,
        'created_at': createdAt,
      };

  factory GoalModel.fromMap(Map<String, dynamic> map) => GoalModel(
        id: map['id'] as String,
        userId: map['user_id'] as String,
        title: map['title'] as String,
        description: map['description'] as String? ?? '',
        startDate: map['start_date'] as String,
        endDate: map['end_date'] as String,
        createdAt: map['created_at'] as String,
      );
}

/// One row = "did the user hit their goal on this date?".
class GoalLogModel {
  final String id;
  final String goalId;
  final String date; // yyyy-MM-dd
  final bool completed;

  const GoalLogModel({
    required this.id,
    required this.goalId,
    required this.date,
    required this.completed,
  });

  Map<String, dynamic> toMap() => {
        'id': id,
        'goal_id': goalId,
        'date': date,
        'completed': completed ? 1 : 0,
      };

  factory GoalLogModel.fromMap(Map<String, dynamic> map) => GoalLogModel(
        id: map['id'] as String,
        goalId: map['goal_id'] as String,
        date: map['date'] as String,
        completed: (map['completed'] as int? ?? 0) == 1,
      );
}
