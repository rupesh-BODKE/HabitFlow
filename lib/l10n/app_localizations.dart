import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:intl/intl.dart' as intl;

import 'app_localizations_en.dart';
import 'app_localizations_hi.dart';

// ignore_for_file: type=lint

/// Callers can lookup localized strings with an instance of AppLocalizations
/// returned by `AppLocalizations.of(context)`.
///
/// Applications need to include `AppLocalizations.delegate()` in their app's
/// `localizationDelegates` list, and the locales they support in the app's
/// `supportedLocales` list. For example:
///
/// ```dart
/// import 'l10n/app_localizations.dart';
///
/// return MaterialApp(
///   localizationsDelegates: AppLocalizations.localizationsDelegates,
///   supportedLocales: AppLocalizations.supportedLocales,
///   home: MyApplicationHome(),
/// );
/// ```
///
/// ## Update pubspec.yaml
///
/// Please make sure to update your pubspec.yaml to include the following
/// packages:
///
/// ```yaml
/// dependencies:
///   # Internationalization support.
///   flutter_localizations:
///     sdk: flutter
///   intl: any # Use the pinned version from flutter_localizations
///
///   # Rest of dependencies
/// ```
///
/// ## iOS Applications
///
/// iOS applications define key application metadata, including supported
/// locales, in an Info.plist file that is built into the application bundle.
/// To configure the locales supported by your app, you’ll need to edit this
/// file.
///
/// First, open your project’s ios/Runner.xcworkspace Xcode workspace file.
/// Then, in the Project Navigator, open the Info.plist file under the Runner
/// project’s Runner folder.
///
/// Next, select the Information Property List item, select Add Item from the
/// Editor menu, then select Localizations from the pop-up menu.
///
/// Select and expand the newly-created Localizations item then, for each
/// locale your application supports, add a new item and select the locale
/// you wish to add from the pop-up menu in the Value field. This list should
/// be consistent with the languages listed in the AppLocalizations.supportedLocales
/// property.
abstract class AppLocalizations {
  AppLocalizations(String locale)
      : localeName = intl.Intl.canonicalizedLocale(locale.toString());

  final String localeName;

  static AppLocalizations? of(BuildContext context) {
    return Localizations.of<AppLocalizations>(context, AppLocalizations);
  }

  static const LocalizationsDelegate<AppLocalizations> delegate =
      _AppLocalizationsDelegate();

  /// A list of this localizations delegate along with the default localizations
  /// delegates.
  ///
  /// Returns a list of localizations delegates containing this delegate along with
  /// GlobalMaterialLocalizations.delegate, GlobalCupertinoLocalizations.delegate,
  /// and GlobalWidgetsLocalizations.delegate.
  ///
  /// Additional delegates can be added by appending to this list in
  /// MaterialApp. This list does not have to be used at all if a custom list
  /// of delegates is preferred or required.
  static const List<LocalizationsDelegate<dynamic>> localizationsDelegates =
      <LocalizationsDelegate<dynamic>>[
    delegate,
    GlobalMaterialLocalizations.delegate,
    GlobalCupertinoLocalizations.delegate,
    GlobalWidgetsLocalizations.delegate,
  ];

  /// A list of this localizations delegate's supported locales.
  static const List<Locale> supportedLocales = <Locale>[
    Locale('en'),
    Locale('hi')
  ];

  /// No description provided for @navHabits.
  ///
  /// In en, this message translates to:
  /// **'Habits'**
  String get navHabits;

  /// No description provided for @navGoals.
  ///
  /// In en, this message translates to:
  /// **'Goals'**
  String get navGoals;

  /// No description provided for @navStats.
  ///
  /// In en, this message translates to:
  /// **'Stats'**
  String get navStats;

  /// No description provided for @navTags.
  ///
  /// In en, this message translates to:
  /// **'Tags'**
  String get navTags;

  /// No description provided for @navSettings.
  ///
  /// In en, this message translates to:
  /// **'Settings'**
  String get navSettings;

  /// No description provided for @habitsTitle.
  ///
  /// In en, this message translates to:
  /// **'Habits'**
  String get habitsTitle;

  /// No description provided for @addHabit.
  ///
  /// In en, this message translates to:
  /// **'Add habit'**
  String get addHabit;

  /// No description provided for @editHabit.
  ///
  /// In en, this message translates to:
  /// **'Edit habit'**
  String get editHabit;

  /// No description provided for @searchHabitsOrTags.
  ///
  /// In en, this message translates to:
  /// **'Search habits or tags'**
  String get searchHabitsOrTags;

  /// No description provided for @clearSearch.
  ///
  /// In en, this message translates to:
  /// **'Clear search'**
  String get clearSearch;

  /// No description provided for @couldNotLoadHabits.
  ///
  /// In en, this message translates to:
  /// **'Could not load habits'**
  String get couldNotLoadHabits;

  /// No description provided for @noHabitsYet.
  ///
  /// In en, this message translates to:
  /// **'No habits yet'**
  String get noHabitsYet;

  /// No description provided for @noHabitsMessage.
  ///
  /// In en, this message translates to:
  /// **'Tap + to create your first habit.'**
  String get noHabitsMessage;

  /// No description provided for @noMatches.
  ///
  /// In en, this message translates to:
  /// **'No matches'**
  String get noMatches;

  /// No description provided for @noMatchesMessage.
  ///
  /// In en, this message translates to:
  /// **'Try a different search term.'**
  String get noMatchesMessage;

  /// No description provided for @deleteHabitQ.
  ///
  /// In en, this message translates to:
  /// **'Delete habit?'**
  String get deleteHabitQ;

  /// No description provided for @deleteHabitBody.
  ///
  /// In en, this message translates to:
  /// **'\"{name}\" and its history will be removed.'**
  String deleteHabitBody(String name);

  /// No description provided for @cancel.
  ///
  /// In en, this message translates to:
  /// **'Cancel'**
  String get cancel;

  /// No description provided for @delete.
  ///
  /// In en, this message translates to:
  /// **'Delete'**
  String get delete;

  /// No description provided for @save.
  ///
  /// In en, this message translates to:
  /// **'Save'**
  String get save;

  /// No description provided for @saving.
  ///
  /// In en, this message translates to:
  /// **'Saving…'**
  String get saving;

  /// No description provided for @completed.
  ///
  /// In en, this message translates to:
  /// **'Completed'**
  String get completed;

  /// No description provided for @notCompleted.
  ///
  /// In en, this message translates to:
  /// **'Not completed'**
  String get notCompleted;

  /// No description provided for @markComplete.
  ///
  /// In en, this message translates to:
  /// **'Mark complete'**
  String get markComplete;

  /// No description provided for @markIncomplete.
  ///
  /// In en, this message translates to:
  /// **'Mark incomplete'**
  String get markIncomplete;

  /// No description provided for @currentStreak.
  ///
  /// In en, this message translates to:
  /// **'Current streak'**
  String get currentStreak;

  /// No description provided for @habitOptions.
  ///
  /// In en, this message translates to:
  /// **'Habit options'**
  String get habitOptions;

  /// No description provided for @edit.
  ///
  /// In en, this message translates to:
  /// **'Edit'**
  String get edit;

  /// No description provided for @backfillDays.
  ///
  /// In en, this message translates to:
  /// **'Backfill days'**
  String get backfillDays;

  /// No description provided for @backfillTitle.
  ///
  /// In en, this message translates to:
  /// **'Backfill \"{name}\"'**
  String backfillTitle(String name);

  /// No description provided for @backfillHint.
  ///
  /// In en, this message translates to:
  /// **'Tap the days you completed. Older completions stay untouched.'**
  String get backfillHint;

  /// No description provided for @today.
  ///
  /// In en, this message translates to:
  /// **'Today'**
  String get today;

  /// No description provided for @name.
  ///
  /// In en, this message translates to:
  /// **'Name'**
  String get name;

  /// No description provided for @nameHint.
  ///
  /// In en, this message translates to:
  /// **'e.g. Read for 20 minutes'**
  String get nameHint;

  /// No description provided for @nameRequired.
  ///
  /// In en, this message translates to:
  /// **'Name is required'**
  String get nameRequired;

  /// No description provided for @nameTooLong.
  ///
  /// In en, this message translates to:
  /// **'Keep it under 80 characters'**
  String get nameTooLong;

  /// No description provided for @scheduledTime.
  ///
  /// In en, this message translates to:
  /// **'Scheduled time'**
  String get scheduledTime;

  /// No description provided for @noTag.
  ///
  /// In en, this message translates to:
  /// **'No tag'**
  String get noTag;

  /// No description provided for @tag.
  ///
  /// In en, this message translates to:
  /// **'Tag'**
  String get tag;

  /// No description provided for @couldNotSaveHabit.
  ///
  /// In en, this message translates to:
  /// **'Could not save the habit'**
  String get couldNotSaveHabit;

  /// No description provided for @goalsTitle.
  ///
  /// In en, this message translates to:
  /// **'Goals'**
  String get goalsTitle;

  /// No description provided for @addGoal.
  ///
  /// In en, this message translates to:
  /// **'Add goal'**
  String get addGoal;

  /// No description provided for @editGoal.
  ///
  /// In en, this message translates to:
  /// **'Edit goal'**
  String get editGoal;

  /// No description provided for @couldNotLoadGoals.
  ///
  /// In en, this message translates to:
  /// **'Could not load goals'**
  String get couldNotLoadGoals;

  /// No description provided for @noGoalsYet.
  ///
  /// In en, this message translates to:
  /// **'No goals yet'**
  String get noGoalsYet;

  /// No description provided for @noGoalsMessage.
  ///
  /// In en, this message translates to:
  /// **'Goals break big ambitions into a daily rhythm. Tap + to start.'**
  String get noGoalsMessage;

  /// No description provided for @deleteGoalQ.
  ///
  /// In en, this message translates to:
  /// **'Delete goal?'**
  String get deleteGoalQ;

  /// No description provided for @deleteGoalBody.
  ///
  /// In en, this message translates to:
  /// **'\"{title}\" and its progress will be removed.'**
  String deleteGoalBody(String title);

  /// No description provided for @goalComplete.
  ///
  /// In en, this message translates to:
  /// **'Goal complete'**
  String get goalComplete;

  /// No description provided for @undoADay.
  ///
  /// In en, this message translates to:
  /// **'Undo a day'**
  String get undoADay;

  /// No description provided for @markADayComplete.
  ///
  /// In en, this message translates to:
  /// **'Mark a day complete'**
  String get markADayComplete;

  /// No description provided for @goalOptions.
  ///
  /// In en, this message translates to:
  /// **'Goal options'**
  String get goalOptions;

  /// No description provided for @goalProgress.
  ///
  /// In en, this message translates to:
  /// **'{completed}/{target} days  •  {percent}%  •  {remaining} to go'**
  String goalProgress(int completed, int target, String percent, int remaining);

  /// No description provided for @goalProgressDone.
  ///
  /// In en, this message translates to:
  /// **'{completed}/{target} days  •  {percent}%'**
  String goalProgressDone(int completed, int target, String percent);

  /// No description provided for @title.
  ///
  /// In en, this message translates to:
  /// **'Title'**
  String get title;

  /// No description provided for @titleHint.
  ///
  /// In en, this message translates to:
  /// **'e.g. Write a novel'**
  String get titleHint;

  /// No description provided for @titleRequired.
  ///
  /// In en, this message translates to:
  /// **'Title is required'**
  String get titleRequired;

  /// No description provided for @titleTooLong.
  ///
  /// In en, this message translates to:
  /// **'Keep it under 120 characters'**
  String get titleTooLong;

  /// No description provided for @targetDays.
  ///
  /// In en, this message translates to:
  /// **'Target days'**
  String get targetDays;

  /// No description provided for @targetDaysHelper.
  ///
  /// In en, this message translates to:
  /// **'How many days does this goal take?'**
  String get targetDaysHelper;

  /// No description provided for @wholeNumber.
  ///
  /// In en, this message translates to:
  /// **'Enter a whole number'**
  String get wholeNumber;

  /// No description provided for @minOneDay.
  ///
  /// In en, this message translates to:
  /// **'Must be at least 1'**
  String get minOneDay;

  /// No description provided for @maxTenYears.
  ///
  /// In en, this message translates to:
  /// **'Keep it under 10 years'**
  String get maxTenYears;

  /// No description provided for @startDate.
  ///
  /// In en, this message translates to:
  /// **'Start date'**
  String get startDate;

  /// No description provided for @couldNotSaveGoal.
  ///
  /// In en, this message translates to:
  /// **'Could not save the goal'**
  String get couldNotSaveGoal;

  /// No description provided for @statisticsTitle.
  ///
  /// In en, this message translates to:
  /// **'Statistics'**
  String get statisticsTitle;

  /// No description provided for @couldNotLoadStatistics.
  ///
  /// In en, this message translates to:
  /// **'Could not load statistics'**
  String get couldNotLoadStatistics;

  /// No description provided for @nothingToChartYet.
  ///
  /// In en, this message translates to:
  /// **'Nothing to chart yet'**
  String get nothingToChartYet;

  /// No description provided for @nothingToChartMessage.
  ///
  /// In en, this message translates to:
  /// **'Add a habit and complete it to see your statistics here.'**
  String get nothingToChartMessage;

  /// No description provided for @statHabits.
  ///
  /// In en, this message translates to:
  /// **'Habits'**
  String get statHabits;

  /// No description provided for @statDoneToday.
  ///
  /// In en, this message translates to:
  /// **'Done today'**
  String get statDoneToday;

  /// No description provided for @statBestStreak.
  ///
  /// In en, this message translates to:
  /// **'Best streak'**
  String get statBestStreak;

  /// No description provided for @statThisWeek.
  ///
  /// In en, this message translates to:
  /// **'This week'**
  String get statThisWeek;

  /// No description provided for @completionsThisWeek.
  ///
  /// In en, this message translates to:
  /// **'Completions this week'**
  String get completionsThisWeek;

  /// No description provided for @completionsLast30Days.
  ///
  /// In en, this message translates to:
  /// **'Completions last 30 days'**
  String get completionsLast30Days;

  /// No description provided for @completionsLast12Months.
  ///
  /// In en, this message translates to:
  /// **'Completions last 12 months'**
  String get completionsLast12Months;

  /// No description provided for @rangeWeek.
  ///
  /// In en, this message translates to:
  /// **'Week'**
  String get rangeWeek;

  /// No description provided for @rangeMonth.
  ///
  /// In en, this message translates to:
  /// **'Month'**
  String get rangeMonth;

  /// No description provided for @rangeYear.
  ///
  /// In en, this message translates to:
  /// **'Year'**
  String get rangeYear;

  /// No description provided for @tagsTitle.
  ///
  /// In en, this message translates to:
  /// **'Tags'**
  String get tagsTitle;

  /// No description provided for @addTag.
  ///
  /// In en, this message translates to:
  /// **'Add tag'**
  String get addTag;

  /// No description provided for @renameTag.
  ///
  /// In en, this message translates to:
  /// **'Rename tag'**
  String get renameTag;

  /// No description provided for @tagName.
  ///
  /// In en, this message translates to:
  /// **'Tag name'**
  String get tagName;

  /// No description provided for @add.
  ///
  /// In en, this message translates to:
  /// **'Add'**
  String get add;

  /// No description provided for @rename.
  ///
  /// In en, this message translates to:
  /// **'Rename'**
  String get rename;

  /// No description provided for @couldNotAddTag.
  ///
  /// In en, this message translates to:
  /// **'Could not add the tag'**
  String get couldNotAddTag;

  /// No description provided for @couldNotRenameTag.
  ///
  /// In en, this message translates to:
  /// **'Could not rename the tag'**
  String get couldNotRenameTag;

  /// No description provided for @couldNotLoadTags.
  ///
  /// In en, this message translates to:
  /// **'Could not load tags'**
  String get couldNotLoadTags;

  /// No description provided for @noTagsYet.
  ///
  /// In en, this message translates to:
  /// **'No tags yet'**
  String get noTagsYet;

  /// No description provided for @noTagsMessage.
  ///
  /// In en, this message translates to:
  /// **'Tags group your habits by theme, place or energy.'**
  String get noTagsMessage;

  /// No description provided for @tagRequired.
  ///
  /// In en, this message translates to:
  /// **'Tag name is required.'**
  String get tagRequired;

  /// No description provided for @tagDuplicate.
  ///
  /// In en, this message translates to:
  /// **'A tag with this name already exists.'**
  String get tagDuplicate;

  /// No description provided for @deleteTagQ.
  ///
  /// In en, this message translates to:
  /// **'Delete tag?'**
  String get deleteTagQ;

  /// No description provided for @tagUsedByN.
  ///
  /// In en, this message translates to:
  /// **'\"{name}\" is used by {count} habit(s). It will be removed from them too.'**
  String tagUsedByN(String name, int count);

  /// No description provided for @tagWillBeRemoved.
  ///
  /// In en, this message translates to:
  /// **'\"{name}\" will be removed.'**
  String tagWillBeRemoved(String name);

  /// No description provided for @habitCount.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 habit} other{{count} habits}}'**
  String habitCount(int count);

  /// No description provided for @tagOptions.
  ///
  /// In en, this message translates to:
  /// **'Tag options'**
  String get tagOptions;

  /// No description provided for @settingsTitle.
  ///
  /// In en, this message translates to:
  /// **'Settings'**
  String get settingsTitle;

  /// No description provided for @appearance.
  ///
  /// In en, this message translates to:
  /// **'Appearance'**
  String get appearance;

  /// No description provided for @themeSystem.
  ///
  /// In en, this message translates to:
  /// **'System'**
  String get themeSystem;

  /// No description provided for @themeLight.
  ///
  /// In en, this message translates to:
  /// **'Light'**
  String get themeLight;

  /// No description provided for @themeDark.
  ///
  /// In en, this message translates to:
  /// **'Dark'**
  String get themeDark;

  /// No description provided for @language.
  ///
  /// In en, this message translates to:
  /// **'Language'**
  String get language;

  /// No description provided for @languageAuto.
  ///
  /// In en, this message translates to:
  /// **'Auto'**
  String get languageAuto;

  /// No description provided for @languageEnglish.
  ///
  /// In en, this message translates to:
  /// **'English'**
  String get languageEnglish;

  /// No description provided for @languageHindi.
  ///
  /// In en, this message translates to:
  /// **'हिंदी'**
  String get languageHindi;

  /// No description provided for @reminders.
  ///
  /// In en, this message translates to:
  /// **'Reminders'**
  String get reminders;

  /// No description provided for @dailyReminders.
  ///
  /// In en, this message translates to:
  /// **'Daily reminders'**
  String get dailyReminders;

  /// No description provided for @dailyRemindersSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Notify me at each habit\'s scheduled time'**
  String get dailyRemindersSubtitle;

  /// No description provided for @data.
  ///
  /// In en, this message translates to:
  /// **'Data'**
  String get data;

  /// No description provided for @exportData.
  ///
  /// In en, this message translates to:
  /// **'Export data (CSV)'**
  String get exportData;

  /// No description provided for @exportDataSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Share your habits and goals as a CSV file'**
  String get exportDataSubtitle;

  /// No description provided for @importData.
  ///
  /// In en, this message translates to:
  /// **'Import data (CSV)'**
  String get importData;

  /// No description provided for @importDataSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Restore habits and goals from a backup file'**
  String get importDataSubtitle;

  /// No description provided for @couldNotExport.
  ///
  /// In en, this message translates to:
  /// **'Could not export data'**
  String get couldNotExport;

  /// No description provided for @couldNotImport.
  ///
  /// In en, this message translates to:
  /// **'Could not import that file'**
  String get couldNotImport;

  /// No description provided for @importSummary.
  ///
  /// In en, this message translates to:
  /// **'Imported {habits} habit(s) and {goals} goal(s); skipped {skipped} that already existed.'**
  String importSummary(int habits, int goals, int skipped);

  /// No description provided for @about.
  ///
  /// In en, this message translates to:
  /// **'About'**
  String get about;

  /// No description provided for @appVersion.
  ///
  /// In en, this message translates to:
  /// **'Version {version}'**
  String appVersion(String version);

  /// No description provided for @appTagline.
  ///
  /// In en, this message translates to:
  /// **'An offline-first habit tracker. Your data stays on this device.'**
  String get appTagline;
}

class _AppLocalizationsDelegate
    extends LocalizationsDelegate<AppLocalizations> {
  const _AppLocalizationsDelegate();

  @override
  Future<AppLocalizations> load(Locale locale) {
    return SynchronousFuture<AppLocalizations>(lookupAppLocalizations(locale));
  }

  @override
  bool isSupported(Locale locale) =>
      <String>['en', 'hi'].contains(locale.languageCode);

  @override
  bool shouldReload(_AppLocalizationsDelegate old) => false;
}

AppLocalizations lookupAppLocalizations(Locale locale) {
  // Lookup logic when only language code is specified.
  switch (locale.languageCode) {
    case 'en':
      return AppLocalizationsEn();
    case 'hi':
      return AppLocalizationsHi();
  }

  throw FlutterError(
      'AppLocalizations.delegate failed to load unsupported locale "$locale". This is likely '
      'an issue with the localizations generation tool. Please file an issue '
      'on GitHub with a reproducible sample app and the gen-l10n configuration '
      'that was used.');
}
