// Data Layer - Tag Repository Interface
abstract class TagRepository {
  Future<List<Tag>> getAllTags();
  Future<Tag?> getTagById(int id);
  Future<int> insertTag(String name);
  Future<bool> updateTag(int id, String newName);
  Future<int> deleteTag(int id);
}

// Data Layer - Tag Repository Implementation
import 'package:habit_flow/data/models/database.dart';
import 'package:habit_flow/domain/entities.dart';

class DriftTagRepository implements TagRepository {
  final AppDatabase db;

  DriftTagRepository(this.db);

  @override
  Future<List<Tag>> getAllTags() async {
    return await db.getAllTags();
  }

  @override
  Future<Tag?> getTagById(int id) async {
    final row = await db.getTagById(id);
    return row != null ? Tag(id: row.id, name: row.name) : null;
  }

  @override
  Future<int> insertTag(String name) async {
    return await db.insertTag(TagsCompanion(name: name));
  }

  @override
  Future<bool> updateTag(int id, String newName) async {
    return await db.updateTag(TagsCompanion(id: id, name: newName));
  }

  @override
  Future<int> deleteTag(int id) async {
    return await db.deleteTag(id);
  }
}