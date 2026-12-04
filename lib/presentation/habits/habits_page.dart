import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../data/providers/habit_providers.dart';
import '../../domain/entities.dart';
import '../widgets/empty_state.dart';
import 'backfill_dialog.dart';
import 'habit_card.dart';
import 'habit_form_dialog.dart';

/// Habits tab: searchable list with add / edit / delete / complete actions.
class HabitsPage extends ConsumerStatefulWidget {
  const HabitsPage({super.key});

  @override
  ConsumerState<HabitsPage> createState() => _HabitsPageState();
}

class _HabitsPageState extends ConsumerState<HabitsPage> {
  final _searchController = TextEditingController();
  String _query = '';

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  Future<void> _showForm([Habit? habit]) async {
    await showDialog<void>(
      context: context,
      builder: (context) => HabitFormDialog(habit: habit),
    );
  }

  Future<void> _backfill(Habit habit) async {
    final days = await showBackfillDialog(context, habit);
    if (days != null) {
      await ref.read(habitControllerProvider).setCompletionDays(habit, days);
    }
  }

  Future<void> _confirmDelete(Habit habit) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Delete habit?'),
        content: Text('"${habit.name}" and its history will be removed.'),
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
      await ref.read(habitControllerProvider).delete(habit);
    }
  }

  @override
  Widget build(BuildContext context) {
    final habitsAsync = ref.watch(habitsProvider);

    return Scaffold(
      appBar: AppBar(title: const Text('Habits')),
      floatingActionButton: FloatingActionButton(
        tooltip: 'Add habit',
        onPressed: () => _showForm(),
        child: const Icon(Icons.add),
      ),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 8, 16, 4),
            child: TextField(
              controller: _searchController,
              onChanged: (value) => setState(() => _query = value),
              decoration: InputDecoration(
                hintText: 'Search habits or tags',
                prefixIcon: const Icon(Icons.search),
                suffixIcon: _query.isEmpty
                    ? null
                    : IconButton(
                        tooltip: 'Clear search',
                        icon: const Icon(Icons.clear),
                        onPressed: () {
                          _searchController.clear();
                          setState(() => _query = '');
                        },
                      ),
              ),
            ),
          ),
          Expanded(
            child: habitsAsync.when(
              data: (habits) => _buildList(habits),
              loading: () => const Center(child: CircularProgressIndicator()),
              error: (error, _) => Center(child: Text('Could not load habits')),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildList(List<Habit> habits) {
    final filtered = _query.trim().isEmpty
        ? habits
        : habits
            .where((h) =>
                h.name.toLowerCase().contains(_query.toLowerCase()) ||
                (h.tag ?? '').toLowerCase().contains(_query.toLowerCase()))
            .toList(growable: false);

    if (habits.isEmpty) {
      return const EmptyState(
        icon: Icons.check_circle_outline,
        title: 'No habits yet',
        message: 'Tap + to create your first habit.',
      );
    }
    if (filtered.isEmpty) {
      return const EmptyState(
        icon: Icons.search_off,
        title: 'No matches',
        message: 'Try a different search term.',
      );
    }
    return ListView.builder(
      padding: const EdgeInsets.symmetric(vertical: 8),
      itemCount: filtered.length,
      itemBuilder: (context, index) {
        final habit = filtered[index];
        return HabitCard(
          habit: habit,
          onToggle: () => ref
              .read(habitControllerProvider)
              .toggleCompletion(habit, DateTime.now()),
          onEdit: () => _showForm(habit),
          onBackfill: () => _backfill(habit),
          onDelete: () => _confirmDelete(habit),
        );
      },
    );
  }
}
