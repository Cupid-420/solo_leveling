import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../core/utils/app_date_utils.dart';
import '../../core/widgets/empty_state.dart';
import '../../core/widgets/goal_card.dart';
import '../../core/widgets/habit_card.dart';
import '../../core/widgets/section_header.dart';
import '../../core/widgets/stat_card.dart';
import '../../core/widgets/task_card.dart';
import '../../providers/auth_provider.dart';
import '../../providers/goal_provider.dart';
import '../../providers/habit_provider.dart';
import '../../providers/task_provider.dart';

/// The app's home tab: a snapshot of "what does today look like".
/// Pulls from all three providers (tasks/habits/goals) so the user
/// never has to hop between tabs just to see where they stand.
class DashboardScreen extends StatefulWidget {
  const DashboardScreen({super.key});

  @override
  State<DashboardScreen> createState() => _DashboardScreenState();
}

class _DashboardScreenState extends State<DashboardScreen> {
  bool _loaded = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (!_loaded) {
      _loaded = true;
      WidgetsBinding.instance.addPostFrameCallback((_) => _loadAll());
    }
  }

  Future<void> _loadAll() async {
    final userId = context.read<AuthProvider>().currentUser?.id;
    if (userId == null) return;
    await Future.wait([
      context.read<TaskProvider>().loadForDate(userId),
      context.read<HabitProvider>().loadHabits(userId),
      context.read<GoalProvider>().loadGoals(userId),
    ]);
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final user = context.watch<AuthProvider>().currentUser;
    final taskProvider = context.watch<TaskProvider>();
    final habitProvider = context.watch<HabitProvider>();
    final goalProvider = context.watch<GoalProvider>();

    final todayTasks = taskProvider.tasks;
    final habits = habitProvider.habits;
    final activeGoals = goalProvider.activeGoals;

    final habitsCompletedToday = habits.where((h) => h.completedToday).length;
    final bestHabitStreak = habits.isEmpty
        ? 0
        : habits.map((h) => h.streak).reduce((a, b) => a > b ? a : b);

    return Scaffold(
      appBar: AppBar(
        title: Text('Hi, ${user?.name.split(' ').first ?? 'there'} 👋'),
      ),
      body: RefreshIndicator(
        onRefresh: _loadAll,
        child: ListView(
          padding: const EdgeInsets.fromLTRB(16, 0, 16, 24),
          children: [
            Text(
              AppDateUtils.displayDate(DateTime.now()),
              style: theme.textTheme.bodyMedium
                  ?.copyWith(color: theme.colorScheme.outline),
            ),
            const SizedBox(height: 16),

            // ---- Stat row ----
            SizedBox(
              height: 96,
              child: ListView(
                scrollDirection: Axis.horizontal,
                children: [
                  StatCard(
                    icon: Icons.check_circle_outline,
                    value: '${taskProvider.completedCount}/${taskProvider.totalCount}',
                    label: "Today's tasks",
                  ),
                  const SizedBox(width: 10),
                  StatCard(
                    icon: Icons.local_fire_department_rounded,
                    value: '$bestHabitStreak',
                    label: 'Best streak',
                  ),
                  const SizedBox(width: 10),
                  StatCard(
                    icon: Icons.repeat_rounded,
                    value: '$habitsCompletedToday/${habits.length}',
                    label: 'Habits today',
                  ),
                  const SizedBox(width: 10),
                  StatCard(
                    icon: Icons.flag_rounded,
                    value: '${activeGoals.length}',
                    label: 'Active goals',
                  ),
                ],
              ),
            ),

            // ---- Today's tasks ----
            SectionHeader(title: "Today's Tasks"),
            if (taskProvider.isLoading)
              const Padding(
                padding: EdgeInsets.symmetric(vertical: 24),
                child: Center(child: CircularProgressIndicator()),
              )
            else if (todayTasks.isEmpty)
              const EmptyState(
                icon: Icons.check_circle_outline,
                title: 'No tasks for today',
                subtitle: 'Add one from the Tasks tab to get started.',
              )
            else
              ...todayTasks.take(4).map((task) => Padding(
                    padding: const EdgeInsets.only(bottom: 8),
                    child: TaskCard(
                      task: task,
                      onToggle: () => taskProvider.toggleCompleted(task),
                    ),
                  )),

            const SizedBox(height: 8),

            // ---- Active goals ----
            SectionHeader(title: 'Active Goals'),
            if (activeGoals.isEmpty)
              const EmptyState(
                icon: Icons.flag_outlined,
                title: 'No active challenges',
                subtitle: 'Start a "30 Days" challenge from the Goals tab.',
              )
            else
              ...activeGoals.take(2).map((g) => Padding(
                    padding: const EdgeInsets.only(bottom: 8),
                    child: GoalCard(
                      data: g,
                      onToggleToday: () => goalProvider.toggleToday(g.goal.id),
                    ),
                  )),

            const SizedBox(height: 8),

            // ---- Habit streaks ----
            SectionHeader(title: 'Habits'),
            if (habits.isEmpty)
              const EmptyState(
                icon: Icons.repeat_rounded,
                title: 'No habits yet',
                subtitle: 'Add a daily habit from the Habits tab.',
              )
            else
              ...habits.take(3).map((h) => Padding(
                    padding: const EdgeInsets.only(bottom: 8),
                    child: HabitCard(
                      data: h,
                      onToggleToday: () =>
                          habitProvider.toggleToday(h.habit.id),
                    ),
                  )),
          ],
        ),
      ),
    );
  }
}
