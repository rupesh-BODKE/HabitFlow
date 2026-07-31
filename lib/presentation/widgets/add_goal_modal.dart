// Add Goal Modal
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:habit_flow/domain/entities.dart';
import 'package:habit_flow/data/providers/goal_provider.dart';
import 'package:habit_flow/presentation/widgets/goal_card.dart';

class AddGoalModal extends ConsumerStatefulWidget {
  @override
  ConsumerState<AddGoalModal> createState() => _AddGoalModalState();
}

class _AddGoalModalState extends ConsumerState<AddGoalModal> {
  final _formKey = GlobalKey<FormState>();
  final _titleController = TextEditingController();
  final _targetDaysController = TextEditingController();
  final _startDateController = TextEditingController();
  DateTime? _selectedStartDate;
  bool _isSaving = false;

  @override
  void dispose() {
    _titleController.dispose();
    _targetDaysController.dispose();
    _startDateController.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    if (!_formKey.currentState!.validate()) return;
    final title = _titleController.text;
    final targetDays = int.tryParse(_targetDaysController.text) ?? 0;
    final startDate = _selectedStartDate ?? DateTime.now();

    _isSaving = true;
    try {
      final goal = Goal(
        id: '',
        title: title,
        targetDays: targetDays,
        completedDays: 0,
        startDate: startDate,
        endDate: null,
        progressPercentage: 0,
      );
      await ref.read(addGoal.notifier).call(goal);
      if (mounted) Navigator.of(context).pop();
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Failed to save goal')));
    } finally {
      if (mounted) setState(() => _isSaving = false);
    }
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return AlertDialog(
      title: Text('Add Goal'),
      content: StatefulBuilder(
        builder: (context, setState) {
          return SingleChildScrollView(
            child: Form(
              key: _formKey,
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  TextFormField(
                    controller: _titleController,
                    decoration: InputDecoration(labelText: 'Goal Title'),
                    validator: (value) => value == null || value.isEmpty ? 'Required' : null,
                  ),
                  TextFormField(
                    controller: _targetDaysController,
                    decoration: InputDecoration(labelText: 'Target Days'),
                    keyboardType: TextInputType.number,
                    validator: (value) {
                      if (value == null || value.isEmpty) return 'Required';
                      if (int.tryParse(value) == null) return 'Invalid number';
                      return null;
                    },
                  ),
                  ListTile(
                    title: Text('Start Date'),
                    subtitle: Text(_selectedStartDate == null
                        ? 'Select Date'
                        : _selectedStartDate!.toString().substring(0, 10)),
                    trailing: Icon(Icons.calendar_today),
                    onTap: () async {
                      final date = await showDatePicker(
                        context: context,
                        initialDate: DateTime.now(),
                        firstDate: DateTime(2020),
                        lastDate: DateTime(2030),
                      );
                      if (date != null) setState(() => _selectedStartDate = date);
                    },
                  ),
                  SizedBox(height: 20),
                  ElevatedButton(
                    onPressed: _isSaving ? null : _save,
                    child: Text(_isSaving ? 'Saving...' : 'Save'),
                  ),
                ],
              ),
            ),
          );
        },
      ),
      actions: [
        TextButton(onPressed: () => Navigator.pop(context), child: Text('Cancel')),
      ],
    );
  }
}