import '../core/utils/date_utils.dart';

/// A single habit the user tracks.
class Habit {
  final int id;
  final String name;

  /// Preferred time of day for this habit, or null for "anytime".
  final DateTime? scheduledTime;

  /// Optional label used to group habits.
  final String? tag;

  final int streakCount;

  /// Most recent completion date, if any.
  final DateTime? lastCompleted;

  /// Every day this habit has been completed, oldest first.
  final List<DateTime> completionDates;

  const Habit({
    this.id = 0,
    required this.name,
    this.scheduledTime,
    this.tag,
    this.streakCount = 0,
    this.lastCompleted,
    this.completionDates = const [],
  });

  /// Whether the habit was completed on the given calendar day.
  bool isCompletedOn(DateTime day) =>
      completionDates.any((d) => isSameDay(d, day));

  bool get isCompletedToday => isCompletedOn(DateTime.now());

  /// Sentinel distinguishing "keep the current value" from an explicit null,
  /// so nullable fields (tag, scheduledTime, lastCompleted) can be cleared.
  static const Object _unset = Object();

  Habit copyWith({
    int? id,
    String? name,
    Object? scheduledTime = _unset,
    Object? tag = _unset,
    int? streakCount,
    Object? lastCompleted = _unset,
    List<DateTime>? completionDates,
  }) {
    return Habit(
      id: id ?? this.id,
      name: name ?? this.name,
      scheduledTime: identical(scheduledTime, _unset)
          ? this.scheduledTime
          : scheduledTime as DateTime?,
      tag: identical(tag, _unset) ? this.tag : tag as String?,
      streakCount: streakCount ?? this.streakCount,
      lastCompleted: identical(lastCompleted, _unset)
          ? this.lastCompleted
          : lastCompleted as DateTime?,
      completionDates: completionDates ?? this.completionDates,
    );
  }
}

/// A longer-term target made up of [targetDays] days of effort.
class Goal {
  final int id;
  final String title;
  final int targetDays;
  final int completedDays;
  final DateTime startDate;
  final DateTime? endDate;

  const Goal({
    this.id = 0,
    required this.title,
    this.targetDays = 21,
    this.completedDays = 0,
    required this.startDate,
    this.endDate,
  });

  /// Completion ratio in the range 0.0–1.0.
  double get progress {
    if (targetDays <= 0) return 0;
    return (completedDays / targetDays).clamp(0.0, 1.0);
  }

  bool get isComplete => completedDays >= targetDays;

  int get daysRemaining => targetDays - completedDays < 0 ? 0 : targetDays - completedDays;

  /// Sentinel distinguishing "keep the current value" from an explicit null,
  /// so [endDate] can be cleared (same pattern as [Habit]).
  static const Object _unset = Object();

  Goal copyWith({
    int? id,
    String? title,
    int? targetDays,
    int? completedDays,
    DateTime? startDate,
    Object? endDate = _unset,
  }) {
    return Goal(
      id: id ?? this.id,
      title: title ?? this.title,
      targetDays: targetDays ?? this.targetDays,
      completedDays: completedDays ?? this.completedDays,
      startDate: startDate ?? this.startDate,
      endDate: identical(endDate, _unset) ? this.endDate : endDate as DateTime?,
    );
  }
}

/// A label that can be attached to habits.
class Tag {
  final int id;
  final String name;

  const Tag({this.id = 0, required this.name});

  Tag copyWith({int? id, String? name}) =>
      Tag(id: id ?? this.id, name: name ?? this.name);
}
