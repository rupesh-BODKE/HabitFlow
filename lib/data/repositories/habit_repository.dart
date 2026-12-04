import 'package:drift/drift.dart';

import '../../core/utils/date_utils.dart';
import '../../domain/entities.dart';
import '../models/database.dart';

/// Storage contract for habits. Implementations hide the persistence backend
/// (currently Drift/SQLite) behind a clean domain-facing interface.
abstract class HabitRepository {
  Future<List<Habit>> getAllHabits();
  Future<Habit?> getHabitById(int id);
  Future<Habit> insertHabit(Habit habit);
  Future<Habit> updateHabit(Habit habit);
  Future<void> deleteHabit(int id);
}

/// Persists habits to Drift/SQLite.
///
/// Since schema v2 the completion history lives in the `habit_completions`
/// table (one `yyyy-MM-dd` row per day) instead of a pipe-separated column.
/// [streakCount] and [lastCompleted] on the entity are recomputed from those
/// rows on every read, so they can never go stale; the database columns are
/// kept as a write-through cache only.
class DriftHabitRepository implements HabitRepository {
  final AppDatabase db;

  DriftHabitRepository(this.db);

  @override
  Future<List<Habit>> getAllHabits() async {
    final rows = await db.getAllHabitRows();
    // Deterministic order (insertion order) without relying on SQLite's
    // unspecified row order.
    rows.sort((a, b) => a.id.compareTo(b.id));
    final completions = await db.getAllCompletions();
    final byHabit = <int, List<String>>{};
    for (final completion in completions) {
      byHabit.putIfAbsent(completion.habitId, () => []).add(completion.completedDay);
    }
    return rows
        .map((row) => _toEntity(row, byHabit[row.id] ?? const []))
        .toList(growable: false);
  }

  @override
  Future<Habit?> getHabitById(int id) async {
    final row = await db.getHabitRowById(id);
    if (row == null) return null;
    final completions = await db.getCompletionsForHabit(id);
    return _toEntity(row, completions.map((c) => c.completedDay).toList());
  }

  @override
  Future<Habit> insertHabit(Habit habit) async {
    // The id is deliberately omitted on insert so SQLite assigns the rowid.
    // Passing an explicit 0 would store rowid 0 and make the *next* insert
    // fail with a primary-key violation (see test/drift_repositories_test.dart).
    return db.transaction(() async {
      final id = await db.insertHabitRow(_toCompanion(habit, withId: false));
      for (final day in _dayStrings(habit.completionDates)) {
        await db.insertCompletionIfAbsent(id, day);
      }
      return habit.copyWith(id: id);
    });
  }

  @override
  Future<Habit> updateHabit(Habit habit) async {
    await db.transaction(() async {
      await db.updateHabitRow(_toCompanion(habit));
      await _syncCompletions(habit.id, habit.completionDates);
    });
    return habit;
  }

  @override
  Future<void> deleteHabit(int id) async {
    await db.transaction(() async {
      // No foreign key on habit_completions (a REPLACE INTO on the habits
      // row would otherwise cascade away the whole history), so the
      // completions are removed explicitly.
      await db.deleteCompletionsForHabit(id);
      await db.deleteHabitRow(id);
    });
  }

  /// Brings the completion rows of [habitId] in exactly line with [dates]:
  /// removes days that are no longer wanted, inserts days that are missing.
  Future<void> _syncCompletions(int habitId, List<DateTime> dates) async {
    final existing = await db.getCompletionsForHabit(habitId);
    final existingDays = existing.map((c) => c.completedDay).toSet();
    final wanted = _dayStrings(dates).toSet();
    for (final day in existingDays.difference(wanted)) {
      await db.deleteCompletion(habitId, day);
    }
    for (final day in wanted.difference(existingDays)) {
      await db.insertCompletionIfAbsent(habitId, day);
    }
  }

  /// Deduplicated, sorted `yyyy-MM-dd` strings for [dates].
  static List<String> _dayStrings(List<DateTime> dates) {
    return dates.map(formatFullDate).toSet().toList()..sort();
  }

  HabitsCompanion _toCompanion(Habit habit, {bool withId = true}) {
    return HabitsCompanion(
      id: withId ? Value(habit.id) : const Value.absent(),
      name: Value(habit.name),
      scheduledTime: Value(habit.scheduledTime),
      tag: Value(habit.tag),
      // Write-through cache; readers recompute both from the completions.
      streakCount: Value(habit.streakCount),
      lastCompleted: Value(habit.lastCompleted),
    );
  }

  Habit _toEntity(HabitRow row, List<String> completionDays) {
    // tryParse + whereType: one corrupt legacy row must never take down
    // the whole habit list.
    final dates = completionDays
        .map(DateTime.tryParse)
        .whereType<DateTime>()
        .toList()
      ..sort();
    return Habit(
      id: row.id,
      name: row.name,
      scheduledTime: row.scheduledTime,
      tag: row.tag,
      // Derived on read, never stale: a streak only lives while the most
      // recent completion is today or yesterday.
      streakCount: computeStreak(dates),
      lastCompleted: dates.isEmpty ? null : dates.last,
      completionDates: dates,
    );
  }
}