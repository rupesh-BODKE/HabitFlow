import 'package:drift/drift.dart';

import '../../domain/entities.dart';
import '../models/database.dart';

/// Storage contract for tags.
abstract class TagRepository {
  Future<List<Tag>> getAllTags();
  Future<Tag?> getTagById(int id);
  Future<Tag> insertTag(String name);
  Future<Tag> updateTag(int id, String newName);
  Future<void> deleteTag(int id);
}

class DriftTagRepository implements TagRepository {
  final AppDatabase db;

  DriftTagRepository(this.db);

  @override
  Future<List<Tag>> getAllTags() async {
    final rows = await db.getAllTagRows();
    return rows.map(_toEntity).toList(growable: false);
  }

  @override
  Future<Tag?> getTagById(int id) async {
    final row = await db.getTagRowById(id);
    return row == null ? null : _toEntity(row);
  }

  @override
  Future<Tag> insertTag(String name) async {
    final id = await db.insertTagRow(TagsCompanion(name: Value(name)));
    return Tag(id: id, name: name);
  }

  @override
  Future<Tag> updateTag(int id, String newName) async {
    await db.updateTagRow(TagsCompanion(id: Value(id), name: Value(newName)));
    return Tag(id: id, name: newName);
  }

  @override
  Future<void> deleteTag(int id) => db.deleteTagRow(id);

  Tag _toEntity(TagRow row) => Tag(id: row.id, name: row.name);
}
