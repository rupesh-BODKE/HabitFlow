import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/utils/date_utils.dart';
import '../../data/providers/habit_providers.dart';
import '../../data/providers/tag_providers.dart';
import '../../domain/entities.dart';

/// Create or edit a habit. When [habit] is null a new habit is created.
class HabitFormDialog extends ConsumerStatefulWidget {
  final Habit? habit;

  const HabitFormDialog({super.key, this.habit});

  @override
  ConsumerState<HabitFormDialog> createState() => _HabitFormDialogState();
}

class _HabitFormDialogState extends ConsumerState<HabitFormDialog> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _nameController;
  DateTime? _scheduledTime;
  String? _tag;
  bool _saving = false;

  bool get _isEditing => widget.habit != null;

  @override
  void initState() {
    super.initState();
    _nameController = TextEditingController(text: widget.habit?.name ?? '');
    _scheduledTime = widget.habit?.scheduledTime;
    _tag = widget.habit?.tag;
  }

  @override
  void dispose() {
    _nameController.dispose();
    super.dispose();
  }

  Future<void> _pickTime() async {
    final initial = _scheduledTime ?? DateTime.now();
    final picked = await showTimePicker(
      context: context,
      initialTime: TimeOfDay.fromDateTime(initial),
    );
    if (picked != null) {
      setState(() {
        _scheduledTime = DateTime(
          initial.year,
          initial.month,
          initial.day,
          picked.hour,
          picked.minute,
        );
      });
    }
  }

  Future<void> _save() async {
    if (!(_formKey.currentState?.validate() ?? false)) return;
    setState(() => _saving = true);
    try {
      final name = _nameController.text.trim();
      final tag = _tag;
      if (tag != null && tag.isNotEmpty) {
        final tags = await ref.read(tagRepositoryProvider).getAllTags();
        final exists = tags.any(
          (t) => t.name.toLowerCase() == tag.toLowerCase(),
        );
        if (!exists) {
          await ref.read(tagControllerProvider).add(tag);
        }
      }
      final controller = ref.read(habitControllerProvider);
      if (_isEditing) {
        await controller.update(widget.habit!.copyWith(
          name: name,
          scheduledTime: _scheduledTime,
          tag: tag,
        ));
      } else {
        await controller.add(
          name: name,
          scheduledTime: _scheduledTime,
          tag: tag,
        );
      }
      if (mounted) Navigator.of(context).pop();
    } on Exception {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Could not save the habit')),
        );
      }
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final tagsAsync = ref.watch(tagsProvider);
    return AlertDialog(
      title: Text(_isEditing ? 'Edit habit' : 'Add habit'),
      content: SingleChildScrollView(
        child: Form(
          key: _formKey,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextFormField(
                controller: _nameController,
                autofocus: true,
                textCapitalization: TextCapitalization.sentences,
                decoration: const InputDecoration(
                  labelText: 'Name',
                  hintText: 'e.g. Read for 20 minutes',
                ),
                validator: (value) {
                  final text = value?.trim() ?? '';
                  if (text.isEmpty) return 'Name is required';
                  if (text.length > 80) return 'Keep it under 80 characters';
                  return null;
                },
              ),
              const SizedBox(height: 8),
              ListTile(
                contentPadding: EdgeInsets.zero,
                title: const Text('Scheduled time'),
                subtitle: Text(formatTime(_scheduledTime)),
                trailing: const Icon(Icons.schedule),
                onTap: _pickTime,
              ),
              const SizedBox(height: 8),
              tagsAsync.when(
                data: (tags) => _tagDropdown(tags),
                loading: () => const SizedBox.shrink(),
                error: (_, __) => const SizedBox.shrink(),
              ),
            ],
          ),
        ),
      ),
      actions: [
        TextButton(
          onPressed: _saving ? null : () => Navigator.of(context).pop(),
          child: const Text('Cancel'),
        ),
        FilledButton(
          onPressed: _saving ? null : _save,
          child: Text(_saving ? 'Saving…' : 'Save'),
        ),
      ],
    );
  }

  Widget _tagDropdown(List<Tag> tags) {
    final items = <DropdownMenuItem<String>>[
      const DropdownMenuItem(value: '', child: Text('No tag')),
      ...tags.map(
        (t) => DropdownMenuItem(value: t.name, child: Text(t.name)),
      ),
    ];
    final tag = _tag;
    if (tag != null && tag.isNotEmpty && !tags.any((t) => t.name == tag)) {
      items.add(DropdownMenuItem(value: tag, child: Text(tag)));
    }
    return DropdownButtonFormField<String>(
      initialValue: _tag ?? '',
      isExpanded: true,
      decoration: const InputDecoration(labelText: 'Tag'),
      items: items,
      onChanged: (value) {
        setState(() => _tag = (value == null || value.isEmpty) ? null : value);
      },
    );
  }
}
