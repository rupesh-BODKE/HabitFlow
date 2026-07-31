// Presentation Layer - Habit Editor

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:habit_flow/domain/entities.dart';
import 'package:habit_flow/domain/use_cases.dart';
import 'package:habit_flow/presentation/widgets/stateful_tag_chip.dart';
import 'package:fl_chart/fl_chart.dart';

class HabitAddEditor extends ConsumerStatefulWidget {
  final String? initialTag;

  const HabitAddEditor({Key? key, this.initialTag}) : super(key: key);

  @override
  _HabitAddEditorState createState() => _HabitAddEditorState();
}

class _HabitAddEditorState extends ConsumerState<HabitAddEditor> {
  final _formKey = GlobalKey<FormState>();
  final _nameController = TextEditingController();
  final _tagController = TextEditingController();
  DateTime? _selectedTime;
  List<String> _selectedTags = [];
  Habit? _editingHabit;
  bool _isEditing = false;
  bool _isSaving = false;

  @override
  void initState() {
    super.initState();
    if (widget.initialTag != null) {
      _selectedTags.add(widget.initialTag);
      _tagController.text = widget.initialTag;
    }
  }

  Future<void> _showTimePicker(BuildContext context) async {
    _selectedTime = await showTimePicker(
      context: context,
      initialTime: _selectedTime ?? TimeOfDay.now()
    );
    setState(() {});
  }

  Future<void> _selectTags(BuildContext context) async {
    final selected = await showDialog<String>(
      context: context,
      builder: (context) => SimpleDialog(
        title: Text('Add Tag'),
        children: _selectedTags.map((tag) => SimpleDialogOption(
          onPressed: () => Navigator.pop(context, tag),
          child: Text(tag),
        )).toList(),
        floatingActionButton: FloatingActionButton(
          onPressed: () => Navigator.pop(context, 'NEW_TAG'),
          child: const Icon(Icons.add),
        ),
      ),
    );
    if (selected != null && selected != 'NEW_TAG') {
      setState(() => _selectedTags.add(selected));
    }
  }

  Future<void> _saveHabit() async {
    if (!_formKey.currentState!.validate()) return;
    final name = _nameController.text;
    _isSaving = true;
    try {
      await ref.read(addHabit.notifier).call(name, _selectedTime!, _selectedTags.join(','));
      if (mounted) Navigator.pop(context);
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Failed to save habit')));
    } finally {
      if (mounted) setState(() => _isSaving = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: Text(_isEditing ? 'Edit Habit' : 'Add Habit'),
      content: SingleChildScrollView(
        child: Form(
          key: _formKey,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextFormField(
                controller: _nameController,
                decoration: InputDecoration(labelText: 'Habit Name'),
                validator: (value) => value == null || value.isEmpty ? 'Required' : null,
              ),
              ListTile(
                title: Text('Time'),
                subtitle: Text(_selectedTime == null ? 'Select Time' : _selectedTime!.format(context)),
                trailing: Icon(Icons.access_time),
                onTap: () => _showTimePicker(context),
              ),
              StatefulTagChip(
                tags: _selectedTags,
                onAdd: () => _selectTags(context),
              ),
              SizedBox(height: 20),
              ElevatedButton(
                onPressed: _isSaving ? null : _saveHabit,
                child: Text(_isSaving ? 'Saving...' : 'Save'),
              ),
            ],
          ),
        ),
      ),
      actions: [
        TextButton(onPressed: () => Navigator.pop(context), child: Text('Cancel')),
      ],
    );
  }
}