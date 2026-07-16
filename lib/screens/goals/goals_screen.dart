import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../core/widgets/confirm_dialog.dart';
import '../../core/widgets/empty_state.dart';
import '../../core/widgets/goal_card.dart';
import '../../providers/auth_provider.dart';
import '../../providers/goal_provider.dart';
import 'goal_detail_screen.dart';
import 'goal_form_screen.dart';

class GoalsScreen extends StatefulWidget {
  const GoalsScreen({super.key});

  @override
  State<GoalsScreen> createState() => _GoalsScreenState();
}

class _GoalsScreenState extends State<GoalsScreen> {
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
    await context.read<GoalProvider>().loadGoals(userId);
  }

  Future<void> _openForm() async {
    final userId = context.read<AuthProvider>().currentUser!.id;
    await Navigator.of(context).push(
      MaterialPageRoute(builder: (_) => GoalFormScreen(userId: userId)),
    );
  }

  Future<void> _delete(String goalId, String title) async {
    final confirmed = await showConfirmDialog(
      context,
      title: 'Delete goal?',
      message: '"$title" and its full progress history will be removed.',
      confirmLabel: 'Delete',
    );
    if (confirmed) {
      await context.read<GoalProvider>().deleteGoal(goalId);
    }
  }

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<GoalProvider>();

    return Scaffold(
      appBar: AppBar(title: const Text('Goals')),
      floatingActionButton: FloatingActionButton(
        onPressed: _openForm,
        child: const Icon(Icons.add),
      ),
      body: RefreshIndicator(
        onRefresh: _load,
        child: provider.isLoading
            ? const Center(child: CircularProgressIndicator())
            : provider.goals.isEmpty
                ? ListView(
                    children: const [
                      EmptyState(
                        icon: Icons.flag_outlined,
                        title: 'No goal challenges yet',
                        subtitle:
                            'Tap + to start one, like\n"30 Days Java Challenge".',
                      ),
                    ],
                  )
                : ListView(
                    padding: const EdgeInsets.fromLTRB(16, 12, 16, 24),
                    children: provider.goals
                        .map((g) => Padding(
                              padding: const EdgeInsets.only(bottom: 8),
                              child: GoalCard(
                                data: g,
                                onToggleToday: () =>
                                    provider.toggleToday(g.goal.id),
                                onTap: () => Navigator.of(context).push(
                                  MaterialPageRoute(
                                    builder: (_) =>
                                        GoalDetailScreen(goalId: g.goal.id),
                                  ),
                                ),
                                onDelete: () => _delete(g.goal.id, g.goal.title),
                              ),
                            ))
                        .toList(),
                  ),
      ),
    );
  }
}
