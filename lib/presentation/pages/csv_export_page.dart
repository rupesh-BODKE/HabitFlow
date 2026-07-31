// CSV Export Implementation
import 'package:flutter/material.dart';
import 'package:csv/csv.dart';

// Export Page with CSV functionality
class CsvExportPage extends ConsumerWidget {
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return Scaffold(
      appBar: AppBar(title: Text('Export Data')),
      body: Center(
        child: ElevatedButton(
          onPressed: () async {
            final csvData = await _exportHabitsToCsv();
            final blob = html.Blob([csvData], 'text/csv');
            final url = html.Url.createObjectUrlFromBlob(blob);
            final anchor = html.AnchorElement(href: url)...
              ..setAttribute('download', 'habits_export.csv');
            anchor.click();
          },
          child: Text('Export to CSV'),
        ),
      ),
    );
  }

  Future<String> _exportHabitsToCsv() async {
    final habits = await ref.read(habitRepositoryProvider).getAllHabits();
    final rows = habits.map((h) => [h.name, h.scheduledTime.toString()]).toList();
    return const ListToCsvConverter().convert(rows);
  }
}