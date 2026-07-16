import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../core/widgets/confirm_dialog.dart';
import '../../core/widgets/empty_state.dart';
import '../../core/widgets/habit_card.dart';
import '../../providers/auth_provider.dart';
import '../../providers/habit_provider.dart';
import 'habit_detail_screen.dart';
import 'habit_form_screen.dart';

class HabitsScreen extends StatefulWidget {
  const HabitsScreen({super.key});

  @override
  State<HabitsScreen> createState() => _HabitsScreenState();
}

class _HabitsScreenState extends State<HabitsScreen> {
  bool _loaded = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (!_loaded) {
      _loaded = true;
      WidgetsBinding.instance.addPostFrameCallback((_) => _load());
    }
  }

  Future<void> _load() async {
    final userId = context.read<AuthProvider>().currentUser?.id;
    if (userId == null) return;
    await context.read<HabitProvider>().loadHabits(userId);
  }

  Future<void> _openForm() async {
    final userId = context.read<AuthProvider>().currentUser!.id;
    await Navigator.of(context).push(
      MaterialPageRoute(builder: (_) => HabitFormScreen(userId: userId)),
    );
  }

  Future<void> _delete(String habitId, String title) async {
    final confirmed = await showConfirmDialog(
      context,
      title: 'Delete habit?',
      message: '"$title" and its full history will be removed.',
      confirmLabel: 'Delete',
    );
    if (confirmed) {
      await context.read<HabitProvider>().deleteHabit(habitId);
    }
  }

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<HabitProvider>();

    return Scaffold(
      appBar: AppBar(title: const Text('Habits')),
      floatingActionButton: FloatingActionButton(
        onPressed: _openForm,
        child: const Icon(Icons.add),
      ),
      body: RefreshIndicator(
        onRefresh: _load,
        child: provider.isLoading
            ? const Center(child: CircularProgressIndicator())
            : provider.habits.isEmpty
                ? ListView(
                    children: const [
                      EmptyState(
                        icon: Icons.repeat_rounded,
                        title: 'No habits yet',
                        subtitle:
                            'Tap + to create a recurring habit, like\n"Drink 2L water" or "Read 20 minutes".',
                      ),
                    ],
                  )
                : ListView(
                    padding: const EdgeInsets.fromLTRB(16, 12, 16, 24),
                    children: provider.habits
                        .map((h) => Padding(
                              padding: const EdgeInsets.only(bottom: 8),
                              child: HabitCard(
                                data: h,
                                onToggleToday: () =>
                                    provider.toggleToday(h.habit.id),
                                onTap: () => Navigator.of(context).push(
                                  MaterialPageRoute(
                                    builder: (_) =>
                                        HabitDetailScreen(habitId: h.habit.id),
                                  ),
                                ),
                                onDelete: () =>
                                    _delete(h.habit.id, h.habit.title),
                              ),
                            ))
                        .toList(),
                  ),
      ),
    );
  }
}
