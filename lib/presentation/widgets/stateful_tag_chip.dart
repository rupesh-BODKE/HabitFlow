// Presentation Layer - Stateful Tag Chip

import 'package:flutter/material.dart';

class StatefulTagChip extends StatefulWidget {
  final List<String> tags;
  final VoidCallback onAdd;

  const StatefulTagChip({Key? key, required this.tags, required this.onAdd}) : super(key: key);

  @override
  State<StatefulTagChip> createState() => _StatefulTagChipState();
}

class _StatefulTagChipState extends State<StatefulTagChip> {
  @override
  Widget build(BuildContext context) {
    return Wrap(
      spacing: 8,
      runSpacing: 4,
      children: [
        ...widget.tags.map((tag) => Chip(
          label: Text(tag),
          deleteIcon: Icon(Icons.close, size: 16),
          onDeleted: () {
            setState(() => widget.tags.remove(tag));
          },
        )),
        if (widget.tags.isNotEmpty) Chip(
          label: Text('Add more'),
          avatar: Icon(Icons.add),
          onSelected: widget.onAdd,
        ),
        if (widget.tags.isEmpty) ElevatedButton.icon(
          icon: Icon(Icons.add),
          label: Text('Add Tag'),
          onPressed: widget.onAdd,
        ),
      ],
    );
  }
}