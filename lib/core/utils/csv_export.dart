import 'dart:io';

import 'package:csv/csv.dart';
import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';
import 'package:share_plus/share_plus.dart';

import '../../domain/entities.dart';

/// Builds a CSV of all habits and goals, writes it to a temporary file, and
/// hands it to the system share sheet.
Future<void> exportHabitFlowCsv({
  required List<Habit> habits,
  required List<Goal> goals,
}) async {
  final rows = <List<Object>>[
    ['HabitFlow data export'],
    <Object>[],
    ['Habits'],
    ['Name', 'Scheduled time', 'Tag', 'Streak', 'Last completed', 'Completion dates'],
    for (final h in habits)
      <Object>[
        h.name,
        h.scheduledTime?.toIso8601String() ?? '',
        h.tag ?? '',
        h.streakCount,
        h.lastCompleted?.toIso8601String() ?? '',
        h.completionDates.map((d) => d.toIso8601String()).join(', '),
      ],
    <Object>[],
    ['Goals'],
    ['Title', 'Target days', 'Completed days', 'Start date', 'End date', 'Progress'],
    for (final g in goals)
      <Object>[
        g.title,
        g.targetDays,
        g.completedDays,
        g.startDate.toIso8601String(),
        g.endDate?.toIso8601String() ?? '',
        '${(g.progress * 100).toStringAsFixed(1)}%',
      ],
  ];

  final csv = const ListToCsvConverter().convert(rows);
  final dir = await getTemporaryDirectory();
  final file = File(p.join(dir.path, 'habitflow_export.csv'));
  await file.writeAsString(csv);
  await SharePlus.instance.share(
    ShareParams(
      files: [XFile(file.path, mimeType: 'text/csv')],
      subject: 'HabitFlow data export',
    ),
  );
}
