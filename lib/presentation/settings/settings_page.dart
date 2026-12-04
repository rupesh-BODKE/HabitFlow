import 'package:file_selector/file_selector.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/utils/app_info.dart';
import '../../data/providers/reminder_providers.dart';
import '../../data/providers/settings_providers.dart';
import '../../l10n/app_localizations.dart';

/// Settings tab: appearance, language, reminders, data import/export and
/// app info.
class SettingsPage extends ConsumerWidget {
  const SettingsPage({super.key});

  Future<void> _export(WidgetRef ref, BuildContext context) async {
    final l10n = AppLocalizations.of(context)!;
    final messenger = ScaffoldMessenger.of(context);
    // The controller reads the repositories directly, so tapping export
    // while the lists are still loading can never share an empty CSV.
    try {
      await ref.read(settingsControllerProvider).exportData();
    } on Exception {
      messenger.showSnackBar(
        SnackBar(content: Text(l10n.couldNotExport)),
      );
    }
  }

  Future<void> _import(WidgetRef ref, BuildContext context) async {
    final l10n = AppLocalizations.of(context)!;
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
        content: Text(l10n.importSummary(
          summary.habitsAdded,
          summary.goalsAdded,
          summary.skipped,
        )),
      ));
    } on Exception {
      messenger.showSnackBar(
        SnackBar(content: Text(l10n.couldNotImport)),
      );
    }
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context)!;
    final themeMode = ref.watch(themeModeProvider);
    final language = ref.watch(languageProvider);
    final remindersEnabled = ref.watch(remindersEnabledProvider);

    return Scaffold(
      appBar: AppBar(title: Text(l10n.settingsTitle)),
      body: ListView(
        padding: const EdgeInsets.symmetric(vertical: 8),
        children: [
          _SectionHeader(l10n.appearance),
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 4, 16, 8),
            child: SegmentedButton<ThemeMode>(
              segments: [
                ButtonSegment(
                  value: ThemeMode.system,
                  label: Text(l10n.themeSystem),
                  icon: const Icon(Icons.brightness_auto),
                ),
                ButtonSegment(
                  value: ThemeMode.light,
                  label: Text(l10n.themeLight),
                  icon: const Icon(Icons.light_mode),
                ),
                ButtonSegment(
                  value: ThemeMode.dark,
                  label: Text(l10n.themeDark),
                  icon: const Icon(Icons.dark_mode),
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
          _SectionHeader(l10n.language),
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 4, 16, 8),
            child: SegmentedButton<AppLanguage>(
              segments: [
                ButtonSegment(
                  value: AppLanguage.system,
                  label: Text(l10n.languageAuto),
                ),
                ButtonSegment(
                  value: AppLanguage.english,
                  label: Text(l10n.languageEnglish),
                ),
                ButtonSegment(
                  value: AppLanguage.hindi,
                  label: Text(l10n.languageHindi),
                ),
              ],
              selected: {language},
              showSelectedIcon: false,
              onSelectionChanged: (selection) {
                if (selection.isNotEmpty) {
                  ref
                      .read(languageProvider.notifier)
                      .setLanguage(selection.first);
                }
              },
            ),
          ),
          const Divider(),
          _SectionHeader(l10n.reminders),
          SwitchListTile(
            secondary: const Icon(Icons.notifications_outlined),
            title: Text(l10n.dailyReminders),
            subtitle: Text(l10n.dailyRemindersSubtitle),
            value: remindersEnabled,
            onChanged: (enabled) {
              ref.read(remindersEnabledProvider.notifier).setEnabled(enabled);
            },
          ),
          const Divider(),
          _SectionHeader(l10n.data),
          ListTile(
            leading: const Icon(Icons.ios_share),
            title: Text(l10n.exportData),
            subtitle: Text(l10n.exportDataSubtitle),
            onTap: () => _export(ref, context),
          ),
          ListTile(
            leading: const Icon(Icons.file_download_outlined),
            title: Text(l10n.importData),
            subtitle: Text(l10n.importDataSubtitle),
            onTap: () => _import(ref, context),
          ),
          const Divider(),
          _SectionHeader(l10n.about),
          ListTile(
            leading: const Icon(Icons.flag),
            title: const Text('HabitFlow'),
            subtitle: Text(l10n.appVersion(appVersion)),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 0, 16, 24),
            child: Text(
              l10n.appTagline,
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