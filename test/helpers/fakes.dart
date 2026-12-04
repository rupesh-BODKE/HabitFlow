import 'dart:math';

import 'package:habit_flow/data/repositories/goal_repository.dart';
import 'package:habit_flow/data/repositories/habit_repository.dart';
import 'package:habit_flow/data/repositories/settings_repository.dart';
import 'package:habit_flow/data/repositories/tag_repository.dart';
import 'package:habit_flow/domain/entities.dart';

/// In-memory [HabitRepository] used to keep tests free of a real database.
class FakeHabitRepository implements HabitRepository {
  final Map<int, Habit> _store = {};
  int _nextId = 1;

  FakeHabitRepository([Iterable<Habit> seed = const []]) {
    for (final habit in seed) {
      _store[habit.id] = habit;
      _nextId = max(_nextId, habit.id + 1);
    }
  }

  @override
  Future<List<Habit>> getAllHabits() async => List.unmodifiable(_store.values);

  @override
  Future<Habit?> getHabitById(int id) async => _store[id];

  @override
  Future<Habit> insertHabit(Habit habit) async {
    final saved = habit.copyWith(id: _nextId++);
    _store[saved.id] = saved;
    return saved;
  }

  @override
  Future<Habit> updateHabit(Habit habit) async {
    _store[habit.id] = habit;
    return habit;
  }

  @override
  Future<void> deleteHabit(int id) async {
    _store.remove(id);
  }
}

/// In-memory [GoalRepository] used to keep tests free of a real database.
class FakeGoalRepository implements GoalRepository {
  final Map<int, Goal> _store = {};
  int _nextId = 1;

  FakeGoalRepository([Iterable<Goal> seed = const []]) {
    for (final goal in seed) {
      _store[goal.id] = goal;
      _nextId = max(_nextId, goal.id + 1);
    }
  }

  @override
  Future<List<Goal>> getAllGoals() async => List.unmodifiable(_store.values);

  @override
  Future<Goal?> getGoalById(int id) async => _store[id];

  @override
  Future<Goal> insertGoal(Goal goal) async {
    final saved = goal.copyWith(id: _nextId++);
    _store[saved.id] = saved;
    return saved;
  }

  @override
  Future<Goal> updateGoal(Goal goal) async {
    _store[goal.id] = goal;
    return goal;
  }

  @override
  Future<void> deleteGoal(int id) async {
    _store.remove(id);
  }
}

/// In-memory [TagRepository] used to keep tests free of a real database.
class FakeTagRepository implements TagRepository {
  final Map<int, Tag> _store = {};
  int _nextId = 1;

  FakeTagRepository([Iterable<Tag> seed = const []]) {
    for (final tag in seed) {
      _store[tag.id] = tag;
      _nextId = max(_nextId, tag.id + 1);
    }
  }

  @override
  Future<List<Tag>> getAllTags() async => List.unmodifiable(_store.values);

  @override
  Future<Tag?> getTagById(int id) async => _store[id];

  @override
  Future<Tag> insertTag(String name) async {
    final tag = Tag(id: _nextId++, name: name);
    _store[tag.id] = tag;
    return tag;
  }

  @override
  Future<Tag> updateTag(int id, String newName) async {
    final tag = Tag(id: id, name: newName);
    _store[id] = tag;
    return tag;
  }

  @override
  Future<void> deleteTag(int id) async {
    _store.remove(id);
  }
}

/// In-memory [SettingsRepository] used to keep tests free of
/// `shared_preferences`.
class FakeSettingsRepository implements SettingsRepository {
  String? _themeMode;
  bool _remindersEnabled;
  String? _language;

  FakeSettingsRepository({
    String? themeMode,
    bool remindersEnabled = false,
    String? language,
  })  : _themeMode = themeMode,
        _remindersEnabled = remindersEnabled,
        _language = language;

  @override
  String? getThemeMode() => _themeMode;

  @override
  Future<void> setThemeMode(String mode) async {
    _themeMode = mode;
  }

  @override
  bool getRemindersEnabled() => _remindersEnabled;

  @override
  Future<void> setRemindersEnabled(bool enabled) async {
    _remindersEnabled = enabled;
  }

  @override
  String? getLanguage() => _language;

  @override
  Future<void> setLanguage(String language) async {
    _language = language;
  }
}
