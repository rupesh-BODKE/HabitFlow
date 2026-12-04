import 'package:csv/csv.dart';

import '../../domain/entities.dart';
import 'date_utils.dart';

/// The habits and goals contained in a parsed HabitFlow CSV backup.
class ParsedBackup {
  final List<Habit> habits;
  final List<Goal> goals;

  const ParsedBackup({required this.habits, required this.goals});

  const ParsedBackup.empty()
      : habits = const [],
        goals = const [];
}

/// The first cell of [row] rendered as trimmed lowercase text, for
/// section-header detection. The `csv` package parses bare unquoted
/// numbers (e.g. a title that is a year) into `int` / `double`, so cells
/// are not necessarily strings.
String _cellText(List<dynamic> row) => _cell(row, 0).toLowerCase();

/// Parses a CSV file produced by [exportHabitFlowCsv] (see `csv_export.dart`)
/// back into entities.
///
/// The exporter writes a title row, then a `Habits` section and a `Goals`
/// section, each introduced by a section header row followed by a column
/// header row. The parser is deliberately tolerant: it locates the two
/// section headers wherever they appear, stops each section at the first
/// blank row (or the next section header), and ignores unparseable date
/// cells instead of failing the whole file. It throws a [FormatException]
/// only when the file contains no recognizable section at all.
ParsedBackup parseHabitFlowCsv(String raw) {
  var text = raw.replaceAll('\r\n', '\n').replaceAll('\r', '\n');
  if (text.trim().isEmpty) {
    throw const FormatException('The file is empty');
  }
  // Some platforms (and file managers) save CSV with a UTF-8 BOM; strip it
  // so the first row is not glued to the title (e.g. "\ufeffHabitFlow...").
  if (text.codeUnitAt(0) == 0xFEFF) {
    text = text.substring(1);
  }

  // The csv package splits rows on its end-of-line marker, which defaults
  // to CRLF: feeding it LF-only text makes the whole file parse as a single
  // row (and no section is ever found). Feed it CRLF-normalised text.
  final toParse = text.replaceAll('\n', '\r\n');

  final List<List<dynamic>> rows;
  try {
    rows = const CsvToListConverter().convert(toParse);
  } on Exception catch (error) {
    throw FormatException('Could not parse the CSV file: $error');
  }

  var habitsHeader = -1;
  var goalsHeader = -1;
  for (var i = 0; i < rows.length; i++) {
    final first = _cellText(rows[i]);
    if (first == 'habits') {
      habitsHeader = i;
    } else if (first == 'goals') {
      goalsHeader = i;
    }
  }
  if (habitsHeader < 0 && goalsHeader < 0) {
    // Diagnostic so a failure on a real device points at the offending
    // bytes instead of just "no section was found".
    final preview = rows.take(6).map(
          (r) => r.map((cell) => cell == null ? '' : cell.toString()).join('|'),
        );
    throw FormatException(
      'This does not look like a HabitFlow export: no "Habits" or "Goals" '
      'section was found. Rows seen: ${preview.join(' // ')}',
    );
  }

  final habits = <Habit>[];
  if (habitsHeader >= 0) {
    // +1 skips the column-header row; data starts on the next line.
    for (var i = habitsHeader + 2; i < rows.length; i++) {
      final row = rows[i];
      final name = _cell(row, 0);
      if (name.isEmpty) {
        break;
      }
      final first = name.toLowerCase();
      if (first == 'goals' || first == 'habits') {
        break;
      }
      habits.add(_parseHabitRow(row, name));
    }
  }

  final goals = <Goal>[];
  if (goalsHeader >= 0) {
    for (var i = goalsHeader + 2; i < rows.length; i++) {
      final row = rows[i];
      final title = _cell(row, 0);
      if (title.isEmpty) {
        break;
      }
      final first = title.toLowerCase();
      if (first == 'habits' || first == 'goals') {
        break;
      }
      goals.add(_parseGoalRow(row, title));
    }
  }

  return ParsedBackup(habits: habits, goals: goals);
}

Habit _parseHabitRow(List<dynamic> row, String name) {
  final tag = _cell(row, 2);
  final dates = <DateTime>[];
  final datesCell = _cell(row, 5);
  if (datesCell.isNotEmpty) {
    for (final part in datesCell.split(',')) {
      final parsed = _parseDate(part);
      if (parsed != null) {
        dates.add(dateOnly(parsed));
      }
    }
  }
  dates.sort();
  return Habit(
    name: name,
    scheduledTime: _parseDate(_cell(row, 1)),
    tag: tag.isEmpty ? null : tag,
    // The stored streak is a denormalized convenience value; recompute it so
    // an inconsistent backup can never import a wrong streak. The chain may
    // be months old (backups are restored long after they were exported),
    // so the streak counts as it stands and only goes *stale* when the
    // habit is next read — DriftHabitRepository recomputes it then.
    streakCount: computeStreak(dates, today: dates.isEmpty ? null : dates.last),
    lastCompleted: dates.isEmpty ? null : dates.last,
    completionDates: dates,
  );
}

Goal _parseGoalRow(List<dynamic> row, String title) {
  final targetDays = (_parseDays(_cell(row, 1)) ?? 21).clamp(1, 3650);
  final completedDays = (_parseDays(_cell(row, 2)) ?? 0).clamp(0, targetDays);
  return Goal(
    title: title,
    targetDays: targetDays,
    completedDays: completedDays,
    startDate: _parseDate(_cell(row, 3)) ?? DateTime.now(),
    endDate: _parseDate(_cell(row, 4)),
  );
}

/// Normalizes cell [index] of [row] to a trimmed string ('' when missing,
/// null — the CSV converter auto-converts empty cells to null — or a bare
/// number the converter typed as `int` / `double`).
String _cell(List<dynamic> row, int index) {
  if (index >= row.length) {
    return '';
  }
  final value = row[index];
  return value == null ? '' : value.toString().trim();
}

DateTime? _parseDate(String cell) {
  // Dates are joined with ', ' in the export, so split parts can carry a
  // leading space — DateTime.tryParse is strict about whitespace.
  final trimmed = cell.trim();
  if (trimmed.isEmpty) {
    return null;
  }
  return DateTime.tryParse(trimmed);
}

int? _parseDays(String cell) => int.tryParse(cell);
