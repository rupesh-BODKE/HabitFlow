// Presentation Layer - Add Habit Modal

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_datetime_picker/flutter_datetime_picker.dart';
import 'package:habit_flow/domain/use_cases.dart';
import 'package:habit_flow/presentation/providers/habit_provider.dart';

class AddHabitModal extends ConsumerStatefulWidget {
  @override
  ConsumerState<AddHabitModal> createState() => AddHabitModalState();
}

class AddHabitModalState extends ConsumerState<AddHabitModal> {
  final _formKey = GlobalKey<FormState>();
  final _nameCtrl = TextEditingController();
  DateTime? _selectedTime;
  List<String> _selectedTags = [];
  bool _isSaving = false;

  @override
  void dispose() {
    super.dispose();
    _nameCtrl.dispose();
  }

  Future<void> _save() async {
    if (!_formKey.currentState!.validate()) return;
    final name = _nameCtrl.text;
    \n    if (!_validator.isValidHabitName(name)) {
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Name must be 1-50 characters')));
      return;
    }
    \n    _isSaving = true;
    try {
      await ref.read(addHabit.notifier).call(name, _selectedTime!, _selectedTags.join(','));
      Navigator.pop(context);
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Failed to add habit')));
    } finally {
      _isSaving = false;
    }
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: Text(AppLocalizations.of(context)!.addHabit),
      content: StatefulBuilder(
        builder: (context, setState) {
          return Form(
            key: _formKey,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                TextFormField(
                  controller: _nameCtrl,
                  decoration: InputDecoration(
                    label: Text('Habit Name'),
                    border: OutlineInputBorder(),
                  ),
                ),
                \n                // Time Picker
                ListTile(
                  title: Text('Scheduled Time'),
                  subtitle: _selectedTime != null ?
                    Text('${_selectedTime!.format(context)}') : Text('Select Time'),
                  trailing: FlatButton(
                    child: Text('Select'),
                    onPressed: () {
                      showTimePickerDialog(context, setState);
                    },
                  ),
                ),
                \n                // Tags Selection
                ListTile(
                  title: Text('Tags'),
                  subtitle: Text('Select relevant tags (comma-separated)'),
                  trailing: FlatButton(
                    child: Text('Add Tag'),
                    onPressed: () {
                      // Implement tag selection logic
                    },
                  ),
                ),
                SizedBox(height: 20),
                _buildActionButton(context, setState)
              ],
            ),
          );
        },
      ),
      actions: [
        TextButton(onPressed: () => Navigator.pop(context), child: Text('Cancel')),
      ],
    );
  }

  Widget _buildActionButton(BuildContext context, void Function() setState) {
    return TextButton(
      onPressed: _isSaving ? null : () => _save(),
      child: Text('Save'),
    );
  }

  void showTimePickerDialog(BuildContext context, void Function(DateTime?) setTime) {
    DateTime? selectedTime = DateTime.now();
    showDatePicker(
      context: context,
      initialDate: selectedTime!,
      firstDate: DateTime.now().subtract(Duration(days: 7)),
      lastDate: DateTime.now().add(Duration(days: 7)),
    ).then((DateTime? picked) {
      if (picked != null) {
        selectedTime = picked;
        setTime(picked);
      }
    });
  }
}\n\n// Tag Selection Logic (simplified)
// Implement a TagChipList or similar to manage tag selection here