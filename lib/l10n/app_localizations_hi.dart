// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Hindi (`hi`).
class AppLocalizationsHi extends AppLocalizations {
  AppLocalizationsHi([String locale = 'hi']) : super(locale);

  @override
  String get navHabits => 'आदतें';

  @override
  String get navGoals => 'लक्ष्य';

  @override
  String get navStats => 'आँकड़े';

  @override
  String get navTags => 'टैग';

  @override
  String get navSettings => 'सेटिंग्स';

  @override
  String get habitsTitle => 'आदतें';

  @override
  String get addHabit => 'आदत जोड़ें';

  @override
  String get editHabit => 'आदत संपादित करें';

  @override
  String get searchHabitsOrTags => 'आदतें या टैग खोजें';

  @override
  String get clearSearch => 'खोज साफ़ करें';

  @override
  String get couldNotLoadHabits => 'आदतें लोड नहीं हो सकीं';

  @override
  String get noHabitsYet => 'अभी कोई आदत नहीं';

  @override
  String get noHabitsMessage => 'अपनी पहली आदत बनाने के लिए + दबाएँ।';

  @override
  String get noMatches => 'कोई मेल नहीं मिला';

  @override
  String get noMatchesMessage => 'कोई दूसरा शब्द आज़माएँ।';

  @override
  String get deleteHabitQ => 'आदत हटाएँ?';

  @override
  String deleteHabitBody(String name) {
    return '\"$name\" और इसका इतिहास हट जाएगा।';
  }

  @override
  String get cancel => 'रद्द करें';

  @override
  String get delete => 'हटाएँ';

  @override
  String get save => 'सेव करें';

  @override
  String get saving => 'सेव हो रहा है…';

  @override
  String get completed => 'पूर्ण';

  @override
  String get notCompleted => 'असंपूर्ण';

  @override
  String get markComplete => 'पूर्ण चिह्नित करें';

  @override
  String get markIncomplete => 'असंपूर्ण चिह्नित करें';

  @override
  String get currentStreak => 'वर्तमान स्ट्रीक';

  @override
  String get habitOptions => 'आदत विकल्प';

  @override
  String get edit => 'संपादित करें';

  @override
  String get backfillDays => 'दिन भरें';

  @override
  String backfillTitle(String name) {
    return '\"$name\" के दिन भरें';
  }

  @override
  String get backfillHint =>
      'जिन दिन आपने आदत पूरी की उन्हें टैप करें। पुरानी प्रविष्टियाँ जैसी की वैसी रहेंगी।';

  @override
  String get today => 'आज';

  @override
  String get name => 'नाम';

  @override
  String get nameHint => 'जैसे 20 मिनट पढ़ाई करें';

  @override
  String get nameRequired => 'नाम आवश्यक है';

  @override
  String get nameTooLong => 'इसे 80 वर्णों से कम रखें';

  @override
  String get scheduledTime => 'निर्धारित समय';

  @override
  String get noTag => 'कोई टैग नहीं';

  @override
  String get tag => 'टैग';

  @override
  String get couldNotSaveHabit => 'आदत सेव नहीं हो सकी';

  @override
  String get goalsTitle => 'लक्ष्य';

  @override
  String get addGoal => 'लक्ष्य जोड़ें';

  @override
  String get editGoal => 'लक्ष्य संपादित करें';

  @override
  String get couldNotLoadGoals => 'लक्ष्य लोड नहीं हो सके';

  @override
  String get noGoalsYet => 'अभी कोई लक्ष्य नहीं';

  @override
  String get noGoalsMessage =>
      'लक्ष्य बड़ी महत्वाकांक्षाओं को रोज़ की दिनचर्या में बदलते हैं। शुरू करने के लिए + दबाएँ।';

  @override
  String get deleteGoalQ => 'लक्ष्य हटाएँ?';

  @override
  String deleteGoalBody(String title) {
    return '\"$title\" और इसकी प्रगति हट जाएगी।';
  }

  @override
  String get goalComplete => 'लक्ष्य पूर्ण';

  @override
  String get undoADay => 'एक दिन वापस लें';

  @override
  String get markADayComplete => 'एक दिन पूर्ण चिह्नित करें';

  @override
  String get goalOptions => 'लक्ष्य विकल्प';

  @override
  String goalProgress(
      int completed, int target, String percent, int remaining) {
    return '$completed/$target दिन  •  $percent%  •  $remaining बाकी';
  }

  @override
  String goalProgressDone(int completed, int target, String percent) {
    return '$completed/$target दिन  •  $percent%';
  }

  @override
  String get title => 'शीर्षक';

  @override
  String get titleHint => 'जैसे उपन्यास लिखें';

  @override
  String get titleRequired => 'शीर्षक आवश्यक है';

  @override
  String get titleTooLong => 'इसे 120 वर्णों से कम रखें';

  @override
  String get targetDays => 'लक्ष्य दिन';

  @override
  String get targetDaysHelper => 'इस लक्ष्य में कितने दिन लगेंगे?';

  @override
  String get wholeNumber => 'पूर्णांक दर्ज करें';

  @override
  String get minOneDay => 'कम से कम 1 होना चाहिए';

  @override
  String get maxTenYears => 'इसे 10 वर्षों से कम रखें';

  @override
  String get startDate => 'प्रारंभ तिथि';

  @override
  String get couldNotSaveGoal => 'लक्ष्य सेव नहीं हो सका';

  @override
  String get statisticsTitle => 'आँकड़े';

  @override
  String get couldNotLoadStatistics => 'आँकड़े लोड नहीं हो सके';

  @override
  String get nothingToChartYet => 'अभी दिखाने के लिए कुछ नहीं';

  @override
  String get nothingToChartMessage =>
      'आँकड़े देखने के लिए एक आदत जोड़ें और उसे पूर्ण करें।';

  @override
  String get statHabits => 'आदतें';

  @override
  String get statDoneToday => 'आज पूर्ण';

  @override
  String get statBestStreak => 'सर्वश्रेष्ठ स्ट्रीक';

  @override
  String get statThisWeek => 'इस सप्ताह';

  @override
  String get completionsThisWeek => 'इस सप्ताह की पूर्णतियाँ';

  @override
  String get completionsLast30Days => 'पिछले 30 दिनों की पूर्णतियाँ';

  @override
  String get completionsLast12Months => 'पिछले 12 महीनों की पूर्णतियाँ';

  @override
  String get rangeWeek => 'सप्ताह';

  @override
  String get rangeMonth => 'महीना';

  @override
  String get rangeYear => 'वर्ष';

  @override
  String get tagsTitle => 'टैग';

  @override
  String get addTag => 'टैग जोड़ें';

  @override
  String get renameTag => 'टैग का नाम बदलें';

  @override
  String get tagName => 'टैग नाम';

  @override
  String get add => 'जोड़ें';

  @override
  String get rename => 'नाम बदलें';

  @override
  String get couldNotAddTag => 'टैग जोड़ा नहीं जा सका';

  @override
  String get couldNotRenameTag => 'टैग का नाम नहीं बदला जा सका';

  @override
  String get couldNotLoadTags => 'टैग लोड नहीं हो सके';

  @override
  String get noTagsYet => 'अभी कोई टैग नहीं';

  @override
  String get noTagsMessage =>
      'टैग आपकी आदतों को विषय, स्थान या ऊर्जा के अनुसार समूहित करते हैं।';

  @override
  String get tagRequired => 'टैग नाम आवश्यक है।';

  @override
  String get tagDuplicate => 'इस नाम से एक टैग पहले से मौजूद है।';

  @override
  String get deleteTagQ => 'टैग हटाएँ?';

  @override
  String tagUsedByN(String name, int count) {
    return '\"$name\" $count आदत(ओं) में उपयोग में है। इसे उनसे भी हटा दिया जाएगा।';
  }

  @override
  String tagWillBeRemoved(String name) {
    return '\"$name\" हटा दिया जाएगा।';
  }

  @override
  String habitCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count आदतें',
      one: '1 आदत',
    );
    return '$_temp0';
  }

  @override
  String get tagOptions => 'टैग विकल्प';

  @override
  String get settingsTitle => 'सेटिंग्स';

  @override
  String get appearance => 'दिखावट';

  @override
  String get themeSystem => 'सिस्टम';

  @override
  String get themeLight => 'हल्का';

  @override
  String get themeDark => 'गहरा';

  @override
  String get language => 'भाषा';

  @override
  String get languageAuto => 'ऑटो';

  @override
  String get languageEnglish => 'English';

  @override
  String get languageHindi => 'हिंदी';

  @override
  String get reminders => 'रिमाइंडर';

  @override
  String get dailyReminders => 'दैनिक रिमाइंडर';

  @override
  String get dailyRemindersSubtitle =>
      'प्रत्येक आदत के निर्धारित समय पर सूचित करें';

  @override
  String get data => 'डेटा';

  @override
  String get exportData => 'डेटा निर्यात करें (CSV)';

  @override
  String get exportDataSubtitle =>
      'अपनी आदतों और लक्ष्यों को CSV फ़ाइल के रूप में साझा करें';

  @override
  String get importData => 'डेटा आयात करें (CSV)';

  @override
  String get importDataSubtitle =>
      'बैकअप फ़ाइल से आदतें और लक्ष्य पुनर्स्थापित करें';

  @override
  String get couldNotExport => 'डेटा निर्यात नहीं हो सका';

  @override
  String get couldNotImport => 'उस फ़ाइल को आयात नहीं किया जा सका';

  @override
  String importSummary(int habits, int goals, int skipped) {
    return '$habits आदत(ें) और $goals लक्ष्य आयात किए गए; $skipped पहले से मौजूद थे।';
  }

  @override
  String get about => 'ऐप के बारे में';

  @override
  String appVersion(String version) {
    return 'संस्करण $version';
  }

  @override
  String get appTagline =>
      'एक ऑफ़लाइन-प्रथम आदत ट्रैकर। आपका डेटा इसी डिवाइस पर रहता है।';
}
