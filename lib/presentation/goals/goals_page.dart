import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../data/providers/goal_providers.dart';
import '../../domain/entities.dart';
import '../widgets/empty_state.dart';
import 'goal_card.dart';
import 'goal_form_dialog.dart';

/// Goals tab: list of goals with progress tracking.
class GoalsPage extends ConsumerStatefulWidget {
  const GoalsPage({super.key});

  @override
  ConsumerState<GoalsPage> createState() => _GoalsPageState();
}

class _GoalsPageState extends ConsumerState<GoalsPage> {
  Future<void> _showForm([Goal? goal]) async {
    await showDialog<void>(
      context: context,
      builder: (context) => GoalFormDialog(goal: goal),
    );
  }

  Future<void> _confirmDelete(Goal goal) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Delete goal?'),
        content: Text('"${goal.title}" and its progress will be removed.'),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(false),
            child: const Text('Cancel'),
          ),
          FilledButton(
            onPressed: () => Navigator.of(context).pop(true),
            child: const Text('Delete'),
          ),
        ],
      ),
    );
    if (confirmed == true) {
      await ref.read(goalControllerProvider).delete(goal);
    }
  }

  @override
  Widget build(BuildContext context) {
    final goalsAsync = ref.watch(goalsProvider);

    return Scaffold(
      appBar: AppBar(title: const Text('Goals')),
      floatingActionButton: FloatingActionButton(
        tooltip: 'Add goal',
        onPressed: () => _showForm(),
        child: const Icon(Icons.add),
      ),
      body: goalsAsync.when(
        data: _buildList,
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (error, _) => const Center(child: Text('Could not load goals')),
      ),
    );
  }

  Widget _buildList(List<Goal> goals) {
    if (goals.isEmpty) {
      return const EmptyState(
        icon: Icons.flag_outlined,
        title: 'No goals yet',
        message: 'Goals break big ambitions into a daily rhythm. Tap + to start.',
      );
    }
    return ListView.builder(
      padding: const EdgeInsets.symmetric(vertical: 8),
      itemCount: goals.length,
      itemBuilder: (context, index) {
        final goal = goals[index];
        return GoalCard(
          goal: goal,
          onIncrement: () =>
              ref.read(goalControllerProvider).increment(goal),
          onDecrement: () =>
              ref.read(goalControllerProvider).decrement(goal),
          onEdit: () => _showForm(goal),
          onDelete: () => _confirmDelete(goal),
        );
      },
    );
  }
}
