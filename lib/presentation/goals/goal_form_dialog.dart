import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/utils/date_utils.dart';
import '../../data/providers/goal_providers.dart';
import '../../domain/entities.dart';
import '../../l10n/app_localizations.dart';

/// Create or edit a goal. When [goal] is null a new goal is created.
class GoalFormDialog extends ConsumerStatefulWidget {
  final Goal? goal;

  const GoalFormDialog({super.key, this.goal});

  @override
  ConsumerState<GoalFormDialog> createState() => _GoalFormDialogState();
}

class _GoalFormDialogState extends ConsumerState<GoalFormDialog> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _titleController;
  late final TextEditingController _targetDaysController;
  DateTime? _startDate;
  bool _saving = false;

  bool get _isEditing => widget.goal != null;

  @override
  void initState() {
    super.initState();
    _titleController = TextEditingController(text: widget.goal?.title ?? '');
    _targetDaysController = TextEditingController(
      text: widget.goal?.targetDays.toString() ?? '',
    );
    _startDate = widget.goal?.startDate ?? DateTime.now();
  }

  @override
  void dispose() {
    _titleController.dispose();
    _targetDaysController.dispose();
    super.dispose();
  }

  Future<void> _pickStartDate() async {
    final picked = await showDatePicker(
      context: context,
      initialDate: _startDate ?? DateTime.now(),
      firstDate: DateTime(2000),
      lastDate: DateTime(2100),
    );
    if (picked != null) setState(() => _startDate = picked);
  }

  Future<void> _save() async {
    if (!(_formKey.currentState?.validate() ?? false)) return;
    final targetDays = int.parse(_targetDaysController.text.trim());
    setState(() => _saving = true);
    try {
      final controller = ref.read(goalControllerProvider);
      if (_isEditing) {
        await controller.update(widget.goal!.copyWith(
          title: _titleController.text.trim(),
          targetDays: targetDays,
          startDate: _startDate ?? DateTime.now(),
        ));
      } else {
        await controller.add(
          title: _titleController.text.trim(),
          targetDays: targetDays,
          startDate: _startDate ?? DateTime.now(),
        );
      }
      if (mounted) Navigator.of(context).pop();
    } on Exception {
      if (mounted) {
        final l10n = AppLocalizations.of(context)!;
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(l10n.couldNotSaveGoal)),
        );
      }
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    return AlertDialog(
      title: Text(_isEditing ? l10n.editGoal : l10n.addGoal),
      content: SingleChildScrollView(
        child: Form(
          key: _formKey,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextFormField(
                controller: _titleController,
                autofocus: true,
                textCapitalization: TextCapitalization.sentences,
                decoration: InputDecoration(
                  labelText: l10n.title,
                  hintText: l10n.titleHint,
                ),
                validator: (value) {
                  final text = value?.trim() ?? '';
                  if (text.isEmpty) return l10n.titleRequired;
                  if (text.length > 120) return l10n.titleTooLong;
                  return null;
                },
              ),
              const SizedBox(height: 16),
              TextFormField(
                controller: _targetDaysController,
                keyboardType: TextInputType.number,
                decoration: InputDecoration(
                  labelText: l10n.targetDays,
                  helperText: l10n.targetDaysHelper,
                ),
                validator: (value) {
                  final parsed = int.tryParse(value?.trim() ?? '');
                  if (parsed == null) return l10n.wholeNumber;
                  if (parsed < 1) return l10n.minOneDay;
                  if (parsed > 3650) return l10n.maxTenYears;
                  return null;
                },
              ),
              const SizedBox(height: 8),
              ListTile(
                contentPadding: EdgeInsets.zero,
                title: Text(l10n.startDate),
                subtitle: Text(formatFullDate(_startDate ?? DateTime.now())),
                trailing: const Icon(Icons.calendar_today),
                onTap: _pickStartDate,
              ),
            ],
          ),
        ),
      ),
      actions: [
        TextButton(
          onPressed: _saving ? null : () => Navigator.of(context).pop(),
          child: Text(l10n.cancel),
        ),
        FilledButton(
          onPressed: _saving ? null : _save,
          child: Text(_saving ? l10n.saving : l10n.save),
        ),
      ],
    );
  }
}