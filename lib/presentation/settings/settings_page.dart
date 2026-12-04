import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/providers/settings_providers.dart';
import '../../core/utils/csv_export.dart';
import '../../data/providers/goal_providers.dart';
import '../../data/providers/habit_providers.dart';

/// Settings tab: appearance, data export and app information.
class SettingsPage extends ConsumerWidget {
  const SettingsPage({super.key});

  Future<void> _export(WidgetRef ref, BuildContext context) async {
    final messenger = ScaffoldMessenger.of(context);
    // Await the providers instead of reading `.value`: tapping export while
    // the lists are still loading would otherwise share an empty CSV.
    try {
      final habits = await ref.read(habitsProvider).future;
      final goals = await ref.read(goalsProvider).future;
      await exportHabitFlowCsv(habits: habits, goals: goals);
    } on Exception {
      messenger.showSnackBar(
        const SnackBar(content: Text('Could not export data')),
      );
    }
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final themeMode = ref.watch(themeModeProvider);
    final scheme = Theme.of(context).colorScheme;

    return Scaffold(
      appBar: AppBar(title: const Text('Settings')),
      body: ListView(
        padding: const EdgeInsets.symmetric(vertical: 8),
        children: [
          const _SectionHeader('Appearance'),
          SwitchListTile(
            secondary: const Icon(Icons.dark_mode_outlined),
            title: const Text('Dark mode'),
            subtitle: const Text('Use the darker color scheme'),
            value: themeMode == ThemeMode.dark,
            onChanged: (enabled) {
              ref.read(themeModeProvider.notifier).state =
                  enabled ? ThemeMode.dark : ThemeMode.light;
            },
          ),
          const Divider(),
          const _SectionHeader('Data'),
          ListTile(
            leading: const Icon(Icons.ios_share),
            title: const Text('Export data (CSV)'),
            subtitle: const Text('Share your habits and goals as a CSV file'),
            onTap: () => _export(ref, context),
          ),
          const Divider(),
          const _SectionHeader('About'),
          const ListTile(
            leading: Icon(Icons.flag),
            title: Text('HabitFlow'),
            subtitle: Text('Version 1.0.0'),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 0, 16, 24),
            child: Text(
              'An offline-first habit tracker. Your data stays on this device.',
              style: Theme.of(context)
                  .textTheme
                  .bodySmall
                  ?.copyWith(color: scheme.onSurfaceVariant),
            ),
          ),
        ],
      ),
    );
  }
}

class _SectionHeader extends StatelessWidget {
  final String title;

  const _SectionHeader(this.title);

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 16, 16, 4),
      child: Text(
        title.toUpperCase(),
        style: Theme.of(context)
            .textTheme
            .labelSmall
            ?.copyWith(color: Theme.of(context).colorScheme.primary),
      ),
    );
  }
}
