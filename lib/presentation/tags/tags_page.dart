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
    final controller = TextEditingController();
    final messenger = ScaffoldMessenger.of(context);
    final name = await showDialog<String>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Add tag'),
        content: TextField(
          controller: controller,
          autofocus: true,
          textCapitalization: TextCapitalization.words,
          decoration: const InputDecoration(labelText: 'Tag name'),
          onSubmitted: (value) => Navigator.of(context).pop(value),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(),
            child: const Text('Cancel'),
          ),
          FilledButton(
            onPressed: () => Navigator.of(context).pop(controller.text),
            child: const Text('Add'),
          ),
        ],
      ),
    );
    final trimmed = name?.trim() ?? '';
    controller.dispose();
    if (trimmed.isEmpty) {
      return;
    }
    if (await _nameTaken(trimmed)) {
      messenger.showSnackBar(SnackBar(
        content: Text('A tag named "$trimmed" already exists.'),
      ));
      return;
    }
    try {
      await ref.read(tagControllerProvider).add(trimmed);
    } on Exception {
      messenger.showSnackBar(
        const SnackBar(content: Text('Could not add the tag')),
      );
    }
  }

  Future<void> _renameTag(Tag tag) async {
    final controller = TextEditingController(text: tag.name);
    final messenger = ScaffoldMessenger.of(context);
    final name = await showDialog<String>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Rename tag'),
        content: TextField(
          controller: controller,
          autofocus: true,
          textCapitalization: TextCapitalization.words,
          decoration: const InputDecoration(labelText: 'Tag name'),
          onSubmitted: (value) => Navigator.of(context).pop(value),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(),
            child: const Text('Cancel'),
          ),
          FilledButton(
            onPressed: () => Navigator.of(context).pop(controller.text),
            child: const Text('Save'),
          ),
        ],
      ),
    );
    final trimmed = name?.trim() ?? '';
    controller.dispose();
    if (trimmed.isEmpty) {
      return;
    }
    if (await _nameTaken(trimmed, except: tag)) {
      messenger.showSnackBar(SnackBar(
        content: Text('A tag named "$trimmed" already exists.'),
      ));
      return;
    }
    try {
      await ref.read(tagControllerProvider).rename(tag, trimmed);
    } on Exception {
      messenger.showSnackBar(
        const SnackBar(content: Text('Could not rename the tag')),
      );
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
