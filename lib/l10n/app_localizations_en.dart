// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for English (`en`).
class AppLocalizationsEn extends AppLocalizations {
  AppLocalizationsEn([String locale = 'en']) : super(locale);

  @override
  String get navHabits => 'Habits';

  @override
  String get navGoals => 'Goals';

  @override
  String get navStats => 'Stats';

  @override
  String get navTags => 'Tags';

  @override
  String get navSettings => 'Settings';

  @override
  String get habitsTitle => 'Habits';

  @override
  String get addHabit => 'Add habit';

  @override
  String get editHabit => 'Edit habit';

  @override
  String get searchHabitsOrTags => 'Search habits or tags';

  @override
  String get clearSearch => 'Clear search';

  @override
  String get couldNotLoadHabits => 'Could not load habits';

  @override
  String get noHabitsYet => 'No habits yet';

  @override
  String get noHabitsMessage => 'Tap + to create your first habit.';

  @override
  String get noMatches => 'No matches';

  @override
  String get noMatchesMessage => 'Try a different search term.';

  @override
  String get deleteHabitQ => 'Delete habit?';

  @override
  String deleteHabitBody(String name) {
    return '\"$name\" and its history will be removed.';
  }

  @override
  String get cancel => 'Cancel';

  @override
  String get delete => 'Delete';

  @override
  String get save => 'Save';

  @override
  String get saving => 'Saving…';

  @override
  String get completed => 'Completed';

  @override
  String get notCompleted => 'Not completed';

  @override
  String get markComplete => 'Mark complete';

  @override
  String get markIncomplete => 'Mark incomplete';

  @override
  String get currentStreak => 'Current streak';

  @override
  String get habitOptions => 'Habit options';

  @override
  String get edit => 'Edit';

  @override
  String get backfillDays => 'Backfill days';

  @override
  String backfillTitle(String name) {
    return 'Backfill \"$name\"';
  }

  @override
  String get backfillHint =>
      'Tap the days you completed. Older completions stay untouched.';

  @override
  String get today => 'Today';

  @override
  String get name => 'Name';

  @override
  String get nameHint => 'e.g. Read for 20 minutes';

  @override
  String get nameRequired => 'Name is required';

  @override
  String get nameTooLong => 'Keep it under 80 characters';

  @override
  String get scheduledTime => 'Scheduled time';

  @override
  String get noTag => 'No tag';

  @override
  String get tag => 'Tag';

  @override
  String get couldNotSaveHabit => 'Could not save the habit';

  @override
  String get goalsTitle => 'Goals';

  @override
  String get addGoal => 'Add goal';

  @override
  String get editGoal => 'Edit goal';

  @override
  String get couldNotLoadGoals => 'Could not load goals';

  @override
  String get noGoalsYet => 'No goals yet';

  @override
  String get noGoalsMessage =>
      'Goals break big ambitions into a daily rhythm. Tap + to start.';

  @override
  String get deleteGoalQ => 'Delete goal?';

  @override
  String deleteGoalBody(String title) {
    return '\"$title\" and its progress will be removed.';
  }

  @override
  String get goalComplete => 'Goal complete';

  @override
  String get undoADay => 'Undo a day';

  @override
  String get markADayComplete => 'Mark a day complete';

  @override
  String get goalOptions => 'Goal options';

  @override
  String goalProgress(
      int completed, int target, String percent, int remaining) {
    return '$completed/$target days  •  $percent%  •  $remaining to go';
  }

  @override
  String goalProgressDone(int completed, int target, String percent) {
    return '$completed/$target days  •  $percent%';
  }

  @override
  String get title => 'Title';

  @override
  String get titleHint => 'e.g. Write a novel';

  @override
  String get titleRequired => 'Title is required';

  @override
  String get titleTooLong => 'Keep it under 120 characters';

  @override
  String get targetDays => 'Target days';

  @override
  String get targetDaysHelper => 'How many days does this goal take?';

  @override
  String get wholeNumber => 'Enter a whole number';

  @override
  String get minOneDay => 'Must be at least 1';

  @override
  String get maxTenYears => 'Keep it under 10 years';

  @override
  String get startDate => 'Start date';

  @override
  String get couldNotSaveGoal => 'Could not save the goal';

  @override
  String get statisticsTitle => 'Statistics';

  @override
  String get couldNotLoadStatistics => 'Could not load statistics';

  @override
  String get nothingToChartYet => 'Nothing to chart yet';

  @override
  String get nothingToChartMessage =>
      'Add a habit and complete it to see your statistics here.';

  @override
  String get statHabits => 'Habits';

  @override
  String get statDoneToday => 'Done today';

  @override
  String get statBestStreak => 'Best streak';

  @override
  String get statThisWeek => 'This week';

  @override
  String get completionsThisWeek => 'Completions this week';

  @override
  String get completionsLast30Days => 'Completions last 30 days';

  @override
  String get completionsLast12Months => 'Completions last 12 months';

  @override
  String get rangeWeek => 'Week';

  @override
  String get rangeMonth => 'Month';

  @override
  String get rangeYear => 'Year';

  @override
  String get tagsTitle => 'Tags';

  @override
  String get addTag => 'Add tag';

  @override
  String get renameTag => 'Rename tag';

  @override
  String get tagName => 'Tag name';

  @override
  String get add => 'Add';

  @override
  String get rename => 'Rename';

  @override
  String get couldNotAddTag => 'Could not add the tag';

  @override
  String get couldNotRenameTag => 'Could not rename the tag';

  @override
  String get couldNotLoadTags => 'Could not load tags';

  @override
  String get noTagsYet => 'No tags yet';

  @override
  String get noTagsMessage =>
      'Tags group your habits by theme, place or energy.';

  @override
  String get tagRequired => 'Tag name is required.';

  @override
  String get tagDuplicate => 'A tag with this name already exists.';

  @override
  String get deleteTagQ => 'Delete tag?';

  @override
  String tagUsedByN(String name, int count) {
    return '\"$name\" is used by $count habit(s). It will be removed from them too.';
  }

  @override
  String tagWillBeRemoved(String name) {
    return '\"$name\" will be removed.';
  }

  @override
  String habitCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count habits',
      one: '1 habit',
    );
    return '$_temp0';
  }

  @override
  String get tagOptions => 'Tag options';

  @override
  String get settingsTitle => 'Settings';

  @override
  String get appearance => 'Appearance';

  @override
  String get themeSystem => 'System';

  @override
  String get themeLight => 'Light';

  @override
  String get themeDark => 'Dark';

  @override
  String get language => 'Language';

  @override
  String get languageAuto => 'Auto';

  @override
  String get languageEnglish => 'English';

  @override
  String get languageHindi => 'हिंदी';

  @override
  String get reminders => 'Reminders';

  @override
  String get dailyReminders => 'Daily reminders';

  @override
  String get dailyRemindersSubtitle =>
      'Notify me at each habit\'s scheduled time';

  @override
  String get data => 'Data';

  @override
  String get exportData => 'Export data (CSV)';

  @override
  String get exportDataSubtitle => 'Share your habits and goals as a CSV file';

  @override
  String get importData => 'Import data (CSV)';

  @override
  String get importDataSubtitle =>
      'Restore habits and goals from a backup file';

  @override
  String get couldNotExport => 'Could not export data';

  @override
  String get couldNotImport => 'Could not import that file';

  @override
  String importSummary(int habits, int goals, int skipped) {
    return 'Imported $habits habit(s) and $goals goal(s); skipped $skipped that already existed.';
  }

  @override
  String get about => 'About';

  @override
  String appVersion(String version) {
    return 'Version $version';
  }

  @override
  String get appTagline =>
      'An offline-first habit tracker. Your data stays on this device.';
}
