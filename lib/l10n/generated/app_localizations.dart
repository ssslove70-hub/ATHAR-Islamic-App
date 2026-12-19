import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:material_ui/material_ui.dart' show GlobalMaterialLocalizations;
import 'package:intl/intl.dart' as intl;

import 'app_localizations_ar.dart';
import 'app_localizations_en.dart';

// ignore_for_file: type=lint

/// Callers can lookup localized strings with an instance of AppLocalizations
/// returned by `AppLocalizations.of(context)`.
///
/// Applications need to include `AppLocalizations.delegate()` in their app's
/// `localizationDelegates` list, and the locales they support in the app's
/// `supportedLocales` list. For example:
///
/// ```dart
/// import 'generated/app_localizations.dart';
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

  static AppLocalizations of(BuildContext context) {
    return Localizations.of<AppLocalizations>(context, AppLocalizations)!;
  }

  static const LocalizationsDelegate<AppLocalizations> delegate =
      _AppLocalizationsDelegate();

  /// A list of this localizations delegate along with the default localizations
  /// delegates.
  ///
  /// Returns a list of localizations delegates containing this delegate along with
  /// GlobalMaterialLocalizations.delegates.
  ///
  /// Additional delegates can be added by appending to this list in
  /// MaterialApp. This list does not have to be used at all if a custom list
  /// of delegates is preferred or required.
  static const List<LocalizationsDelegate<dynamic>> localizationsDelegates =
      <LocalizationsDelegate<dynamic>>[
        delegate,
        ...GlobalMaterialLocalizations.delegates,
      ];

  /// A list of this localizations delegate's supported locales.
  static const List<Locale> supportedLocales = <Locale>[
    Locale('ar'),
    Locale('en'),
  ];

  /// No description provided for @appTitle.
  ///
  /// In ar, this message translates to:
  /// **'أَثَر'**
  String get appTitle;

  /// No description provided for @appTagline.
  ///
  /// In ar, this message translates to:
  /// **'رفيقك في القرآن والعلم والعبادة'**
  String get appTagline;

  /// No description provided for @navHome.
  ///
  /// In ar, this message translates to:
  /// **'الرئيسية'**
  String get navHome;

  /// No description provided for @navQuran.
  ///
  /// In ar, this message translates to:
  /// **'القرآن'**
  String get navQuran;

  /// No description provided for @navMemorization.
  ///
  /// In ar, this message translates to:
  /// **'التحفيظ'**
  String get navMemorization;

  /// No description provided for @navSciences.
  ///
  /// In ar, this message translates to:
  /// **'العلوم'**
  String get navSciences;

  /// No description provided for @navAssistant.
  ///
  /// In ar, this message translates to:
  /// **'رفيق أثر'**
  String get navAssistant;

  /// No description provided for @greeting.
  ///
  /// In ar, this message translates to:
  /// **'السلام عليكم'**
  String get greeting;

  /// No description provided for @clockTitle.
  ///
  /// In ar, this message translates to:
  /// **'الساعة'**
  String get clockTitle;

  /// No description provided for @gregorianDate.
  ///
  /// In ar, this message translates to:
  /// **'التاريخ الميلادي'**
  String get gregorianDate;

  /// No description provided for @hijriDate.
  ///
  /// In ar, this message translates to:
  /// **'التاريخ الهجري'**
  String get hijriDate;

  /// No description provided for @hijriSuffix.
  ///
  /// In ar, this message translates to:
  /// **'هـ'**
  String get hijriSuffix;

  /// No description provided for @gregorianSuffix.
  ///
  /// In ar, this message translates to:
  /// **'م'**
  String get gregorianSuffix;

  /// No description provided for @calendarUsed.
  ///
  /// In ar, this message translates to:
  /// **'التقويم المستخدم: أم القرى'**
  String get calendarUsed;

  /// No description provided for @hijriAdjustment.
  ///
  /// In ar, this message translates to:
  /// **'تعديل التاريخ الهجري: {days} يوم'**
  String hijriAdjustment(String days);

  /// No description provided for @hijriDisclaimer.
  ///
  /// In ar, this message translates to:
  /// **'التاريخ الهجري محسوب وفق تقويم أم القرى، وقد يختلف عن الإعلان الرسمي لدخول الشهر في بلدك بسبب اختلاف الرؤية الشرعية.'**
  String get hijriDisclaimer;

  /// No description provided for @hijriOutOfRange.
  ///
  /// In ar, this message translates to:
  /// **'هذا التاريخ خارج نطاق بيانات تقويم أم القرى المتاحة.'**
  String get hijriOutOfRange;

  /// No description provided for @timeZone.
  ///
  /// In ar, this message translates to:
  /// **'المنطقة الزمنية'**
  String get timeZone;

  /// No description provided for @settingsTitle.
  ///
  /// In ar, this message translates to:
  /// **'الإعدادات'**
  String get settingsTitle;

  /// No description provided for @appearance.
  ///
  /// In ar, this message translates to:
  /// **'المظهر'**
  String get appearance;

  /// No description provided for @themeSystem.
  ///
  /// In ar, this message translates to:
  /// **'حسب النظام'**
  String get themeSystem;

  /// No description provided for @themeLight.
  ///
  /// In ar, this message translates to:
  /// **'نهاري'**
  String get themeLight;

  /// No description provided for @themeDark.
  ///
  /// In ar, this message translates to:
  /// **'ليلي'**
  String get themeDark;

  /// No description provided for @language.
  ///
  /// In ar, this message translates to:
  /// **'اللغة'**
  String get language;

  /// No description provided for @languageArabic.
  ///
  /// In ar, this message translates to:
  /// **'العربية'**
  String get languageArabic;

  /// No description provided for @languageEnglish.
  ///
  /// In ar, this message translates to:
  /// **'English'**
  String get languageEnglish;

  /// No description provided for @clockAndCalendar.
  ///
  /// In ar, this message translates to:
  /// **'الساعة والتقويم'**
  String get clockAndCalendar;

  /// No description provided for @use24Hour.
  ///
  /// In ar, this message translates to:
  /// **'نظام 24 ساعة'**
  String get use24Hour;

  /// No description provided for @showSeconds.
  ///
  /// In ar, this message translates to:
  /// **'إظهار الثواني'**
  String get showSeconds;

  /// No description provided for @fontScale.
  ///
  /// In ar, this message translates to:
  /// **'حجم الخط'**
  String get fontScale;

  /// No description provided for @settingsNotPersisted.
  ///
  /// In ar, this message translates to:
  /// **'ملاحظة: الإعدادات لا تُحفظ بعد إغلاق التطبيق في هذه النسخة؛ سيُضاف الحفظ المحلي في المرحلة 3.'**
  String get settingsNotPersisted;

  /// No description provided for @underDevelopmentTitle.
  ///
  /// In ar, this message translates to:
  /// **'قيد التطوير'**
  String get underDevelopmentTitle;

  /// No description provided for @underDevelopmentBody.
  ///
  /// In ar, this message translates to:
  /// **'هذا القسم لم يُبنَ بعد، وهو مخطط له في المرحلة {phase} من خارطة الطريق.'**
  String underDevelopmentBody(String phase);

  /// No description provided for @plannedTitle.
  ///
  /// In ar, this message translates to:
  /// **'قريبًا في أثر'**
  String get plannedTitle;

  /// No description provided for @plannedPhase.
  ///
  /// In ar, this message translates to:
  /// **'المرحلة {phase}'**
  String plannedPhase(String phase);

  /// No description provided for @featurePrayerTimes.
  ///
  /// In ar, this message translates to:
  /// **'مواقيت الصلاة والصلاة القادمة'**
  String get featurePrayerTimes;

  /// No description provided for @featureQibla.
  ///
  /// In ar, this message translates to:
  /// **'بوصلة القبلة'**
  String get featureQibla;

  /// No description provided for @featureDailyAdhkar.
  ///
  /// In ar, this message translates to:
  /// **'أذكار اليوم'**
  String get featureDailyAdhkar;

  /// No description provided for @featureQuranWird.
  ///
  /// In ar, this message translates to:
  /// **'ورد القرآن'**
  String get featureQuranWird;

  /// No description provided for @featureMemorizationProgress.
  ///
  /// In ar, this message translates to:
  /// **'متابعة الحفظ والمراجعة'**
  String get featureMemorizationProgress;

  /// No description provided for @featureAssistant.
  ///
  /// In ar, this message translates to:
  /// **'رفيق أثر — المساعد الذكي'**
  String get featureAssistant;

  /// No description provided for @openSettings.
  ///
  /// In ar, this message translates to:
  /// **'الإعدادات'**
  String get openSettings;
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
      <String>['ar', 'en'].contains(locale.languageCode);

  @override
  bool shouldReload(_AppLocalizationsDelegate old) => false;
}

AppLocalizations lookupAppLocalizations(Locale locale) {
  // Lookup logic when only language code is specified.
  switch (locale.languageCode) {
    case 'ar':
      return AppLocalizationsAr();
    case 'en':
      return AppLocalizationsEn();
  }

  throw FlutterError(
    'AppLocalizations.delegate failed to load unsupported locale "$locale". This is likely '
    'an issue with the localizations generation tool. Please file an issue '
    'on GitHub with a reproducible sample app and the gen-l10n configuration '
    'that was used.',
  );
}
