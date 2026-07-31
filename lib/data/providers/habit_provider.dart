// Riverpod Providers\nimport 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:habit_flow/data/repositories/habit_repository.dart';
import 'package:habit_flow/domain/use_cases.dart';

final habitRepositoryProvider = Provider<HabitRepository>((ref) => DriftHabitRepository(AppDatabase()));

// Future Provider for initial habits list\nfinal habitsProvider = FutureProvider<Habit>((ref) async {
  final repo = ref.watch(habitRepositoryProvider);
  return GetHabitsUseCase(repo).call();
});

// Action Providers\nfinal addHabit = FunctionProvider<Habit>((ref, String name, DateTime scheduledTime, String? tag) async {
  final repo = ref.watch(habitRepositoryProvider);
  return AddHabitUseCase(repo).call(name, scheduledTime, tag);
});

final updateHabit = FunctionProvider<Habit>((ref, String id, String name, DateTime scheduledTime, String? tag) async {
  final repo = ref.watch(habitRepositoryProvider);
  return UpdateHabitUseCase(repo).call(id, name, scheduledTime, tag);
});

final deleteHabit = FunctionProvider<Void>((ref, String id) async {
  final repo = ref.watch(habitRepositoryProvider);
  return await DeleteHabitUseCase(repo).call(id);
});

// Stream Provider for real-time updates (if needed)\n// final habitsStream = StreamProvider<Habit>((ref) {
//   final repo = ref.watch(habitRepositoryProvider);
//   return repo.db.habits.watch();
// });