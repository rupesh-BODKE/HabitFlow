// Data Layer - Goal Drift Model
import 'package:drift/drift.dart';
import 'package:uuid/uuid.dart';
import '../entities.dart';

class Goals extends Table {
  @override
  String get tableName => 'goals';

  @override
  int get primaryKey => autoIncrement() as Int;

  TextColumn get id => integer().autoIncrement().customConstraint('PRIMARY KEY')();
  TextColumn get title => text('title').withLength(min: 1, max: 100);
  IntColumn get targetDays => integer('target_days');
  IntColumn get completedDays => integer('completed_days').withDefault(const Nothing())();
  DateColumn get startDate => date('start_date');
  DateColumn? get endDate => date('end_date').nullable();
  FloatColumn get progressPercentage => float('progress_percentage').withDefault(const Constant(0));
}

// Extension to calculate progress automatically
abstract class GoalMappable {
  GoalEntity toEntity(Goal entity);
  Goal fromEntity(GoalEntity entity);
}

// Helper extension
extension GoalExtension on Goals {
  Future<List<Goal>> getAllGoals() async {
    return await (select(this)).get().then((rows) =>
      rows.map((row) => GoalEntity.fromDb(row)).toList());
  }
}