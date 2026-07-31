// Domain Layer - Core Entities with proper types
import 'package:uuid/uuid.dart';

class Habit {
  final String id;
  final String name;
  final DateTime scheduledTime;
  final String? tag;
  final int streakCount;
  final DateTime? lastCompleted;
  final List<String> completionDates;
  final bool isCompletedToday;

  Habit({
    required this.id,
    required this.name,
    required this.scheduledTime,
    this.tag,
    this.streakCount = 0,
    this.lastCompleted,
    this.completionDates = const [],
    this.isCompletedToday = false,
  });

  Habit copyWith({
    String? name,
    DateTime? scheduledTime,
    String? tag,
    int? streakCount,
    DateTime? lastCompleted,
    List<String>? completionDates,
    bool? isCompletedToday,
  }) {
    return Habit(
      id: id,
      name: name ?? this.name,
      scheduledTime: scheduledTime ?? this.scheduledTime,
      tag: tag ?? this.tag,
      streakCount: streakCount ?? this.streakCount,
      lastCompleted: lastCompleted ?? this.lastCompleted,
      completionDates: completionDates ?? this.completionDates,
      isCompletedToday: isCompletedToday ?? this.isCompletedToday,
    );
  }
}

class Goal {
  final String id;
  final String title;
  final int targetDays;
  final int completedDays;
  final DateTime startDate;
  final DateTime? endDate;
  final double progressPercentage;

  Goal({
    required this.id,
    required this.title,
    required this.targetDays,
    this.completedDays = 0,
    required this.startDate,
    this.endDate,
    this.progressPercentage = 0.0,
  });

  double calculateProgress() => (completedDays / targetDays) * 100;
}

class Tag {
  final int id;
  final String name;

  Tag({
    required this.id,
    required this.name,
  });
}