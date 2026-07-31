// Data Layer - Drift Database Models
import 'package:drift/drift.dart';
import 'package:drift/native.dart';
import 'package:uuid/uuid.dart';
import 'package:meta/meta.dart';
import '../entities.dart';

class Habits extends Table {
  @override
  String get tableName => 'habits';

  @override
  int get primaryKey => autoIncrement() as Int;

  TextColumn<int> get id => integer().autoIncrement().customConstraint('PRIMARY KEY')();
  TextColumn get name => text('name').withLength(min: 1, max: 50);
  DateTimeColumn get scheduledTime => dateTime('scheduled_time').nullable();
  TextColumn get tag => text('tag').withLength(max: 30)?;
  IntColumn get streakCount => integer('streak_count').withDefault(const Nothing())();
  DateTimeColumn get lastCompleted => date('last_completed').nullable();
  ListColumn<DateTime> get completionDates => listDateTime('completion_dates');
  BoolColumn get isCompletedToday => boolean('is_completed_today');
}