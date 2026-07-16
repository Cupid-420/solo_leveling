import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';
import '../../core/utils/app_date_utils.dart';
import '../../core/widgets/progress_ring.dart';
import '../../providers/goal_provider.dart';

class GoalDetailScreen extends StatefulWidget {
  final String goalId;
  const GoalDetailScreen({super.key, required this.goalId});

  @override
  State<GoalDetailScreen> createState() => _GoalDetailScreenState();
}

class _GoalDetailScreenState extends State<GoalDetailScreen> {
  late DateTime _visibleMonth;

  @override
  void initState() {
    super.initState();
    final now = DateTime.now();
    _visibleMonth = DateTime(now.year, now.month);
  }

  void _changeMonth(int delta) {
    setState(() {
      _visibleMonth = DateTime(_visibleMonth.year, _visibleMonth.month + delta);
    });
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final provider = context.watch<GoalProvider>();
    final data = provider.goals.firstWhere((g) => g.goal.id == widget.goalId);
    final goal = data.goal;

    final daysInMonth =
        DateTime(_visibleMonth.year, _visibleMonth.month + 1, 0).day;
    final firstWeekday = DateTime(_visibleMonth.year, _visibleMonth.month, 1)
        .weekday;
    final leadingBlanks = firstWeekday % 7;

    return Scaffold(
      appBar: AppBar(title: Text(goal.title)),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          if (goal.description.isNotEmpty) ...[
            Text(goal.description, style: theme.textTheme.bodyMedium),
            const SizedBox(height: 16),
          ],
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: theme.colorScheme.surfaceContainerHigh,
              borderRadius: BorderRadius.circular(16),
            ),
            child: Row(
              children: [
                ProgressRing(percent: data.completionPercent, size: 68),
                const SizedBox(width: 16),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        '${DateFormat('MMM d').format(AppDateUtils.parseKey(goal.startDate))} '
                        '- ${DateFormat('MMM d, yyyy').format(AppDateUtils.parseKey(goal.endDate))}',
                        style: theme.textTheme.bodySmall
                            ?.copyWith(color: theme.colorScheme.outline),
                      ),
                      const SizedBox(height: 6),
                      Text(
                        goal.isFinished
                            ? 'Challenge finished'
                            : '${goal.daysRemaining} days remaining',
                        style: theme.textTheme.titleSmall
                            ?.copyWith(fontWeight: FontWeight.w700),
                      ),
                      const SizedBox(height: 4),
                      Row(
                        children: [
                          Icon(Icons.local_fire_department_rounded,
                              size: 15, color: theme.colorScheme.primary),
                          const SizedBox(width: 4),
                          Text('${data.streak} day streak',
                              style: theme.textTheme.labelSmall
                                  ?.copyWith(color: theme.colorScheme.primary)),
                        ],
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 20),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              IconButton(
                icon: const Icon(Icons.chevron_left),
                onPressed: () => _changeMonth(-1),
              ),
              Text(
                DateFormat('MMMM yyyy').format(_visibleMonth),
                style: theme.textTheme.titleMedium
                    ?.copyWith(fontWeight: FontWeight.w700),
              ),
              IconButton(
                icon: const Icon(Icons.chevron_right),
                onPressed: () => _changeMonth(1),
              ),
            ],
          ),
          const SizedBox(height: 8),
          const _WeekdayHeaderRow(),
          const SizedBox(height: 6),
          GridView.count(
            crossAxisCount: 7,
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            mainAxisSpacing: 6,
            crossAxisSpacing: 6,
            children: [
              for (int i = 0; i < leadingBlanks; i++) const SizedBox.shrink(),
              for (int day = 1; day <= daysInMonth; day++)
                _buildDayCell(context, day, data.completedDates, goal.startDate, goal.endDate),
            ],
          ),
          const SizedBox(height: 16),
          FilledButton.tonalIcon(
            onPressed: () => context.read<GoalProvider>().toggleToday(goal.id),
            icon: Icon(data.completedToday
                ? Icons.check_circle_rounded
                : Icons.radio_button_off_rounded),
            label: Text(data.completedToday
                ? "Marked done today"
                : "Mark today's progress done"),
          ),
        ],
      ),
    );
  }

  Widget _buildDayCell(BuildContext context, int day, Set<String> completedDates,
      String startDate, String endDate) {
    final theme = Theme.of(context);
    final date = DateTime(_visibleMonth.year, _visibleMonth.month, day);
    final key = AppDateUtils.keyFor(date);
    final isDone = completedDates.contains(key);
    final isToday = key == AppDateUtils.todayKey();
    final inRange = key.compareTo(startDate) >= 0 && key.compareTo(endDate) <= 0;

    return Container(
      alignment: Alignment.center,
      decoration: BoxDecoration(
        color: isDone
            ? theme.colorScheme.primary
            : inRange
                ? theme.colorScheme.surfaceContainerHighest
                : Colors.transparent,
        borderRadius: BorderRadius.circular(8),
        border: isToday
            ? Border.all(color: theme.colorScheme.primary, width: 1.5)
            : null,
      ),
      child: Text(
        '$day',
        style: TextStyle(
          fontSize: 12,
          fontWeight: FontWeight.w600,
          color: isDone
              ? theme.colorScheme.onPrimary
              : inRange
                  ? theme.colorScheme.onSurfaceVariant
                  : theme.colorScheme.outline.withOpacity(0.4),
        ),
      ),
    );
  }
}

/// Sun-Sat header labels shown above the calendar grid.
class _WeekdayHeaderRow extends StatelessWidget {
  const _WeekdayHeaderRow();

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    const labels = ['S', 'M', 'T', 'W', 'T', 'F', 'S'];
    return Row(
      children: labels
          .map((l) => Expanded(
                child: Center(
                  child: Text(
                    l,
                    style: theme.textTheme.labelSmall
                        ?.copyWith(color: theme.colorScheme.outline),
                  ),
                ),
              ))
          .toList(),
    );
  }
}
