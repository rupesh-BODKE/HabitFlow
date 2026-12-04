import 'package:file_selector/file_selector.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/utils/app_info.dart';
import '../../data/providers/reminder_providers.dart';
import '../../data/providers/settings_providers.dart';

/// Settings tab: appearance, reminders, data import/export and app info.
class SettingsPage extends ConsumerWidget {
  const SettingsPage({super.key});

  Future<void> _export(WidgetRef ref, BuildContext context) async {
    final messenger = ScaffoldMessenger.of(context);
    // The controller reads the repositories directly, so tapping export
    // while the lists are still loading can never share an empty CSV.
    try {
      await ref.read(settingsControllerProvider).exportData();
    } on Exception {
      messenger.showSnackBar(
        const SnackBar(content: Text('Could not export data')),
      );
    }
  }

  Future<void> _import(WidgetRef ref, BuildContext context) async {
    final messenger = ScaffoldMessenger.of(context);
    try {
      final file = await openFile(
        acceptedTypeGroups: const <XTypeGroup>[
          XTypeGroup(label: 'CSV files', extensions: <String>['csv']),
        ],
      );
      if (file == null) {
        return; // User cancelled the picker.
      }
      final text = await file.readAsString();
      final summary =
          await ref.read(settingsControllerProvider).importBackup(text);
      messenger.showSnackBar(SnackBar(
        content: Text(
          'Imported ${summary.habitsAdded} habit(s) and '
          '${summary.goalsAdded} goal(s); skipped ${summary.skipped} '
          'that already existed.',
        ),
      ));
    } on Exception {
      messenger.showSnackBar(
        const SnackBar(content: Text('Could not import that file')),
      );
    }
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final themeMode = ref.watch(themeModeProvider);
    final remindersEnabled = ref.watch(remindersEnabledProvider);

    return Scaffold(
      appBar: AppBar(title: const Text('Settings')),
      body: ListView(
        padding: const EdgeInsets.symmetric(vertical: 8),
        children: [
          const _SectionHeader('Appearance'),
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 4, 16, 8),
            child: SegmentedButton<ThemeMode>(
              segments: const [
                ButtonSegment(
                  value: ThemeMode.system,
                  label: Text('System'),
                  icon: Icon(Icons.brightness_auto),
                ),
                ButtonSegment(
                  value: ThemeMode.light,
                  label: Text('Light'),
                  icon: Icon(Icons.light_mode),
                ),
                ButtonSegment(
                  value: ThemeMode.dark,
                  label: Text('Dark'),
                  icon: Icon(Icons.dark_mode),
                ),
              ],
              selected: {themeMode},
              showSelectedIcon: false,
              onSelectionChanged: (selection) {
                if (selection.isNotEmpty) {
                  ref.read(themeModeProvider.notifier).setMode(selection.first);
                }
              },
            ),
          ),
          const Divider(),
          const _SectionHeader('Reminders'),
          SwitchListTile(
            secondary: const Icon(Icons.notifications_outlined),
            title: const Text('Daily reminders'),
            subtitle: const Text(
              "Notify me at each habit's scheduled time",
            ),
            value: remindersEnabled,
            onChanged: (enabled) {
              ref.read(remindersEnabledProvider.notifier).setEnabled(enabled);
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
          ListTile(
            leading: const Icon(Icons.file_download_outlined),
            title: const Text('Import data (CSV)'),
            subtitle: const Text('Restore habits and goals from a backup file'),
            onTap: () => _import(ref, context),
          ),
          const Divider(),
          const _SectionHeader('About'),
          ListTile(
            leading: const Icon(Icons.flag),
            title: const Text('HabitFlow'),
            subtitle: Text('Version $appVersion'),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 0, 16, 24),
            child: Text(
              'An offline-first habit tracker. Your data stays on this device.',
              style: Theme.of(context)
                  .textTheme
                  .bodySmall
                  ?.copyWith(color: Theme.of(context).colorScheme.onSurfaceVariant),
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
