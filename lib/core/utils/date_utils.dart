/// Date and time helpers shared across the app.
library;

/// Returns [date] with its time components zeroed.
DateTime dateOnly(DateTime date) => DateTime(date.year, date.month, date.day);

/// Whether [a] and [b] fall on the same calendar day.
bool isSameDay(DateTime a, DateTime b) =>
    a.year == b.year && a.month == b.month && a.day == b.day;

/// Serializes [dates] into a pipe-separated ISO-8601 string for storage.
String encodeDates(List<DateTime> dates) =>
    dates.map((d) => d.toIso8601String()).join('|');

/// Parses a string produced by [encodeDates] back into a list of dates.
List<DateTime> decodeDates(String raw) {
  if (raw.isEmpty) return const [];
  return raw
      .split('|')
      .where((s) => s.isNotEmpty)
      .map(DateTime.parse)
      .toList(growable: false);
}

/// Current streak: the number of consecutive calendar days ending at the
/// most recent completion date in [dates] — but only while that most recent
/// completion is today or yesterday. An older gap means the chain is broken
/// and the streak reads 0, so a habit abandoned three days ago never shows a
/// stale count. Duplicate dates for the same day are counted once.
///
/// [today] overrides the reference day (used by tests).
int computeStreak(List<DateTime> dates, {DateTime? today}) {
  final unique = dates.map(dateOnly).toSet().toList()..sort();
  if (unique.isEmpty) return 0;
  final reference = dateOnly(today ?? DateTime.now());
  if (reference.difference(unique.last).inDays > 1) return 0;
  var streak = 1;
  for (var i = unique.length - 1; i > 0; i--) {
    if (unique[i].difference(unique[i - 1]).inDays == 1) {
      streak++;
    } else {
      break;
    }
  }
  return streak;
}

/// The last [n] calendar days ending with [end] (inclusive), oldest first.
List<DateTime> lastNDays(int n, {DateTime? end}) {
  final last = dateOnly(end ?? DateTime.now());
  return List.generate(n, (i) => last.subtract(Duration(days: n - 1 - i)));
}

/// Formats a time-of-day as e.g. "8:30 AM", or "Anytime" when null.
String formatTime(DateTime? time) {
  if (time == null) return 'Anytime';
  final hour12 = time.hour % 12 == 0 ? 12 : time.hour % 12;
  final period = time.hour >= 12 ? 'PM' : 'AM';
  final minute = time.minute.toString().padLeft(2, '0');
  return '$hour12:$minute $period';
}

/// Formats a date as e.g. "Mon 12".
String formatDay(DateTime day) {
  const weekdays = ['Mon', 'Tue', 'Wed', 'Thu', 'Fri', 'Sat', 'Sun'];
  return '${weekdays[day.weekday - 1]} ${day.day}';
}

/// Formats a date's month as e.g. "Jan" (yearly chart labels).
String formatMonth(DateTime month) {
  const months = [
    'Jan', 'Feb', 'Mar', 'Apr', 'May', 'Jun',
    'Jul', 'Aug', 'Sep', 'Oct', 'Nov', 'Dec',
  ];
  return months[month.month - 1];
}

/// Formats a date as a machine-friendly "yyyy-MM-dd" string.
String formatFullDate(DateTime date) {
  final month = date.month.toString().padLeft(2, '0');
  final day = date.day.toString().padLeft(2, '0');
  return '${date.year}-$month-$day';
}
