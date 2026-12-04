import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../data/providers/habit_providers.dart';
import '../../data/providers/tag_providers.dart';
import '../../domain/entities.dart';
import '../../l10n/app_localizations.dart';
import '../widgets/empty_state.dart';

/// Tags tab: create, rename and delete the labels used by habits.
class TagsPage extends ConsumerStatefulWidget {
  const TagsPage({super.key});

  @override
  ConsumerState<TagsPage> createState() => _TagsPageState();
}

class _TagsPageState extends ConsumerState<TagsPage> {
  /// Case-insensitive duplicate check against the existing tags.
  Future<bool> _nameTaken(String name, {Tag? except}) async {
    final tags = await ref.read(tagRepositoryProvider).getAllTags();
    final lowered = name.trim().toLowerCase();
    return tags.any(
      (t) => t.id != except?.id && t.name.trim().toLowerCase() == lowered,
    );
  }

  Future<void> _addTag() async {
    final l10n = AppLocalizations.of(context)!;
    final name = await showDialog<String>(
      context: context,
      builder: (context) => _TagInputDialog(
        title: l10n.addTag,
        confirmLabel: l10n.add,
        nameTaken: _nameTaken,
      ),
    );
    if (name == null) {
      return; // Cancelled or rejected by the dialog.
    }
    try {
      await ref.read(tagControllerProvider).add(name);
    } on Exception {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(l10n.couldNotAddTag)),
        );
      }
    }
  }

  Future<void> _renameTag(Tag tag) async {
    final l10n = AppLocalizations.of(context)!;
    final name = await showDialog<String>(
      context: context,
      builder: (context) => _TagInputDialog(
        title: l10n.renameTag,
        confirmLabel: l10n.save,
        initialName: tag.name,
        nameTaken: (candidate) => _nameTaken(candidate, except: tag),
      ),
    );
    if (name == null) {
      return; // Cancelled or rejected by the dialog.
    }
    try {
      await ref.read(tagControllerProvider).rename(tag, name);
    } on Exception {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(l10n.couldNotRenameTag)),
        );
      }
    }
  }

  Future<void> _confirmDelete(Tag tag, int usageCount, List<Habit> habits) async {
    final l10n = AppLocalizations.of(context)!;
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(l10n.deleteTagQ),
        content: Text(
          usageCount > 0
              ? l10n.tagUsedByN(tag.name, usageCount)
              : l10n.tagWillBeRemoved(tag.name),
        ),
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
      // Habits keep their name and history but drop the deleted tag.
      final habitController = ref.read(habitControllerProvider);
      for (final habit in habits.where((h) => h.tag == tag.name)) {
        await habitController.update(habit.copyWith(tag: null));
      }
      await ref.read(tagControllerProvider).delete(tag);
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final tagsAsync = ref.watch(tagsProvider);
    final habitsAsync = ref.watch(habitsProvider);

    return Scaffold(
      appBar: AppBar(title: Text(l10n.tagsTitle)),
      floatingActionButton: FloatingActionButton(
        tooltip: l10n.addTag,
        onPressed: _addTag,
        child: const Icon(Icons.add),
      ),
      body: tagsAsync.when(
        data: (tags) => _buildList(tags, habitsAsync.value ?? const [], l10n),
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (error, _) => Center(child: Text(l10n.couldNotLoadTags)),
      ),
    );
  }

  Widget _buildList(List<Tag> tags, List<Habit> habits, AppLocalizations l10n) {
    if (tags.isEmpty) {
      return EmptyState(
        icon: Icons.label_outline,
        title: l10n.noTagsYet,
        message: l10n.noTagsMessage,
      );
    }
    return ListView.builder(
      padding: const EdgeInsets.symmetric(vertical: 8),
      itemCount: tags.length,
      itemBuilder: (context, index) {
        final tag = tags[index];
        final usage = habits.where((h) => h.tag == tag.name).length;
        return Card(
          margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
          child: ListTile(
            leading: const Icon(Icons.label),
            title: Text(tag.name),
            subtitle: Text(l10n.habitCount(usage)),
            trailing: PopupMenuButton<String>(
              tooltip: l10n.tagOptions,
              onSelected: (value) {
                switch (value) {
                  case 'rename':
                    _renameTag(tag);
                  case 'delete':
                    _confirmDelete(tag, usage, habits);
                }
              },
              itemBuilder: (context) => [
                PopupMenuItem(value: 'rename', child: Text(l10n.rename)),
                PopupMenuItem(value: 'delete', child: Text(l10n.delete)),
              ],
            ),
          ),
        );
      },
    );
  }
}

/// Single-`TextField` dialog shared by the add and rename tag flows.
///
/// The controller and the duplicate check both live inside the dialog, so
/// the name is validated while the dialog owns its focus scope. The old
/// flow disposed a controller created by the page while the field still
/// had focus, which crashed the Flutter 3.50 overlay deactivation path
/// (an `_dependents.isEmpty` assertion) instead of showing the error.
class _TagInputDialog extends StatefulWidget {
  const _TagInputDialog({
    required this.title,
    required this.confirmLabel,
    required this.nameTaken,
    this.initialName,
  });

  final String title;
  final String confirmLabel;
  final String? initialName;

  /// Returns true when [name] duplicates an existing tag. May be called
  /// repeatedly until the field becomes unique.
  final Future<bool> Function(String name) nameTaken;

  @override
  State<_TagInputDialog> createState() => _TagInputDialogState();
}

class _TagInputDialogState extends State<_TagInputDialog> {
  late final TextEditingController _controller =
      TextEditingController(text: widget.initialName ?? '');
  String? _errorText;
  bool _checking = false;

  Future<void> _submit() async {
    if (_checking) {
      return; // Duplicate check still running; ignore double taps.
    }
    final l10n = AppLocalizations.of(context)!;
    setState(() {
      _checking = true;
      _errorText = null;
    });
    final trimmed = _controller.text.trim();
    final taken = trimmed.isEmpty ? false : await widget.nameTaken(trimmed);
    if (!mounted) {
      return;
    }
    setState(() {
      _checking = false;
      _errorText = trimmed.isEmpty
          ? l10n.tagRequired
          : taken
              ? l10n.tagDuplicate
              : null;
    });
    if (_errorText == null) {
      if (mounted) Navigator.of(context).pop(trimmed);
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    return AlertDialog(
      title: Text(widget.title),
      content: TextField(
        controller: _controller,
        autofocus: true,
        textCapitalization: TextCapitalization.words,
        decoration: InputDecoration(
          labelText: l10n.tagName,
          errorText: _errorText,
        ),
        onSubmitted: (_) => _submit(),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(context).pop(),
          child: Text(l10n.cancel),
        ),
        FilledButton(
          onPressed: _checking ? null : _submit,
          child: Text(widget.confirmLabel),
        ),
      ],
    );
  }
}