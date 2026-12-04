import 'package:flutter/material.dart';

import '../../core/utils/date_utils.dart';
import '../../domain/entities.dart';
import '../../l10n/app_localizations.dart';

/// Opens the backfill dialog for [habit] and returns the exact set of days
/// that should be marked completed, or null when the user cancels.
///
/// Streak recovery / backfill: lets the user repair missed days by tapping
/// them. The chip window covers the last [span] days (today included), but
/// the selection is seeded with the habit's *full* history, so completions
/// older than the window survive a save.
Future<List<DateTime>?> showBackfillDialog(
  BuildContext context,
  Habit habit, {
  int span = 21,
}) {
  return showDialog<List<DateTime>>(
    context: context,
    builder: (context) => _BackfillDialog(habit: habit, span: span),
  );
}

class _BackfillDialog extends StatefulWidget {
  const _BackfillDialog({required this.habit, required this.span});

  final Habit habit;
  final int span;

  @override
  State<_BackfillDialog> createState() => _BackfillDialogState();
}

class _BackfillDialogState extends State<_BackfillDialog> {
  late final List<DateTime> _days = lastNDays(widget.span);

  /// Selected days as `yyyy-MM-dd` keys. Seeded with the habit's full
  /// history — including days outside the visible chip window, which are
  /// preserved but not shown.
  late final Set<String> _selected =
      widget.habit.completionDates.map(formatFullDate).toSet();

  void _toggle(DateTime day) {
    setState(() {
      final key = formatFullDate(day);
      if (!_selected.remove(key)) {
        _selected.add(key);
      }
    });
  }

  void _save() {
    final days = _selected.map(DateTime.parse).toList()..sort();
    Navigator.of(context).pop(days);
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final today = dateOnly(DateTime.now());
    return AlertDialog(
      title: Text(l10n.backfillTitle(widget.habit.name)),
      content: SizedBox(
        width: double.maxFinite,
        child: SingleChildScrollView(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                l10n.backfillHint,
                style: Theme.of(context).textTheme.bodySmall,
              ),
              const SizedBox(height: 12),
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: [
                  for (final day in _days)
                    FilterChip(
                      label: Text(
                          isSameDay(day, today) ? l10n.today : formatDay(day)),
                      selected: _selected.contains(formatFullDate(day)),
                      onSelected: (_) => _toggle(day),
                    ),
                ],
              ),
            ],
          ),
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(context).pop(),
          child: Text(l10n.cancel),
        ),
        FilledButton(
          onPressed: _save,
          child: Text(l10n.save),
        ),
      ],
    );
  }
}