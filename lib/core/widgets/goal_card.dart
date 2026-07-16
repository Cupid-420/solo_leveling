import 'package:flutter/material.dart';
import '../../providers/goal_provider.dart';
import 'progress_ring.dart';

/// Card for a single goal challenge: title, date range summary,
/// completion ring, days remaining, and a tap target for today.
class GoalCard extends StatelessWidget {
  final GoalWithStats data;
  final VoidCallback onToggleToday;
  final VoidCallback? onTap;
  final VoidCallback? onDelete;

  const GoalCard({
    super.key,
    required this.data,
    required this.onToggleToday,
    this.onTap,
    this.onDelete,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final goal = data.goal;

    return Card(
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(16),
        child: Padding(
          padding: const EdgeInsets.all(14),
          child: Row(
            children: [
              ProgressRing(percent: data.completionPercent, size: 52),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Expanded(
                          child: Text(
                            goal.title,
                            style: theme.textTheme.bodyLarge
                                ?.copyWith(fontWeight: FontWeight.w700),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                          ),
                        ),
                        if (onDelete != null)
                          IconButton(
                            icon: const Icon(Icons.delete_outline, size: 20),
                            onPressed: onDelete,
                            color: theme.colorScheme.outline,
                            padding: EdgeInsets.zero,
                            constraints: const BoxConstraints(),
                          ),
                      ],
                    ),
                    const SizedBox(height: 4),
                    Text(
                      goal.isFinished
                          ? 'Challenge finished'
                          : '${goal.daysRemaining} days remaining',
                      style: theme.textTheme.bodySmall
                          ?.copyWith(color: theme.colorScheme.outline),
                    ),
                    const SizedBox(height: 8),
                    Row(
                      children: [
                        Icon(Icons.local_fire_department_rounded,
                            size: 15, color: theme.colorScheme.primary),
                        const SizedBox(width: 4),
                        Text(
                          '${data.streak} day streak',
                          style: theme.textTheme.labelSmall
                              ?.copyWith(color: theme.colorScheme.primary),
                        ),
                        const Spacer(),
                        InkWell(
                          onTap: onToggleToday,
                          customBorder: const CircleBorder(),
                          child: Padding(
                            padding: const EdgeInsets.all(4),
                            child: Icon(
                              data.completedToday
                                  ? Icons.check_circle_rounded
                                  : Icons.radio_button_off_rounded,
                              color: data.completedToday
                                  ? theme.colorScheme.primary
                                  : theme.colorScheme.outline,
                              size: 24,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
