// Presentation Layer - Tags

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:habit_flow/domain/entities.dart';
import 'package:habit_flow/data/repositories/tag_repository.dart';

class TagsPage extends ConsumerStatefulWidget {
  @override
  ConsumerState<TagsPage> createState() => _TagsPageState();
}

class _TagsPageState extends ConsumerState<TagsPage> {
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final tagsAsync = ref.watch(tagsProvider);
    return Scaffold(
      appBar: AppBar(
        title: Text('Tags'),
        actions: [
          IconButton(
            icon: Icon(Icons.add),
            onPressed: () => _showAddTagDialog(context, ref),
          ),
        ],
      ),
      body: tagsAsync.when(
        data: (tags) => ListView.builder(
          itemCount: tags.length,
          itemBuilder: (context, index) => TagCard(tag: tags[index]),
        ),
        loading: () => Center(child: CircularProgressIndicator()),
        error: (error, _) => Center(child: Text(error.toString())),
      ),
    );
  }

  Future<void> _showAddTagDialog(BuildContext context, WidgetRef ref) async {
    final controller = TextEditingController();
    await showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Text('Add Tag'),
        content: TextField(
          controller: controller,
          decoration: InputDecoration(labelText: 'Tag Name'),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: Text('Cancel'),
          ),
          TextButton(
            onPressed: () async {
              if (controller.text.isNotEmpty) {
                await ref.read(addTagProvider.notifier).call(controller.text);
                Navigator.pop(context);
              }
            },
            child: Text('Add'),
          ),
        ],
      ),
    );
  }
}

// TagCard widget
class TagCard extends StatelessWidget {
  final Tag tag;

  const TagCard({required this.tag});

  @override
  Widget build(BuildContext context) {
    return ListTile(
      leading: Icon(Icons.label),
      title: Text(tag.name),
      trailing: Icon(Icons.arrow_forward_ios),
    );
  }
}