import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../data/providers/habit_providers.dart';
import '../../data/providers/tag_providers.dart';
import '../../domain/entities.dart';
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
    final name = await showDialog<String>(
      context: context,
      builder: (context) => _TagInputDialog(
        title: 'Add tag',
        confirmLabel: 'Add',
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
          const SnackBar(content: Text('Could not add the tag')),
        );
      }
    }
  }

  Future<void> _renameTag(Tag tag) async {
    final name = await showDialog<String>(
      context: context,
      builder: (context) => _TagInputDialog(
        title: 'Rename tag',
        confirmLabel: 'Save',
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
          const SnackBar(content: Text('Could not rename the tag')),
        );
      }
    }
  }

  Future<void> _confirmDelete(Tag tag, int usageCount, List<Habit> habits) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Delete tag?'),
        content: Text(
          usageCount > 0
              ? '"${tag.name}" is used by $usageCount habit(s). It will be '
                  'removed from them too.'
              : '"${tag.name}" will be removed.',
        ),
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
    final tagsAsync = ref.watch(tagsProvider);
    final habitsAsync = ref.watch(habitsProvider);

    return Scaffold(
      appBar: AppBar(title: const Text('Tags')),
      floatingActionButton: FloatingActionButton(
        tooltip: 'Add tag',
        onPressed: _addTag,
        child: const Icon(Icons.add),
      ),
      body: tagsAsync.when(
        data: (tags) => _buildList(tags, habitsAsync.value ?? const []),
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (error, _) => const Center(child: Text('Could not load tags')),
      ),
    );
  }

  Widget _buildList(List<Tag> tags, List<Habit> habits) {
    if (tags.isEmpty) {
      return const EmptyState(
        icon: Icons.label_outline,
        title: 'No tags yet',
        message: 'Tags group your habits by theme, place or energy.',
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
            subtitle: Text(usage == 1 ? '1 habit' : '$usage habits'),
            trailing: PopupMenuButton<String>(
              tooltip: 'Tag options',
              onSelected: (value) {
                switch (value) {
                  case 'rename':
                    _renameTag(tag);
                  case 'delete':
                    _confirmDelete(tag, usage, habits);
                }
              },
              itemBuilder: (context) => const [
                PopupMenuItem(value: 'rename', child: Text('Rename')),
                PopupMenuItem(value: 'delete', child: Text('Delete')),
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
    setState(() {
      _checking = true;
      _errorText = null;
    });
    final trimmed = _controller.text.trim();
    final taken = trimmed.isEmpty ? false : await widget.nameTaken(trimmed);
    if (!mounted) {
      return;
    }
    setState(() => _checking = false);
    if (trimmed.isEmpty) {
      _errorText = 'Tag name is required.';
    } else if (taken) {
      _errorText = 'A tag with this name already exists.';
    } else {
      Navigator.of(context).pop(trimmed);
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: Text(widget.title),
      content: TextField(
        controller: _controller,
        autofocus: true,
        textCapitalization: TextCapitalization.words,
        decoration: InputDecoration(
          labelText: 'Tag name',
          errorText: _errorText,
        ),
        onSubmitted: (_) => _submit(),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(context).pop(),
          child: const Text('Cancel'),
        ),
        FilledButton(
          onPressed: _checking ? null : _submit,
          child: Text(widget.confirmLabel),
        ),
      ],
    );
  }
}
