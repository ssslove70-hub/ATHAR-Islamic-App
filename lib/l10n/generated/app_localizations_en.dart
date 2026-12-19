// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for English (`en`).
class AppLocalizationsEn extends AppLocalizations {
  AppLocalizationsEn([String locale = 'en']) : super(locale);

  @override
  String get appTitle => 'ATHAR';

  @override
  String get appTagline => 'Your companion in Quran, knowledge and worship';

  @override
  String get navHome => 'Home';

  @override
  String get navQuran => 'Quran';

  @override
  String get navMemorization => 'Hifz';

  @override
  String get navSciences => 'Sciences';

  @override
  String get navAssistant => 'Athar Companion';

  @override
  String get greeting => 'Assalamu alaikum';

  @override
  String get clockTitle => 'Clock';

  @override
  String get gregorianDate => 'Gregorian date';

  @override
  String get hijriDate => 'Hijri date';

  @override
  String get hijriSuffix => 'AH';

  @override
  String get gregorianSuffix => 'CE';

  @override
  String get calendarUsed => 'Calendar used: Umm al-Qura';

  @override
  String hijriAdjustment(String days) {
    return 'Hijri adjustment: $days day(s)';
  }

  @override
  String get hijriDisclaimer =>
      'The Hijri date is calculated with the Umm al-Qura calendar and may differ from the official announcement of the month in your country due to differences in moon sighting.';

  @override
  String get hijriOutOfRange =>
      'This date is outside the range of the available Umm al-Qura data.';

  @override
  String get timeZone => 'Time zone';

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
  String get languageArabic => 'العربية';

  @override
  String get languageEnglish => 'English';

  @override
  String get clockAndCalendar => 'Clock and calendar';

  @override
  String get use24Hour => '24-hour clock';

  @override
  String get showSeconds => 'Show seconds';

  @override
  String get fontScale => 'Text size';

  @override
  String get settingsNotPersisted =>
      'Note: settings are not saved after closing the app in this build; local persistence arrives in Phase 3.';

  @override
  String get underDevelopmentTitle => 'Under development';

  @override
  String underDevelopmentBody(String phase) {
    return 'This section is not built yet. It is planned for Phase $phase of the roadmap.';
  }

  @override
  String get plannedTitle => 'Coming to Athar';

  @override
  String plannedPhase(String phase) {
    return 'Phase $phase';
  }

  @override
  String get featurePrayerTimes => 'Prayer times and next prayer';

  @override
  String get featureQibla => 'Qibla compass';

  @override
  String get featureDailyAdhkar => 'Daily adhkar';

  @override
  String get featureQuranWird => 'Quran daily reading';

  @override
  String get featureMemorizationProgress => 'Memorization and review progress';

  @override
  String get featureAssistant => 'Athar Companion — AI assistant';

  @override
  String get openSettings => 'Settings';
}
