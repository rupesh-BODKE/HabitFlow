// Domain Layer - Use Cases
import 'package:habit_flow/domain/entities.dart';
import 'package:habit_flow/data/repositories/habit_repository.dart';

class AddHabitUseCase {
  final HabitRepository habitRepository;

  AddHabitUseCase(this.habitRepository);

  Future<Habit> call(String name, DateTime scheduledTime, String? tag) {
    final habit = Habit(
      id: const Uuid().v4(),
      name: name,
      scheduledTime: scheduledTime,
      tag: tag,
    );
    return habitRepository.insertHabit(habit);
  }
}

class UpdateHabitUseCase {
  final HabitRepository habitRepository;

  UpdateHabitUseCase(this.habitRepository);

  Future<Habit> call(String id, String name, DateTime scheduledTime, String? tag) {
    final habit = Habit(
      id: id,
      name: name,
      scheduledTime: scheduledTime,
      tag: tag,
    );
    return habitRepository.updateHabit(habit);
  }
}

class DeleteHabitUseCase {
  final HabitRepository habitRepository;

  DeleteHabitUseCase(this.habitRepository);

  Future<void> call(String id) {
    return habitRepository.deleteHabit(id);
  }
}

class GetHabitsUseCase {
  final HabitRepository habitRepository;

  GetHabitsUseCase(this.habitRepository);

  Future<List<Habit>> call() {
    return habitRepository.getAllHabits();
  }
}