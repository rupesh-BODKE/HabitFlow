import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../data/providers/goal_providers.dart';
import '../../domain/entities.dart';
import '../../l10n/app_localizations.dart';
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
    final l10n = AppLocalizations.of(context)!;
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(l10n.deleteGoalQ),
        content: Text(l10n.deleteGoalBody(goal.title)),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(false),
            child: Text(l10n.cancel),
          ),
          FilledButton(
            onPressed: () => Navigator.of(context).pop(true),
            child: Text(l10n.delete),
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
    final l10n = AppLocalizations.of(context)!;
    final goalsAsync = ref.watch(goalsProvider);

    return Scaffold(
      appBar: AppBar(title: Text(l10n.goalsTitle)),
      floatingActionButton: FloatingActionButton(
        tooltip: l10n.addGoal,
        onPressed: () => _showForm(),
        child: const Icon(Icons.add),
      ),
      body: goalsAsync.when(
        data: (goals) => _buildList(goals, l10n),
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (error, _) => Center(child: Text(l10n.couldNotLoadGoals)),
      ),
    );
  }

  Widget _buildList(List<Goal> goals, AppLocalizations l10n) {
    if (goals.isEmpty) {
      return EmptyState(
        icon: Icons.flag_outlined,
        title: l10n.noGoalsYet,
        message: l10n.noGoalsMessage,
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
