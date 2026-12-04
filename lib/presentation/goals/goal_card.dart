import 'package:flutter/material.dart';

import '../../domain/entities.dart';
import '../../l10n/app_localizations.dart';

/// A goal with its progress bar and day-tracking actions.
class GoalCard extends StatelessWidget {
  final Goal goal;
  final VoidCallback onIncrement;
  final VoidCallback onDecrement;
  final VoidCallback onEdit;
  final VoidCallback onDelete;

  const GoalCard({
    super.key,
    required this.goal,
    required this.onIncrement,
    required this.onDecrement,
    required this.onEdit,
    required this.onDelete,
  });

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final l10n = AppLocalizations.of(context)!;
    return Card(
      margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
      child: Padding(
        padding: const EdgeInsets.fromLTRB(16, 12, 8, 12),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Expanded(
                  child: Text(
                    goal.title,
                    style: Theme.of(context).textTheme.titleMedium,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
                if (goal.isComplete)
                  Padding(
                    padding: const EdgeInsets.only(right: 8),
                    child: Tooltip(
                      message: l10n.goalComplete,
                      child: Icon(Icons.emoji_events, color: scheme.tertiary),
                    ),
                  ),
                IconButton(
                  tooltip: l10n.undoADay,
                  onPressed: goal.completedDays > 0 ? onDecrement : null,
                  icon: const Icon(Icons.remove_circle_outline),
                ),
                IconButton(
                  tooltip: l10n.markADayComplete,
                  onPressed: goal.isComplete ? null : onIncrement,
                  icon: const Icon(Icons.add_circle_outline),
                ),
                PopupMenuButton<String>(
                  tooltip: l10n.goalOptions,
                  onSelected: (value) {
                    switch (value) {
                      case 'edit':
                        onEdit();
                      case 'delete':
                        onDelete();
                    }
                  },
                  itemBuilder: (context) => [
                    PopupMenuItem(value: 'edit', child: Text(l10n.edit)),
                    PopupMenuItem(value: 'delete', child: Text(l10n.delete)),
                  ],
                ),
              ],
            ),
            const SizedBox(height: 4),
            Padding(
              padding: const EdgeInsets.only(right: 8),
              child: Text(
                goal.isComplete
                    ? l10n.goalProgressDone(
                        goal.completedDays,
                        goal.targetDays,
                        (goal.progress * 100).toStringAsFixed(0),
                      )
                    : l10n.goalProgress(
                        goal.completedDays,
                        goal.targetDays,
                        (goal.progress * 100).toStringAsFixed(0),
                        goal.daysRemaining,
                      ),
                style: Theme.of(context)
                    .textTheme
                    .bodySmall
                    ?.copyWith(color: scheme.onSurfaceVariant),
              ),
            ),
            const SizedBox(height: 8),
            ClipRRect(
              borderRadius: BorderRadius.circular(4),
              child: LinearProgressIndicator(
                value: goal.progress,
                minHeight: 6,
                backgroundColor: scheme.surfaceContainerHighest,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
