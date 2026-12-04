import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:habit_flow/app.dart';
import 'package:habit_flow/core/utils/date_utils.dart';
import 'package:habit_flow/data/providers/goal_providers.dart';
import 'package:habit_flow/data/providers/habit_providers.dart';
import 'package:habit_flow/data/providers/reminder_providers.dart';
import 'package:habit_flow/data/providers/settings_providers.dart';
import 'package:habit_flow/data/providers/tag_providers.dart';
import 'package:habit_flow/data/services/reminder_scheduler.dart';
import 'package:habit_flow/domain/entities.dart';

import 'helpers/fakes.dart';

Widget buildApp({
  FakeHabitRepository? habits,
  FakeGoalRepository? goals,
  FakeTagRepository? tags,
  FakeSettingsRepository? settings,
  ReminderScheduler? reminders,
}) {
  return ProviderScope(
    overrides: [
      habitRepositoryProvider.overrideWithValue(habits ?? FakeHabitRepository()),
      goalRepositoryProvider.overrideWithValue(goals ?? FakeGoalRepository()),
      tagRepositoryProvider.overrideWithValue(tags ?? FakeTagRepository()),
      settingsRepositoryProvider
          .overrideWithValue(settings ?? FakeSettingsRepository()),
      reminderSchedulerProvider
          .overrideWithValue(reminders ?? const NoOpReminderScheduler()),
    ],
    child: const HabitFlowApp(),
  );
}

/// Switches the bottom navigation bar to [label].
///
/// IndexedStack keeps every page in the tree, so labels must be scoped to the
/// navigation bar to avoid matching offstage page titles.
Future<void> goToTab(WidgetTester tester, String label) async {
  await tester.tap(
    find.descendant(of: find.byType(NavigationBar), matching: find.text(label)),
  );
  await tester.pumpAndSettle();
}

void main() {
  testWidgets('shows the empty habits state on launch', (tester) async {
    await tester.pumpWidget(buildApp());
    await tester.pumpAndSettle();

    expect(find.text('No habits yet'), findsOneWidget);
    expect(find.byType(NavigationBar), findsOneWidget);
  });

  testWidgets('adds a habit through the dialog', (tester) async {
    final repo = FakeHabitRepository();
    await tester.pumpWidget(buildApp(habits: repo));
    await tester.pumpAndSettle();

    await tester.tap(find.byType(FloatingActionButton).hitTestable());
    await tester.pumpAndSettle();
    expect(find.text('Add habit'), findsOneWidget);

    await tester.enterText(
      find.widgetWithText(TextFormField, 'Name'),
      'Morning run',
    );
    await tester.tap(find.text('Save'));
    await tester.pumpAndSettle();

    expect(find.text('Morning run'), findsOneWidget);
    expect(find.text('No habits yet'), findsNothing);
  });

  testWidgets('validates an empty habit name', (tester) async {
    await tester.pumpWidget(buildApp());
    await tester.pumpAndSettle();

    await tester.tap(find.byType(FloatingActionButton).hitTestable());
    await tester.pumpAndSettle();
    await tester.tap(find.text('Save'));
    await tester.pumpAndSettle();

    expect(find.text('Name is required'), findsOneWidget);
    expect(find.text('Add habit'), findsOneWidget); // dialog stays open
  });

  testWidgets('toggles habit completion', (tester) async {
    final repo = FakeHabitRepository([Habit(id: 1, name: 'Read')]);
    await tester.pumpWidget(buildApp(habits: repo));
    await tester.pumpAndSettle();

    expect(find.byIcon(Icons.radio_button_unchecked), findsOneWidget);
    await tester.tap(find.byIcon(Icons.radio_button_unchecked));
    await tester.pumpAndSettle();

    expect(find.byIcon(Icons.radio_button_unchecked), findsNothing);
    // Selected nav icon + the card's completed icon.
    expect(find.byIcon(Icons.check_circle), findsNWidgets(2));
  });

  testWidgets('deletes a habit after confirmation', (tester) async {
    final repo = FakeHabitRepository([Habit(id: 1, name: 'Read')]);
    await tester.pumpWidget(buildApp(habits: repo));
    await tester.pumpAndSettle();

    await tester.tap(find.byType(PopupMenuButton<String>));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Delete'));
    await tester.pumpAndSettle();

    expect(find.text('Delete habit?'), findsOneWidget);
    await tester.tap(find.widgetWithText(FilledButton, 'Delete'));
    await tester.pumpAndSettle();

    expect(find.text('No habits yet'), findsOneWidget);
  });

  testWidgets('adds a goal and tracks progress', (tester) async {
    final repo = FakeGoalRepository();
    await tester.pumpWidget(buildApp(goals: repo));
    await tester.pumpAndSettle();

    await goToTab(tester, 'Goals');
    expect(find.text('No goals yet'), findsOneWidget);

    await tester.tap(find.byType(FloatingActionButton).hitTestable());
    await tester.pumpAndSettle();
    expect(find.text('Add goal'), findsOneWidget);

    await tester.enterText(
      find.widgetWithText(TextFormField, 'Title'),
      'Write a book',
    );
    await tester.enterText(
      find.widgetWithText(TextFormField, 'Target days'),
      '30',
    );
    await tester.tap(find.text('Save'));
    await tester.pumpAndSettle();

    expect(find.text('Write a book'), findsOneWidget);
    expect(find.textContaining('0/30'), findsOneWidget);

    await tester.tap(find.byIcon(Icons.add_circle_outline));
    await tester.pumpAndSettle();
    expect(find.textContaining('1/30'), findsOneWidget);
  });

  testWidgets('goal progress can be undone', (tester) async {
    final repo = FakeGoalRepository([
      Goal(
        id: 1,
        title: 'Write',
        targetDays: 5,
        completedDays: 2,
        startDate: DateTime(2026),
      ),
    ]);
    await tester.pumpWidget(buildApp(goals: repo));
    await tester.pumpAndSettle();

    await goToTab(tester, 'Goals');
    expect(find.textContaining('2/5'), findsOneWidget);

    await tester.tap(find.byIcon(Icons.remove_circle_outline));
    await tester.pumpAndSettle();
    expect(find.textContaining('1/5'), findsOneWidget);
  });

  testWidgets('undo is disabled at zero days', (tester) async {
    final repo = FakeGoalRepository([
      Goal(id: 1, title: 'Write', targetDays: 5, startDate: DateTime(2026)),
    ]);
    await tester.pumpWidget(buildApp(goals: repo));
    await tester.pumpAndSettle();

    await goToTab(tester, 'Goals');
    final undoButton = find.widgetWithIcon(
      IconButton,
      Icons.remove_circle_outline,
    );
    expect(tester.widget<IconButton>(undoButton).onPressed, isNull);
  });

  testWidgets('statistics renders the weekly chart', (tester) async {
    final repo = FakeHabitRepository([
      Habit(id: 1, name: 'Read', completionDates: [DateTime.now()]),
    ]);
    await tester.pumpWidget(buildApp(habits: repo));
    await tester.pumpAndSettle();

    await goToTab(tester, 'Stats');
    expect(find.text('Done today'), findsOneWidget);
    expect(find.text('Best streak'), findsOneWidget);

    // The chart card sits below the fold in the 600px-tall test viewport.
    await tester.dragUntilVisible(
      find.text('Completions this week'),
      find.byType(ListView).hitTestable().first,
      const Offset(0, -100),
    );
    await tester.pumpAndSettle();

    expect(find.text('Completions this week'), findsOneWidget);
    expect(find.byType(BarChart), findsOneWidget);
  });

  testWidgets('statistics chart range switches to month and year',
      (tester) async {
    final repo = FakeHabitRepository([
      Habit(id: 1, name: 'Read', completionDates: [DateTime.now()]),
    ]);
    await tester.pumpWidget(buildApp(habits: repo));
    await tester.pumpAndSettle();

    await goToTab(tester, 'Stats');
    await tester.dragUntilVisible(
      find.text('Year'),
      find.byType(ListView).hitTestable().first,
      const Offset(0, -100),
    );
    await tester.pumpAndSettle();

    await tester.tap(find.text('Year').hitTestable());
    await tester.pumpAndSettle();
    expect(find.text('Completions last 12 months'), findsOneWidget);

    await tester.tap(find.text('Month').hitTestable());
    await tester.pumpAndSettle();
    expect(find.text('Completions last 30 days'), findsOneWidget);
  });

  testWidgets('backfill dialog marks past days', (tester) async {
    final today = dateOnly(DateTime.now());
    final yesterday = today.subtract(const Duration(days: 1));
    final repo = FakeHabitRepository([Habit(id: 1, name: 'Read')]);
    await tester.pumpWidget(buildApp(habits: repo));
    await tester.pumpAndSettle();

    await goToTab(tester, 'Habits');
    await tester.tap(find.byType(PopupMenuButton<String>));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Backfill days'));
    await tester.pumpAndSettle();

    expect(find.textContaining('Backfill "Read"'), findsOneWidget);

    // Yesterday's chip (the dialog lists the last 21 days, oldest first).
    await tester.ensureVisible(find.text(formatDay(yesterday)));
    await tester.pumpAndSettle();
    await tester.tap(find.text(formatDay(yesterday)).hitTestable());
    await tester.pumpAndSettle();
    await tester.tap(find.widgetWithText(FilledButton, 'Save').hitTestable());
    await tester.pumpAndSettle();

    final stored = (await repo.getHabitById(1))!;
    expect(stored.completionDates, [yesterday]);
  });

  testWidgets('deleting a tag clears it from habits', (tester) async {
    final habitRepo = FakeHabitRepository([
      Habit(id: 1, name: 'Read', tag: 'Health'),
    ]);
    final tagRepo = FakeTagRepository([const Tag(id: 1, name: 'Health')]);
    await tester.pumpWidget(buildApp(habits: habitRepo, tags: tagRepo));
    await tester.pumpAndSettle();

    await goToTab(tester, 'Tags');
    expect(find.text('Health'), findsOneWidget);

    await tester.tap(find.byType(PopupMenuButton<String>));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Delete'));
    await tester.pumpAndSettle();
    expect(find.text('Delete tag?'), findsOneWidget);
    await tester.tap(find.widgetWithText(FilledButton, 'Delete'));
    await tester.pumpAndSettle();

    expect(find.text('Health'), findsNothing);

    await goToTab(tester, 'Habits');
    expect(find.text('Read'), findsOneWidget);
    expect(find.textContaining('Health'), findsNothing);
  });

  testWidgets('renaming a tag updates habits that use it', (tester) async {
    final habitRepo = FakeHabitRepository([
      Habit(id: 1, name: 'Read', tag: 'Health'),
    ]);
    final tagRepo = FakeTagRepository([const Tag(id: 1, name: 'Health')]);
    await tester.pumpWidget(buildApp(habits: habitRepo, tags: tagRepo));
    await tester.pumpAndSettle();

    await goToTab(tester, 'Tags');
    await tester.tap(find.byType(PopupMenuButton<String>));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Rename'));
    await tester.pumpAndSettle();

    await tester.enterText(find.byType(TextField), 'Wellness');
    await tester.tap(find.widgetWithText(FilledButton, 'Save'));
    await tester.pumpAndSettle();

    expect(find.text('Wellness'), findsOneWidget);

    await goToTab(tester, 'Habits');
    expect(find.text('Read'), findsOneWidget);
    expect(find.textContaining('Wellness'), findsOneWidget);
    expect(find.textContaining('Health'), findsNothing);
  });

  testWidgets('adding a duplicate tag shows an error', (tester) async {
    final tagRepo = FakeTagRepository([const Tag(id: 1, name: 'Health')]);
    await tester.pumpWidget(buildApp(tags: tagRepo));
    await tester.pumpAndSettle();

    await goToTab(tester, 'Tags');
    await tester.tap(find.byType(FloatingActionButton).hitTestable());
    await tester.pumpAndSettle();

    // Different casing must still count as a duplicate: the dialog keeps
    // focus and shows the error inline instead of closing.
    await tester.enterText(find.byType(TextField), 'health');
    await tester.tap(find.widgetWithText(FilledButton, 'Add'));
    await tester.pumpAndSettle();

    expect(find.textContaining('already exists'), findsOneWidget);
    expect(find.text('health'), findsWidgets); // dialog still open
    expect(await tagRepo.getAllTags(), hasLength(1));

    // Recover: rename the attempt to something unique and it is added.
    await tester.enterText(find.byType(TextField), 'Workout');
    await tester.tap(find.widgetWithText(FilledButton, 'Add'));
    await tester.pumpAndSettle();

    expect(find.text('Workout'), findsOneWidget);
    expect(await tagRepo.getAllTags(), hasLength(2));
  });

  testWidgets('settings persist the theme choice', (tester) async {
    final settings = FakeSettingsRepository();
    await tester.pumpWidget(buildApp(settings: settings));
    await tester.pumpAndSettle();

    await goToTab(tester, 'Settings');
    final button = find.byType(SegmentedButton<ThemeMode>);
    expect(tester.widget<SegmentedButton<ThemeMode>>(button).selected,
        {ThemeMode.system});

    await tester.tap(find.text('Dark').hitTestable());
    await tester.pumpAndSettle();

    expect(settings.getThemeMode(), 'dark');
    expect(
      tester.widget<SegmentedButton<ThemeMode>>(button).selected,
      {ThemeMode.dark},
    );

    await tester.tap(find.text('System').hitTestable());
    await tester.pumpAndSettle();
    expect(settings.getThemeMode(), 'system');
  });

  testWidgets('a persisted dark theme is applied on launch', (tester) async {
    await tester.pumpWidget(
      buildApp(settings: FakeSettingsRepository(themeMode: 'dark')),
    );
    await tester.pumpAndSettle();

    final context = tester.element(find.byType(NavigationBar));
    expect(Theme.of(context).brightness, Brightness.dark);
  });

  testWidgets('daily reminders can be enabled', (tester) async {
    final settings = FakeSettingsRepository();
    await tester.pumpWidget(buildApp(settings: settings));
    await tester.pumpAndSettle();

    await goToTab(tester, 'Settings');
    final toggle = find.byType(SwitchListTile);
    expect(tester.widget<SwitchListTile>(toggle).value, isFalse);

    await tester.tap(toggle);
    await tester.pumpAndSettle();

    expect(tester.widget<SwitchListTile>(toggle).value, isTrue);
    expect(settings.getRemindersEnabled(), isTrue);
  });

  testWidgets('settings offer CSV import', (tester) async {
    await tester.pumpWidget(buildApp());
    await tester.pumpAndSettle();

    await goToTab(tester, 'Settings');
    expect(find.text('Export data (CSV)'), findsOneWidget);
    expect(find.text('Import data (CSV)'), findsOneWidget);
  });

  testWidgets('language can be switched to Hindi', (tester) async {
    final settings = FakeSettingsRepository();
    await tester.pumpWidget(buildApp(settings: settings));
    await tester.pumpAndSettle();

    await goToTab(tester, 'Settings');
    await tester.dragUntilVisible(
      find.text('हिंदी'),
      find.byType(ListView).hitTestable().first,
      const Offset(0, -60),
    );
    await tester.pumpAndSettle();
    await tester.tap(find.text('हिंदी').hitTestable());
    await tester.pumpAndSettle();

    expect(settings.getLanguage(), 'hindi');
    // The whole UI switched: the Habits nav label is now Hindi. ('सेटिंग्स'
    // matches both the app bar and the nav label, so assert on a unique
    // string instead.)
    expect(find.text('आदतें'), findsOneWidget);
  });
}
