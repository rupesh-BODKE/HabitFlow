import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../data/providers/habit_providers.dart';
import '../../domain/entities.dart';
import '../../l10n/app_localizations.dart';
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
    final l10n = AppLocalizations.of(context)!;
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(l10n.deleteHabitQ),
        content: Text(l10n.deleteHabitBody(habit.name)),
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
      await ref.read(habitControllerProvider).delete(habit);
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final habitsAsync = ref.watch(habitsProvider);

    return Scaffold(
      appBar: AppBar(title: Text(l10n.habitsTitle)),
      floatingActionButton: FloatingActionButton(
        tooltip: l10n.addHabit,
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
                hintText: l10n.searchHabitsOrTags,
                prefixIcon: const Icon(Icons.search),
                suffixIcon: _query.isEmpty
                    ? null
                    : IconButton(
                        tooltip: l10n.clearSearch,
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
              data: (habits) => _buildList(habits, l10n),
              loading: () => const Center(child: CircularProgressIndicator()),
              error: (error, _) => Center(child: Text(l10n.couldNotLoadHabits)),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildList(List<Habit> habits, AppLocalizations l10n) {
    final filtered = _query.trim().isEmpty
        ? habits
        : habits
            .where((h) =>
                h.name.toLowerCase().contains(_query.toLowerCase()) ||
                (h.tag ?? '').toLowerCase().contains(_query.toLowerCase()))
            .toList(growable: false);

    if (habits.isEmpty) {
      return EmptyState(
        icon: Icons.check_circle_outline,
        title: l10n.noHabitsYet,
        message: l10n.noHabitsMessage,
      );
    }
    if (filtered.isEmpty) {
      return EmptyState(
        icon: Icons.search_off,
        title: l10n.noMatches,
        message: l10n.noMatchesMessage,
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