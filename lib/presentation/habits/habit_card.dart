import 'package:flutter/material.dart';

import '../../core/utils/date_utils.dart';
import '../../domain/entities.dart';
import '../../l10n/app_localizations.dart';

/// A single habit row: completion toggle, name, schedule and a menu.
class HabitCard extends StatelessWidget {
  final Habit habit;
  final VoidCallback onToggle;
  final VoidCallback onEdit;
  final VoidCallback onBackfill;
  final VoidCallback onDelete;

  const HabitCard({
    super.key,
    required this.habit,
    required this.onToggle,
    required this.onEdit,
    required this.onBackfill,
    required this.onDelete,
  });

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final l10n = AppLocalizations.of(context)!;
    final completed = habit.isCompletedToday;

    return Card(
      margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
      child: ListTile(
        leading: IconButton(
          icon: Icon(
            completed ? Icons.check_circle : Icons.radio_button_unchecked,
            color: completed ? scheme.primary : scheme.outline,
            semanticLabel: completed ? l10n.completed : l10n.notCompleted,
          ),
          tooltip: completed ? l10n.markIncomplete : l10n.markComplete,
          onPressed: onToggle,
        ),
        title: Text(
          habit.name,
          style: TextStyle(
            decoration: completed ? TextDecoration.lineThrough : null,
          ),
        ),
        subtitle: Text(
          '${formatTime(habit.scheduledTime)}'
          '${habit.tag != null ? '  •  ${habit.tag}' : ''}',
        ),
        trailing: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Tooltip(
              message: l10n.currentStreak,
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(Icons.local_fire_department,
                      size: 18, color: scheme.error),
                  const SizedBox(width: 2),
                  Text('${habit.streakCount}', style: Theme.of(context).textTheme.bodyMedium),
                ],
              ),
            ),
            PopupMenuButton<String>(
              tooltip: l10n.habitOptions,
              onSelected: (value) {
                switch (value) {
                  case 'edit':
                    onEdit();
                  case 'backfill':
                    onBackfill();
                  case 'delete':
                    onDelete();
                }
              },
              itemBuilder: (context) => [
                PopupMenuItem(value: 'edit', child: Text(l10n.edit)),
                PopupMenuItem(
                    value: 'backfill', child: Text(l10n.backfillDays)),
                PopupMenuItem(value: 'delete', child: Text(l10n.delete)),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
