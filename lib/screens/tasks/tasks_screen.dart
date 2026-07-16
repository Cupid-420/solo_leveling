import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../core/utils/app_date_utils.dart';
import '../../core/widgets/confirm_dialog.dart';
import '../../core/widgets/empty_state.dart';
import '../../core/widgets/task_card.dart';
import '../../data/models/task_model.dart';
import '../../providers/auth_provider.dart';
import '../../providers/task_provider.dart';
import 'task_form_screen.dart';

/// Full task list for the currently selected date (defaults to
/// today). Supports filtering by priority and swiping to a different
/// day via the date header.
class TasksScreen extends StatefulWidget {
  const TasksScreen({super.key});

  @override
  State<TasksScreen> createState() => _TasksScreenState();
}

class _TasksScreenState extends State<TasksScreen> {
  bool _loaded = false;
  TaskPriority? _filter;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (!_loaded) {
      _loaded = true;
      WidgetsBinding.instance.addPostFrameCallback((_) => _load());
    }
  }

  Future<void> _load({String? dateKey}) async {
    final userId = context.read<AuthProvider>().currentUser?.id;
    if (userId == null) return;
    await context.read<TaskProvider>().loadForDate(userId, dateKey: dateKey);
  }

  Future<void> _pickDate() async {
    final provider = context.read<TaskProvider>();
    final picked = await showDatePicker(
      context: context,
      initialDate: AppDateUtils.parseKey(provider.selectedDate),
      firstDate: DateTime(2020),
      lastDate: DateTime(2100),
    );
    if (picked != null) {
      await _load(dateKey: AppDateUtils.keyFor(picked));
    }
  }

  Future<void> _openForm({TaskModel? existing}) async {
    final userId = context.read<AuthProvider>().currentUser!.id;
    await Navigator.of(context).push(
      MaterialPageRoute(
        builder: (_) => TaskFormScreen(userId: userId, existing: existing),
      ),
    );
  }

  Future<void> _delete(TaskModel task) async {
    final confirmed = await showConfirmDialog(
      context,
      title: 'Delete task?',
      message: '"${task.title}" will be removed permanently.',
      confirmLabel: 'Delete',
    );
    if (confirmed) {
      await context.read<TaskProvider>().deleteTask(task.id);
    }
  }

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<TaskProvider>();
    final theme = Theme.of(context);

    final visibleTasks = _filter == null
        ? provider.tasks
        : provider.tasks.where((t) => t.priority == _filter).toList();

    final isToday = provider.selectedDate == AppDateUtils.todayKey();

    return Scaffold(
      appBar: AppBar(
        title: const Text('Tasks'),
        actions: [
          IconButton(
            icon: const Icon(Icons.calendar_today_outlined),
            onPressed: _pickDate,
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: () => _openForm(),
        child: const Icon(Icons.add),
      ),
      body: RefreshIndicator(
        onRefresh: () => _load(dateKey: provider.selectedDate),
        child: ListView(
          padding: const EdgeInsets.fromLTRB(16, 12, 16, 24),
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  isToday
                      ? 'Today'
                      : AppDateUtils.displayDate(
                          AppDateUtils.parseKey(provider.selectedDate)),
                  style: theme.textTheme.titleMedium
                      ?.copyWith(fontWeight: FontWeight.w700),
                ),
                Text(
                  '${provider.completedCount}/${provider.totalCount} done',
                  style: theme.textTheme.bodySmall
                      ?.copyWith(color: theme.colorScheme.outline),
                ),
              ],
            ),
            const SizedBox(height: 10),
            SizedBox(
              height: 36,
              child: ListView(
                scrollDirection: Axis.horizontal,
                children: [
                  _FilterChip(
                    label: 'All',
                    selected: _filter == null,
                    onTap: () => setState(() => _filter = null),
                  ),
                  const SizedBox(width: 8),
                  ...TaskPriority.values.map((p) => Padding(
                        padding: const EdgeInsets.only(right: 8),
                        child: _FilterChip(
                          label: p.label,
                          selected: _filter == p,
                          onTap: () => setState(() => _filter = p),
                        ),
                      )),
                ],
              ),
            ),
            const SizedBox(height: 14),
            if (provider.isLoading)
              const Padding(
                padding: EdgeInsets.symmetric(vertical: 40),
                child: Center(child: CircularProgressIndicator()),
              )
            else if (visibleTasks.isEmpty)
              const EmptyState(
                icon: Icons.check_circle_outline,
                title: 'Nothing here yet',
                subtitle: 'Tap + to add a task for this day.',
              )
            else
              ...visibleTasks.map((task) => Padding(
                    padding: const EdgeInsets.only(bottom: 8),
                    child: TaskCard(
                      task: task,
                      onToggle: () => provider.toggleCompleted(task),
                      onTap: () => _openForm(existing: task),
                      onDelete: () => _delete(task),
                    ),
                  )),
          ],
        ),
      ),
    );
  }
}

class _FilterChip extends StatelessWidget {
  final String label;
  final bool selected;
  final VoidCallback onTap;

  const _FilterChip({
    required this.label,
    required this.selected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return ChoiceChip(
      label: Text(label),
      selected: selected,
      onSelected: (_) => onTap(),
      selectedColor: theme.colorScheme.primaryContainer,
      showCheckmark: false,
    );
  }
}
