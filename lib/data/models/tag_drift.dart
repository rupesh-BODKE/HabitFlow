// Data Layer - Tag Drift Model
import 'package:drift/drift.dart';
import 'package:uuid/uuid.dart';
import '../entities.dart';

class Tags extends Table {
  @override
  String get tableName => 'tags';

  @override
  int get primaryKey => autoIncrement() as Int;

  TextColumn get id => integer().autoIncrement().customConstraint('PRIMARY KEY')();
  TextColumn get name => text('name').withLength(max: 30);
}

// Association table for many-to-many relationship between habits and tags
class HabitTags extends Table {
  @override
  String get tableName => 'habit_tags';

  IntColumn get habitId => integer('habit_id').references(Habits, #id);
  IntColumn get tagId => integer('tag_id').references(Tags, #id);
}