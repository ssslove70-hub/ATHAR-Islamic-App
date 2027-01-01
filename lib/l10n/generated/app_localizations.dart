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

  /// تسمية قصيرة لتبويب المساعد في الشريط السفلي (تتسع في الهواتف الصغيرة).
  ///
  /// In ar, this message translates to:
  /// **'رفيق أثر'**
  String get navAssistantShort;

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

  /// No description provided for @goodMorning.
  ///
  /// In ar, this message translates to:
  /// **'صباح الخير'**
  String get goodMorning;

  /// No description provided for @goodEvening.
  ///
  /// In ar, this message translates to:
  /// **'مساء الخير'**
  String get goodEvening;

  /// No description provided for @notifications.
  ///
  /// In ar, this message translates to:
  /// **'الإشعارات'**
  String get notifications;

  /// No description provided for @notificationsSoon.
  ///
  /// In ar, this message translates to:
  /// **'تُفعَّل الإشعارات والتنبيهات في المرحلة 9'**
  String get notificationsSoon;

  /// No description provided for @accountSoon.
  ///
  /// In ar, this message translates to:
  /// **'الحساب الشخصي — يُفعَّل مع نظام الحسابات (المرحلة 3)'**
  String get accountSoon;

  /// No description provided for @moreTitle.
  ///
  /// In ar, this message translates to:
  /// **'المزيد'**
  String get moreTitle;

  /// No description provided for @moreSubtitle.
  ///
  /// In ar, this message translates to:
  /// **'كل خدمات أثر في مكان واحد'**
  String get moreSubtitle;

  /// No description provided for @moreWorship.
  ///
  /// In ar, this message translates to:
  /// **'العبادات'**
  String get moreWorship;

  /// No description provided for @moreLearning.
  ///
  /// In ar, this message translates to:
  /// **'التعلم'**
  String get moreLearning;

  /// No description provided for @morePersonal.
  ///
  /// In ar, this message translates to:
  /// **'الشخصي'**
  String get morePersonal;

  /// No description provided for @comingSoon.
  ///
  /// In ar, this message translates to:
  /// **'قريبًا'**
  String get comingSoon;

  /// No description provided for @openCalendar.
  ///
  /// In ar, this message translates to:
  /// **'فتح الساعة والتقويم'**
  String get openCalendar;

  /// No description provided for @prayerCardTitle.
  ///
  /// In ar, this message translates to:
  /// **'مواقيت الصلاة'**
  String get prayerCardTitle;

  /// No description provided for @prayerNext.
  ///
  /// In ar, this message translates to:
  /// **'الصلاة القادمة'**
  String get prayerNext;

  /// No description provided for @prayerCountdown.
  ///
  /// In ar, this message translates to:
  /// **'العد التنازلي'**
  String get prayerCountdown;

  /// No description provided for @prayerNotActive.
  ///
  /// In ar, this message translates to:
  /// **'لم تُعدّ مواقيت الصلاة بعد، فلا تُعرض أي أوقات.'**
  String get prayerNotActive;

  /// No description provided for @prayerFajr.
  ///
  /// In ar, this message translates to:
  /// **'الفجر'**
  String get prayerFajr;

  /// No description provided for @prayerSunrise.
  ///
  /// In ar, this message translates to:
  /// **'الشروق'**
  String get prayerSunrise;

  /// No description provided for @prayerDhuhr.
  ///
  /// In ar, this message translates to:
  /// **'الظهر'**
  String get prayerDhuhr;

  /// No description provided for @prayerAsr.
  ///
  /// In ar, this message translates to:
  /// **'العصر'**
  String get prayerAsr;

  /// No description provided for @prayerMaghrib.
  ///
  /// In ar, this message translates to:
  /// **'المغرب'**
  String get prayerMaghrib;

  /// No description provided for @prayerIsha.
  ///
  /// In ar, this message translates to:
  /// **'العشاء'**
  String get prayerIsha;

  /// No description provided for @prayerTitle.
  ///
  /// In ar, this message translates to:
  /// **'مواقيت الصلاة'**
  String get prayerTitle;

  /// No description provided for @prayerTodayTitle.
  ///
  /// In ar, this message translates to:
  /// **'صلوات اليوم'**
  String get prayerTodayTitle;

  /// No description provided for @prayerCalcMethod.
  ///
  /// In ar, this message translates to:
  /// **'طريقة الحساب'**
  String get prayerCalcMethod;

  /// No description provided for @prayerAsrMethod.
  ///
  /// In ar, this message translates to:
  /// **'حساب العصر'**
  String get prayerAsrMethod;

  /// No description provided for @prayerLocation.
  ///
  /// In ar, this message translates to:
  /// **'الموقع'**
  String get prayerLocation;

  /// No description provided for @notSetYet.
  ///
  /// In ar, this message translates to:
  /// **'لم يُحدَّد بعد'**
  String get notSetYet;

  /// No description provided for @quickAccessTitle.
  ///
  /// In ar, this message translates to:
  /// **'الوصول السريع'**
  String get quickAccessTitle;

  /// No description provided for @qaMushaf.
  ///
  /// In ar, this message translates to:
  /// **'المصحف'**
  String get qaMushaf;

  /// No description provided for @qaHifz.
  ///
  /// In ar, this message translates to:
  /// **'التحفيظ'**
  String get qaHifz;

  /// No description provided for @qaAdhkar.
  ///
  /// In ar, this message translates to:
  /// **'الأذكار'**
  String get qaAdhkar;

  /// No description provided for @qaQibla.
  ///
  /// In ar, this message translates to:
  /// **'القبلة'**
  String get qaQibla;

  /// No description provided for @qaPrayer.
  ///
  /// In ar, this message translates to:
  /// **'الصلاة'**
  String get qaPrayer;

  /// No description provided for @qaSciences.
  ///
  /// In ar, this message translates to:
  /// **'العلوم الشرعية'**
  String get qaSciences;

  /// No description provided for @qaAssistant.
  ///
  /// In ar, this message translates to:
  /// **'رفيق أثر'**
  String get qaAssistant;

  /// No description provided for @journeyTitle.
  ///
  /// In ar, this message translates to:
  /// **'رحلتك مع أثر'**
  String get journeyTitle;

  /// No description provided for @journeySubtitle.
  ///
  /// In ar, this message translates to:
  /// **'برنامج شخصي هادئ يناسب وقتك، دون سباق أو ضغط'**
  String get journeySubtitle;

  /// No description provided for @journeyQuran.
  ///
  /// In ar, this message translates to:
  /// **'رحلة القرآن'**
  String get journeyQuran;

  /// No description provided for @journeyKnowledge.
  ///
  /// In ar, this message translates to:
  /// **'رحلة العلم'**
  String get journeyKnowledge;

  /// No description provided for @journeyWorship.
  ///
  /// In ar, this message translates to:
  /// **'رحلة العبادة'**
  String get journeyWorship;

  /// No description provided for @journeyNotStarted.
  ///
  /// In ar, this message translates to:
  /// **'لم تبدأ بعد'**
  String get journeyNotStarted;

  /// No description provided for @journeyStartNote.
  ///
  /// In ar, this message translates to:
  /// **'تبدأ رحلتك عند تفعيل الحسابات والمتابعة (المرحلتان 3 و5). لا نعرض أي إنجاز قبل وجود بيانات حقيقية.'**
  String get journeyStartNote;

  /// No description provided for @todayTitle.
  ///
  /// In ar, this message translates to:
  /// **'برنامج اليوم'**
  String get todayTitle;

  /// No description provided for @todayEmptyTitle.
  ///
  /// In ar, this message translates to:
  /// **'لا يوجد برنامج بعد'**
  String get todayEmptyTitle;

  /// No description provided for @todayEmptyBody.
  ///
  /// In ar, this message translates to:
  /// **'هنا سيظهر وردك القرآني ومهام الحفظ والأذكار من خططك عند بنائها.'**
  String get todayEmptyBody;

  /// No description provided for @quranSubtitle.
  ///
  /// In ar, this message translates to:
  /// **'المصحف الشريف بالرسم العثماني من مصدر موثق'**
  String get quranSubtitle;

  /// No description provided for @quranSearchHint.
  ///
  /// In ar, this message translates to:
  /// **'ابحث في القرآن الكريم'**
  String get quranSearchHint;

  /// No description provided for @quranStatusMessage.
  ///
  /// In ar, this message translates to:
  /// **'نص المصحف من Tanzil مضمّن ومحقق البصمة (114 سورة، 6236 آية). عرض الآيات ينتظر اعتماد خط عثماني متخصص، ثم التصفح والبحث في المرحلة 4.'**
  String get quranStatusMessage;

  /// No description provided for @quranTabSurahs.
  ///
  /// In ar, this message translates to:
  /// **'السور'**
  String get quranTabSurahs;

  /// No description provided for @quranTabJuz.
  ///
  /// In ar, this message translates to:
  /// **'الأجزاء'**
  String get quranTabJuz;

  /// No description provided for @quranTabHizb.
  ///
  /// In ar, this message translates to:
  /// **'الأحزاب'**
  String get quranTabHizb;

  /// No description provided for @quranTabBookmarks.
  ///
  /// In ar, this message translates to:
  /// **'العلامات'**
  String get quranTabBookmarks;

  /// No description provided for @lastReadTitle.
  ///
  /// In ar, this message translates to:
  /// **'آخر موضع قراءة'**
  String get lastReadTitle;

  /// No description provided for @lastReadEmpty.
  ///
  /// In ar, this message translates to:
  /// **'لم تبدأ القراءة بعد، وسيُحفظ موضعك تلقائيًا.'**
  String get lastReadEmpty;

  /// No description provided for @surahsEmptyTitle.
  ///
  /// In ar, this message translates to:
  /// **'قائمة السور'**
  String get surahsEmptyTitle;

  /// No description provided for @surahsEmptyBody.
  ///
  /// In ar, this message translates to:
  /// **'تُحمَّل أسماء السور وعدد آياتها وتصنيفها المكي والمدني من بيانات Tanzil الموثقة، ولا تُكتب يدويًا.'**
  String get surahsEmptyBody;

  /// No description provided for @juzLabel.
  ///
  /// In ar, this message translates to:
  /// **'الجزء {n}'**
  String juzLabel(int n);

  /// No description provided for @hizbLabel.
  ///
  /// In ar, this message translates to:
  /// **'الحزب {n}'**
  String hizbLabel(int n);

  /// No description provided for @indexPreviewNote.
  ///
  /// In ar, this message translates to:
  /// **'معاينة للفهرس؛ يُفعَّل الانتقال إلى المواضع مع تضمين النص.'**
  String get indexPreviewNote;

  /// No description provided for @bookmarksEmptyTitle.
  ///
  /// In ar, this message translates to:
  /// **'لا توجد علامات'**
  String get bookmarksEmptyTitle;

  /// No description provided for @bookmarksEmptyBody.
  ///
  /// In ar, this message translates to:
  /// **'احفظ الآيات التي تريد الرجوع إليها، وستظهر هنا.'**
  String get bookmarksEmptyBody;

  /// No description provided for @mushafSpaceTitle.
  ///
  /// In ar, this message translates to:
  /// **'المصحف'**
  String get mushafSpaceTitle;

  /// No description provided for @mushafSpaceBody.
  ///
  /// In ar, this message translates to:
  /// **'عرض بالصفحات أو بالآيات، ووضع قراءة ليلي، وتلاوات بعد التنزيل.'**
  String get mushafSpaceBody;

  /// No description provided for @tafsirSpaceTitle.
  ///
  /// In ar, this message translates to:
  /// **'التفسير ومعاني الآيات'**
  String get tafsirSpaceTitle;

  /// No description provided for @tafsirSpaceBody.
  ///
  /// In ar, this message translates to:
  /// **'عند الضغط على أي آية تظهر بطاقة: التفسير، المفردات، التلاوة، أسباب النزول، الأحكام — من مصادر مرخّصة فقط.'**
  String get tafsirSpaceBody;

  /// No description provided for @hifzSubtitle.
  ///
  /// In ar, this message translates to:
  /// **'احفظ وراجع بخطة تناسبك، مع تسميع ومتابعة'**
  String get hifzSubtitle;

  /// No description provided for @hifzStatusMessage.
  ///
  /// In ar, this message translates to:
  /// **'أدوات التحفيظ والتسميع قيد البناء في المرحلة 5.'**
  String get hifzStatusMessage;

  /// No description provided for @hifzProgressTitle.
  ///
  /// In ar, this message translates to:
  /// **'تقدم الحفظ'**
  String get hifzProgressTitle;

  /// No description provided for @hifzProgressEmpty.
  ///
  /// In ar, this message translates to:
  /// **'لا توجد بيانات حفظ بعد. تظهر هنا مؤشرات حفظك ومراجعتك من جلساتك الفعلية فقط.'**
  String get hifzProgressEmpty;

  /// No description provided for @hifzMemorized.
  ///
  /// In ar, this message translates to:
  /// **'المحفوظ'**
  String get hifzMemorized;

  /// No description provided for @hifzReviewed.
  ///
  /// In ar, this message translates to:
  /// **'المراجَع'**
  String get hifzReviewed;

  /// No description provided for @hifzWeak.
  ///
  /// In ar, this message translates to:
  /// **'مواضع للتثبيت'**
  String get hifzWeak;

  /// No description provided for @hifzTeacherNote.
  ///
  /// In ar, this message translates to:
  /// **'التقييم الآلي للتلاوة مساعد فقط، وليس بديلًا عن المعلم المجاز.'**
  String get hifzTeacherNote;

  /// No description provided for @hifzToolsTitle.
  ///
  /// In ar, this message translates to:
  /// **'أدوات التحفيظ'**
  String get hifzToolsTitle;

  /// No description provided for @toolNew.
  ///
  /// In ar, this message translates to:
  /// **'حفظ جديد'**
  String get toolNew;

  /// No description provided for @toolNewDesc.
  ///
  /// In ar, this message translates to:
  /// **'اختر السورة والمقدار، وقسّم الآيات إلى مقاطع مع الاستماع والتكرار.'**
  String get toolNewDesc;

  /// No description provided for @toolReview.
  ///
  /// In ar, this message translates to:
  /// **'مراجعة المحفوظ'**
  String get toolReview;

  /// No description provided for @toolReviewDesc.
  ///
  /// In ar, this message translates to:
  /// **'مراجعة منتظمة لما حفظته وفق جدول ذكي.'**
  String get toolReviewDesc;

  /// No description provided for @toolTest.
  ///
  /// In ar, this message translates to:
  /// **'اختبر حفظي'**
  String get toolTest;

  /// No description provided for @toolTestDesc.
  ///
  /// In ar, this message translates to:
  /// **'إكمال الآية أو المقطع، موضع عشوائي، الآية التالية، والمتشابهات.'**
  String get toolTestDesc;

  /// No description provided for @toolLog.
  ///
  /// In ar, this message translates to:
  /// **'سجل الحفظ'**
  String get toolLog;

  /// No description provided for @toolLogDesc.
  ///
  /// In ar, this message translates to:
  /// **'سجل جلساتك وأخطائك لتعرف المواضع التي تحتاج تثبيتًا.'**
  String get toolLogDesc;

  /// No description provided for @toolPlan.
  ///
  /// In ar, this message translates to:
  /// **'خطة الحفظ'**
  String get toolPlan;

  /// No description provided for @toolPlanDesc.
  ///
  /// In ar, this message translates to:
  /// **'خطط يومية وأسبوعية وشهرية بحسب وقتك.'**
  String get toolPlanDesc;

  /// No description provided for @toolReviewPlan.
  ///
  /// In ar, this message translates to:
  /// **'خطة المراجعة'**
  String get toolReviewPlan;

  /// No description provided for @toolReviewPlanDesc.
  ///
  /// In ar, this message translates to:
  /// **'توزيع المراجعة على الأيام مع تذكير بالمواضع الضعيفة.'**
  String get toolReviewPlanDesc;

  /// No description provided for @toolMutashabihat.
  ///
  /// In ar, this message translates to:
  /// **'المتشابهات'**
  String get toolMutashabihat;

  /// No description provided for @toolMutashabihatDesc.
  ///
  /// In ar, this message translates to:
  /// **'تمييز الآيات المتشابهة لفظًا واختبارها.'**
  String get toolMutashabihatDesc;

  /// No description provided for @toolRecitation.
  ///
  /// In ar, this message translates to:
  /// **'التسميع الصوتي'**
  String get toolRecitation;

  /// No description provided for @toolRecitationDesc.
  ///
  /// In ar, this message translates to:
  /// **'سجّل تلاوتك بإذنك وقارنها بالنص مع بيان مستوى الثقة.'**
  String get toolRecitationDesc;

  /// No description provided for @toolCircles.
  ///
  /// In ar, this message translates to:
  /// **'حلقات التحفيظ'**
  String get toolCircles;

  /// No description provided for @toolCirclesDesc.
  ///
  /// In ar, this message translates to:
  /// **'المعلمون والطلاب، توزيع الحفظ، مواعيد التسميع، وتقارير الأداء.'**
  String get toolCirclesDesc;

  /// No description provided for @sciencesSubtitle.
  ///
  /// In ar, this message translates to:
  /// **'مركز علمي يجمع العلوم الشرعية من مصادرها المعتمدة'**
  String get sciencesSubtitle;

  /// No description provided for @sciencesNote.
  ///
  /// In ar, this message translates to:
  /// **'لن يُعرض أي حكم أو معلومة شرعية إلا موثقة ومعتمدة من مراجعين مختصين.'**
  String get sciencesNote;

  /// No description provided for @sciTopicsTitle.
  ///
  /// In ar, this message translates to:
  /// **'ما سيحتويه هذا القسم'**
  String get sciTopicsTitle;

  /// No description provided for @sciContentNote.
  ///
  /// In ar, this message translates to:
  /// **'يُضاف المحتوى من مصادر مرخّصة بعد المراجعة الشرعية، مع ذكر الكتاب والمؤلف والجزء والصفحة.'**
  String get sciContentNote;

  /// No description provided for @sciQuran.
  ///
  /// In ar, this message translates to:
  /// **'القرآن وعلومه'**
  String get sciQuran;

  /// No description provided for @sciQuranDesc.
  ///
  /// In ar, this message translates to:
  /// **'التفسير وعلوم القرآن وأسباب النزول والقراءات.'**
  String get sciQuranDesc;

  /// No description provided for @sciQuranTopics.
  ///
  /// In ar, this message translates to:
  /// **'التفسير · علوم القرآن · أسباب النزول · غريب القرآن · المتشابه اللفظي'**
  String get sciQuranTopics;

  /// No description provided for @sciHadith.
  ///
  /// In ar, this message translates to:
  /// **'الحديث وعلومه'**
  String get sciHadith;

  /// No description provided for @sciHadithDesc.
  ///
  /// In ar, this message translates to:
  /// **'كتب السنة مع التخريج ودرجة الحديث كما نقلها المحققون.'**
  String get sciHadithDesc;

  /// No description provided for @sciHadithTopics.
  ///
  /// In ar, this message translates to:
  /// **'الصحيحان · السنن الأربعة · الموطأ · المسند · مصطلح الحديث · التخريج · الجرح والتعديل'**
  String get sciHadithTopics;

  /// No description provided for @sciFiqh.
  ///
  /// In ar, this message translates to:
  /// **'الفقه والأحكام'**
  String get sciFiqh;

  /// No description provided for @sciFiqhDesc.
  ///
  /// In ar, this message translates to:
  /// **'المسائل في المذاهب الأربعة بتحرير الخلاف وأدلته ومراجعه.'**
  String get sciFiqhDesc;

  /// No description provided for @sciFiqhTopics.
  ///
  /// In ar, this message translates to:
  /// **'الطهارة · الصلاة · الزكاة · الصيام · الحج والعمرة · الأسرة · المعاملات · الأطعمة واللباس · الآداب'**
  String get sciFiqhTopics;

  /// No description provided for @sciAqeedah.
  ///
  /// In ar, this message translates to:
  /// **'العقيدة'**
  String get sciAqeedah;

  /// No description provided for @sciAqeedahDesc.
  ///
  /// In ar, this message translates to:
  /// **'أصول الإيمان من الكتب المعتمدة.'**
  String get sciAqeedahDesc;

  /// No description provided for @sciAqeedahTopics.
  ///
  /// In ar, this message translates to:
  /// **'أركان الإيمان · التوحيد · الأسماء والصفات · النبوات · اليوم الآخر'**
  String get sciAqeedahTopics;

  /// No description provided for @sciUsul.
  ///
  /// In ar, this message translates to:
  /// **'أصول الفقه'**
  String get sciUsul;

  /// No description provided for @sciUsulDesc.
  ///
  /// In ar, this message translates to:
  /// **'قواعد الاستنباط والقواعد الفقهية والمقاصد.'**
  String get sciUsulDesc;

  /// No description provided for @sciUsulTopics.
  ///
  /// In ar, this message translates to:
  /// **'الأدلة الشرعية · دلالات الألفاظ · القواعد الفقهية · المقاصد الشرعية'**
  String get sciUsulTopics;

  /// No description provided for @sciSeerah.
  ///
  /// In ar, this message translates to:
  /// **'السيرة النبوية'**
  String get sciSeerah;

  /// No description provided for @sciSeerahDesc.
  ///
  /// In ar, this message translates to:
  /// **'السيرة والشمائل والتاريخ الإسلامي من مصادر موثقة.'**
  String get sciSeerahDesc;

  /// No description provided for @sciSeerahTopics.
  ///
  /// In ar, this message translates to:
  /// **'السيرة · الشمائل · الغزوات · تاريخ الخلفاء · التاريخ الإسلامي'**
  String get sciSeerahTopics;

  /// No description provided for @sciTajweed.
  ///
  /// In ar, this message translates to:
  /// **'التجويد'**
  String get sciTajweed;

  /// No description provided for @sciTajweedDesc.
  ///
  /// In ar, this message translates to:
  /// **'أكاديمية تعليمية بالأمثلة والتمارين والتدريب الصوتي.'**
  String get sciTajweedDesc;

  /// No description provided for @sciTajweedTopics.
  ///
  /// In ar, this message translates to:
  /// **'النون الساكنة والتنوين · الميم الساكنة · المدود · مخارج الحروف · الصفات · التفخيم والترقيق · الوقف والابتداء'**
  String get sciTajweedTopics;

  /// No description provided for @sciArabic.
  ///
  /// In ar, this message translates to:
  /// **'اللغة العربية'**
  String get sciArabic;

  /// No description provided for @sciArabicDesc.
  ///
  /// In ar, this message translates to:
  /// **'النحو والصرف والبلاغة لفهم النصوص الشرعية.'**
  String get sciArabicDesc;

  /// No description provided for @sciArabicTopics.
  ///
  /// In ar, this message translates to:
  /// **'النحو · الصرف · البلاغة · غريب القرآن والحديث'**
  String get sciArabicTopics;

  /// No description provided for @sciLibrary.
  ///
  /// In ar, this message translates to:
  /// **'المكتبة العلمية'**
  String get sciLibrary;

  /// No description provided for @sciLibraryDesc.
  ///
  /// In ar, this message translates to:
  /// **'كتب مرخّصة مع البحث داخلها بالجزء والصفحة.'**
  String get sciLibraryDesc;

  /// No description provided for @sciLibraryTopics.
  ///
  /// In ar, this message translates to:
  /// **'كتب العقيدة والتفسير والحديث والفقه والسيرة واللغة · البحث داخل الكتب · بيانات المؤلف والمحقق والطبعة'**
  String get sciLibraryTopics;

  /// No description provided for @assistantTagline.
  ///
  /// In ar, this message translates to:
  /// **'مساعد علمي يجيب من المصادر المعتمدة، ويذكر الدليل والمرجع وحدود المعلومة.'**
  String get assistantTagline;

  /// No description provided for @assistantStatusTitle.
  ///
  /// In ar, this message translates to:
  /// **'قيد الإعداد'**
  String get assistantStatusTitle;

  /// No description provided for @assistantStatusMessage.
  ///
  /// In ar, this message translates to:
  /// **'المساعد غير متصل بأي نموذج ذكاء اصطناعي حاليًا، ولن يجيب قبل اكتمال البحث في المصادر وضوابط التوثيق (المرحلة 8).'**
  String get assistantStatusMessage;

  /// No description provided for @assistantSuggestedTitle.
  ///
  /// In ar, this message translates to:
  /// **'أمثلة لما ستتمكن من سؤاله'**
  String get assistantSuggestedTitle;

  /// No description provided for @suggestTafsir.
  ///
  /// In ar, this message translates to:
  /// **'تفسير آية من التفاسير المعتمدة'**
  String get suggestTafsir;

  /// No description provided for @suggestHadith.
  ///
  /// In ar, this message translates to:
  /// **'تخريج حديث ودرجته'**
  String get suggestHadith;

  /// No description provided for @suggestFiqh.
  ///
  /// In ar, this message translates to:
  /// **'مسألة فقهية في المذاهب الأربعة'**
  String get suggestFiqh;

  /// No description provided for @suggestTajweed.
  ///
  /// In ar, this message translates to:
  /// **'حكم تجويدي مع أمثلته'**
  String get suggestTajweed;

  /// No description provided for @suggestLanguage.
  ///
  /// In ar, this message translates to:
  /// **'معنى كلمة من غريب القرآن'**
  String get suggestLanguage;

  /// No description provided for @assistantAnatomyTitle.
  ///
  /// In ar, this message translates to:
  /// **'كيف ستبدو كل إجابة'**
  String get assistantAnatomyTitle;

  /// No description provided for @anatomyAnswer.
  ///
  /// In ar, this message translates to:
  /// **'الجواب'**
  String get anatomyAnswer;

  /// No description provided for @anatomyAnswerDesc.
  ///
  /// In ar, this message translates to:
  /// **'شرح واضح مميَّز عن النصوص الأصلية.'**
  String get anatomyAnswerDesc;

  /// No description provided for @anatomyQuotes.
  ///
  /// In ar, this message translates to:
  /// **'النصوص المستند إليها'**
  String get anatomyQuotes;

  /// No description provided for @anatomyQuotesDesc.
  ///
  /// In ar, this message translates to:
  /// **'الآيات والأحاديث بنصها كما في قاعدة البيانات الموثقة.'**
  String get anatomyQuotesDesc;

  /// No description provided for @anatomySources.
  ///
  /// In ar, this message translates to:
  /// **'المصادر والتوثيق'**
  String get anatomySources;

  /// No description provided for @anatomySourcesDesc.
  ///
  /// In ar, this message translates to:
  /// **'اسم الكتاب والمؤلف والجزء والصفحة.'**
  String get anatomySourcesDesc;

  /// No description provided for @anatomyDisagreement.
  ///
  /// In ar, this message translates to:
  /// **'بيان الخلاف'**
  String get anatomyDisagreement;

  /// No description provided for @anatomyDisagreementDesc.
  ///
  /// In ar, this message translates to:
  /// **'عرض الأقوال عند تعددها مع أدلتها.'**
  String get anatomyDisagreementDesc;

  /// No description provided for @anatomyConfidence.
  ///
  /// In ar, this message translates to:
  /// **'درجة الثقة وحدود المعلومة'**
  String get anatomyConfidence;

  /// No description provided for @anatomyConfidenceDesc.
  ///
  /// In ar, this message translates to:
  /// **'وتصريح واضح عند عدم كفاية المصادر.'**
  String get anatomyConfidenceDesc;

  /// No description provided for @anatomyReport.
  ///
  /// In ar, this message translates to:
  /// **'الإبلاغ عن خطأ'**
  String get anatomyReport;

  /// No description provided for @anatomyReportDesc.
  ///
  /// In ar, this message translates to:
  /// **'زر في كل إجابة يُحيلها إلى مراجعة المختصين.'**
  String get anatomyReportDesc;

  /// No description provided for @assistantInputHint.
  ///
  /// In ar, this message translates to:
  /// **'سيتاح السؤال عند تفعيل المساعد'**
  String get assistantInputHint;

  /// No description provided for @assistantSend.
  ///
  /// In ar, this message translates to:
  /// **'إرسال'**
  String get assistantSend;

  /// No description provided for @assistantVoice.
  ///
  /// In ar, this message translates to:
  /// **'السؤال بالصوت — لاحقًا'**
  String get assistantVoice;

  /// No description provided for @assistantNotFatwa.
  ///
  /// In ar, this message translates to:
  /// **'إجابات المساعد للتعلم وليست فتوى.'**
  String get assistantNotFatwa;

  /// No description provided for @adhkarTitle.
  ///
  /// In ar, this message translates to:
  /// **'مركز الأذكار'**
  String get adhkarTitle;

  /// No description provided for @adhkarSubtitle.
  ///
  /// In ar, this message translates to:
  /// **'أذكار وأدعية مأثورة بمصادرها وتخريجها'**
  String get adhkarSubtitle;

  /// No description provided for @adhkarNote.
  ///
  /// In ar, this message translates to:
  /// **'لا يُعرض أي ذكر إلا بنصه المضبوط ومصدره وتخريجه بعد المراجعة الشرعية (المرحلة 6).'**
  String get adhkarNote;

  /// No description provided for @adhkarMorning.
  ///
  /// In ar, this message translates to:
  /// **'أذكار الصباح'**
  String get adhkarMorning;

  /// No description provided for @adhkarEvening.
  ///
  /// In ar, this message translates to:
  /// **'أذكار المساء'**
  String get adhkarEvening;

  /// No description provided for @adhkarSleep.
  ///
  /// In ar, this message translates to:
  /// **'أذكار النوم'**
  String get adhkarSleep;

  /// No description provided for @adhkarWaking.
  ///
  /// In ar, this message translates to:
  /// **'أذكار الاستيقاظ'**
  String get adhkarWaking;

  /// No description provided for @adhkarPrayer.
  ///
  /// In ar, this message translates to:
  /// **'أذكار الصلاة'**
  String get adhkarPrayer;

  /// No description provided for @adhkarRuqyah.
  ///
  /// In ar, this message translates to:
  /// **'الرقية الشرعية'**
  String get adhkarRuqyah;

  /// No description provided for @adhkarQuranicDuas.
  ///
  /// In ar, this message translates to:
  /// **'أدعية من القرآن'**
  String get adhkarQuranicDuas;

  /// No description provided for @adhkarPropheticDuas.
  ///
  /// In ar, this message translates to:
  /// **'الأدعية النبوية'**
  String get adhkarPropheticDuas;

  /// No description provided for @adhkarCategoryEmptyTitle.
  ///
  /// In ar, this message translates to:
  /// **'لم يُضف متن هذا القسم بعد'**
  String get adhkarCategoryEmptyTitle;

  /// No description provided for @adhkarCategoryEmptyBody.
  ///
  /// In ar, this message translates to:
  /// **'تُضاف الأذكار من مصادرها الحديثية الموثقة بعد مراجعتها شرعيًا.'**
  String get adhkarCategoryEmptyBody;

  /// No description provided for @adhkarAnatomyTitle.
  ///
  /// In ar, this message translates to:
  /// **'ما سيعرضه كل ذكر'**
  String get adhkarAnatomyTitle;

  /// No description provided for @adhkarFields.
  ///
  /// In ar, this message translates to:
  /// **'النص مضبوطًا بالشكل · المصدر · التخريج · درجة الحديث · عدد التكرار عند ثبوته · شرح الكلمات · الفضل بدليله · عداد التكرار'**
  String get adhkarFields;

  /// No description provided for @calendarTitle.
  ///
  /// In ar, this message translates to:
  /// **'الساعة والتقويم'**
  String get calendarTitle;

  /// No description provided for @clockFace.
  ///
  /// In ar, this message translates to:
  /// **'شكل الساعة'**
  String get clockFace;

  /// No description provided for @clockFaceDigital.
  ///
  /// In ar, this message translates to:
  /// **'رقمية'**
  String get clockFaceDigital;

  /// No description provided for @clockFaceAnalog.
  ///
  /// In ar, this message translates to:
  /// **'تناظرية'**
  String get clockFaceAnalog;

  /// No description provided for @hijriMonthView.
  ///
  /// In ar, this message translates to:
  /// **'الشهر الهجري'**
  String get hijriMonthView;

  /// No description provided for @gregorianMonthView.
  ///
  /// In ar, this message translates to:
  /// **'الشهر الميلادي'**
  String get gregorianMonthView;

  /// No description provided for @dateSettings.
  ///
  /// In ar, this message translates to:
  /// **'إعدادات التاريخ والوقت'**
  String get dateSettings;

  /// No description provided for @qiblaTitle.
  ///
  /// In ar, this message translates to:
  /// **'بوصلة القبلة'**
  String get qiblaTitle;

  /// No description provided for @compassTitle.
  ///
  /// In ar, this message translates to:
  /// **'البوصلة'**
  String get compassTitle;

  /// No description provided for @qiblaAngle.
  ///
  /// In ar, this message translates to:
  /// **'زاوية القبلة'**
  String get qiblaAngle;

  /// No description provided for @qiblaDistance.
  ///
  /// In ar, this message translates to:
  /// **'المسافة إلى الكعبة'**
  String get qiblaDistance;

  /// No description provided for @compassPreview.
  ///
  /// In ar, this message translates to:
  /// **'معاينة تصميم — غير مرتبطة بمستشعر الجهاز'**
  String get compassPreview;

  /// No description provided for @compassNotActive.
  ///
  /// In ar, this message translates to:
  /// **'تُفعَّل البوصلة الحية ودقة المستشعر ومعالجة التشويش في المرحلة 9.'**
  String get compassNotActive;

  /// No description provided for @calibrationTitle.
  ///
  /// In ar, this message translates to:
  /// **'معايرة البوصلة'**
  String get calibrationTitle;

  /// No description provided for @calibrationBody.
  ///
  /// In ar, this message translates to:
  /// **'عند التفعيل: أبعد الهاتف عن المعادن والمغناطيس، ثم حرّكه في الهواء على شكل الرقم 8 عدة مرات حتى تتحسن الدقة.'**
  String get calibrationBody;

  /// No description provided for @qiblaArrowLegend.
  ///
  /// In ar, this message translates to:
  /// **'يُظهر الخط الاتجاه المحسوب نسبةً إلى الشمال الحقيقي في أعلى القرص.'**
  String get qiblaArrowLegend;

  /// No description provided for @qiblaComputedTitle.
  ///
  /// In ar, this message translates to:
  /// **'اتجاه محسوب، لا بوصلة حية'**
  String get qiblaComputedTitle;

  /// No description provided for @qiblaComputedBody.
  ///
  /// In ar, this message translates to:
  /// **'يُحسب الاتجاه من الإحداثيات التي أدخلتها. القرص لا يقرأ أي مستشعر ولا يدور مع الهاتف، والشمال الحقيقي في أعلاه دائمًا.'**
  String get qiblaComputedBody;

  /// No description provided for @qiblaNoLocationTitle.
  ///
  /// In ar, this message translates to:
  /// **'لم يُحدَّد موقع'**
  String get qiblaNoLocationTitle;

  /// No description provided for @qiblaNoLocationBody.
  ///
  /// In ar, this message translates to:
  /// **'أدخل إحداثيات موقعك في إعدادات المواقيت لحساب القبلة. الموقع نفسه يُستعمل لمواقيت الصلاة.'**
  String get qiblaNoLocationBody;

  /// No description provided for @qiblaSetLocation.
  ///
  /// In ar, this message translates to:
  /// **'حدّد الموقع'**
  String get qiblaSetLocation;

  /// No description provided for @qiblaChangeLocation.
  ///
  /// In ar, this message translates to:
  /// **'غيّر الموقع'**
  String get qiblaChangeLocation;

  /// No description provided for @qiblaAngleValue.
  ///
  /// In ar, this message translates to:
  /// **'{angle}° من الشمال الحقيقي'**
  String qiblaAngleValue(String angle);

  /// No description provided for @qiblaDistanceValue.
  ///
  /// In ar, this message translates to:
  /// **'نحو {km} كم'**
  String qiblaDistanceValue(String km);

  /// No description provided for @qiblaDirection.
  ///
  /// In ar, this message translates to:
  /// **'الاتجاه'**
  String get qiblaDirection;

  /// No description provided for @qiblaLocationSource.
  ///
  /// In ar, this message translates to:
  /// **'مصدر الموقع'**
  String get qiblaLocationSource;

  /// No description provided for @qiblaLocationManual.
  ///
  /// In ar, this message translates to:
  /// **'إدخال يدوي'**
  String get qiblaLocationManual;

  /// No description provided for @qiblaAtKaabaTitle.
  ///
  /// In ar, this message translates to:
  /// **'أنت عند الكعبة'**
  String get qiblaAtKaabaTitle;

  /// No description provided for @qiblaAtKaabaBody.
  ///
  /// In ar, this message translates to:
  /// **'على بعد نحو كيلومتر من الكعبة لا يفيد اتجاه محسوب من الإحداثيات، فلا يُعرض اتجاه.'**
  String get qiblaAtKaabaBody;

  /// No description provided for @qiblaAntipodeTitle.
  ///
  /// In ar, this message translates to:
  /// **'لا اتجاه واحد هنا'**
  String get qiblaAntipodeTitle;

  /// No description provided for @qiblaAntipodeBody.
  ///
  /// In ar, this message translates to:
  /// **'هذا الموقع في الجهة المقابلة للكعبة من الأرض، فكل الاتجاهات تصل إليها بمسافة متقاربة. لا يُعرض اتجاه.'**
  String get qiblaAntipodeBody;

  /// No description provided for @qiblaSensitiveNote.
  ///
  /// In ar, this message translates to:
  /// **'هذا الموقع يبعد أكثر من 19,000 كم عن الكعبة، وهنا يغيّر خطأ صغير في الإحداثيات الاتجاه بوضوح. تحقّق من إحداثياتك.'**
  String get qiblaSensitiveNote;

  /// No description provided for @qiblaLimitsTitle.
  ///
  /// In ar, this message translates to:
  /// **'حدود الدقة'**
  String get qiblaLimitsTitle;

  /// No description provided for @qiblaLimitTrueNorth.
  ///
  /// In ar, this message translates to:
  /// **'تُقاس الزاوية من الشمال الحقيقي. البوصلة المغناطيسية تشير إلى الشمال المغناطيسي، والفرق بينهما (الانحراف المغناطيسي) يختلف بالمكان والسنة وقد يتجاوز 10°.'**
  String get qiblaLimitTrueNorth;

  /// No description provided for @qiblaLimitSphere.
  ///
  /// In ar, this message translates to:
  /// **'تُعامل الأرض ككرة. في المدن المختبرة يختلف هذا عن الشكل الإهليلجي الدقيق بأقل من 0.2° في الاتجاه و0.5% في المسافة.'**
  String get qiblaLimitSphere;

  /// No description provided for @qiblaLimitCoordinates.
  ///
  /// In ar, this message translates to:
  /// **'دقة النتيجة من دقة الإحداثيات المدخلة.'**
  String get qiblaLimitCoordinates;

  /// No description provided for @qiblaLimitInterference.
  ///
  /// In ar, this message translates to:
  /// **'إن استعملت بوصلة فأبعدها عن المعادن والمغانط والأجهزة الإلكترونية.'**
  String get qiblaLimitInterference;

  /// No description provided for @qiblaDialSemantics.
  ///
  /// In ar, this message translates to:
  /// **'قرص ثابت، الشمال الحقيقي في أعلاه. خط القبلة عند {angle} درجة، {direction}.'**
  String qiblaDialSemantics(String angle, String direction);

  /// No description provided for @qiblaDialNoLine.
  ///
  /// In ar, this message translates to:
  /// **'قرص ثابت، الشمال الحقيقي في أعلاه. لا خط قبلة بلا موقع.'**
  String get qiblaDialNoLine;

  /// No description provided for @compassPointNorth.
  ///
  /// In ar, this message translates to:
  /// **'شمال'**
  String get compassPointNorth;

  /// No description provided for @compassPointNorthEast.
  ///
  /// In ar, this message translates to:
  /// **'شمال شرق'**
  String get compassPointNorthEast;

  /// No description provided for @compassPointEast.
  ///
  /// In ar, this message translates to:
  /// **'شرق'**
  String get compassPointEast;

  /// No description provided for @compassPointSouthEast.
  ///
  /// In ar, this message translates to:
  /// **'جنوب شرق'**
  String get compassPointSouthEast;

  /// No description provided for @compassPointSouth.
  ///
  /// In ar, this message translates to:
  /// **'جنوب'**
  String get compassPointSouth;

  /// No description provided for @compassPointSouthWest.
  ///
  /// In ar, this message translates to:
  /// **'جنوب غرب'**
  String get compassPointSouthWest;

  /// No description provided for @compassPointWest.
  ///
  /// In ar, this message translates to:
  /// **'غرب'**
  String get compassPointWest;

  /// No description provided for @compassPointNorthWest.
  ///
  /// In ar, this message translates to:
  /// **'شمال غرب'**
  String get compassPointNorthWest;

  /// No description provided for @northNote.
  ///
  /// In ar, this message translates to:
  /// **'سيُميَّز الشمال الحقيقي عن المغناطيسي مع مراعاة الانحراف المغناطيسي.'**
  String get northNote;

  /// No description provided for @dirNorth.
  ///
  /// In ar, this message translates to:
  /// **'ش'**
  String get dirNorth;

  /// No description provided for @dirEast.
  ///
  /// In ar, this message translates to:
  /// **'ق'**
  String get dirEast;

  /// No description provided for @dirSouth.
  ///
  /// In ar, this message translates to:
  /// **'ج'**
  String get dirSouth;

  /// No description provided for @dirWest.
  ///
  /// In ar, this message translates to:
  /// **'غ'**
  String get dirWest;

  /// No description provided for @settingsSectionClock.
  ///
  /// In ar, this message translates to:
  /// **'الساعة'**
  String get settingsSectionClock;

  /// No description provided for @settingsSectionHijri.
  ///
  /// In ar, this message translates to:
  /// **'التاريخ الهجري'**
  String get settingsSectionHijri;

  /// No description provided for @settingsSectionNotifications.
  ///
  /// In ar, this message translates to:
  /// **'الإشعارات'**
  String get settingsSectionNotifications;

  /// No description provided for @settingsSectionPrivacy.
  ///
  /// In ar, this message translates to:
  /// **'الخصوصية'**
  String get settingsSectionPrivacy;

  /// No description provided for @settingsSectionAbout.
  ///
  /// In ar, this message translates to:
  /// **'عن التطبيق'**
  String get settingsSectionAbout;

  /// No description provided for @privacyTitle.
  ///
  /// In ar, this message translates to:
  /// **'الخصوصية'**
  String get privacyTitle;

  /// No description provided for @privacySubtitle.
  ///
  /// In ar, this message translates to:
  /// **'كيف نتعامل مع بياناتك'**
  String get privacySubtitle;

  /// No description provided for @privacyCurrent.
  ///
  /// In ar, this message translates to:
  /// **'في هذه النسخة: لا حساب، ولا اتصال بالإنترنت، ولا جمع لأي بيانات.'**
  String get privacyCurrent;

  /// No description provided for @privacyLocalFirst.
  ///
  /// In ar, this message translates to:
  /// **'بياناتك الشخصية تبقى على جهازك ما لم تفعّل المزامنة.'**
  String get privacyLocalFirst;

  /// No description provided for @privacyConsent.
  ///
  /// In ar, this message translates to:
  /// **'لا نستخدم الموقع أو الميكروفون أو الإشعارات إلا بإذنك الصريح، ويعمل التطبيق عند الرفض.'**
  String get privacyConsent;

  /// No description provided for @privacyNoAds.
  ///
  /// In ar, this message translates to:
  /// **'لا إعلانات، ولا بيع أو مشاركة لبياناتك لأغراض تسويقية.'**
  String get privacyNoAds;

  /// No description provided for @privacyDeletion.
  ///
  /// In ar, this message translates to:
  /// **'ستتمكن من حذف حسابك وبياناتك من داخل التطبيق عند تفعيل الحسابات.'**
  String get privacyDeletion;

  /// No description provided for @privacyPolicyNote.
  ///
  /// In ar, this message translates to:
  /// **'تُنشر سياسة الخصوصية الرسمية برابط عام قبل إطلاق التطبيق.'**
  String get privacyPolicyNote;

  /// No description provided for @aboutTitle.
  ///
  /// In ar, this message translates to:
  /// **'عن أثر'**
  String get aboutTitle;

  /// No description provided for @aboutVersion.
  ///
  /// In ar, this message translates to:
  /// **'الإصدار {version}'**
  String aboutVersion(String version);

  /// No description provided for @aboutDescription.
  ///
  /// In ar, this message translates to:
  /// **'منصة إسلامية ذكية تجمع القرآن والسنة والعلم والعبادة، بمحتوى موثق وتصميم حديث.'**
  String get aboutDescription;

  /// No description provided for @aboutPrinciplesTitle.
  ///
  /// In ar, this message translates to:
  /// **'مبادئنا'**
  String get aboutPrinciplesTitle;

  /// No description provided for @principleQuran.
  ///
  /// In ar, this message translates to:
  /// **'لا يُغيَّر حرف من النص القرآني، ويُتحقق منه آليًا مقابل مصدره.'**
  String get principleQuran;

  /// No description provided for @principleSources.
  ///
  /// In ar, this message translates to:
  /// **'لا محتوى شرعي بلا مصدر موثق ومراجعة مختصين.'**
  String get principleSources;

  /// No description provided for @principleNotFatwa.
  ///
  /// In ar, this message translates to:
  /// **'إجابات المساعد للتعلم وليست فتوى.'**
  String get principleNotFatwa;

  /// No description provided for @principleNoRace.
  ///
  /// In ar, this message translates to:
  /// **'العبادة ليست سباقًا: لا منافسة ولا ضغط.'**
  String get principleNoRace;

  /// No description provided for @aboutSourcesTitle.
  ///
  /// In ar, this message translates to:
  /// **'مصادر المحتوى'**
  String get aboutSourcesTitle;

  /// No description provided for @aboutSourcesBody.
  ///
  /// In ar, this message translates to:
  /// **'النص القرآني من مشروع Tanzil مع ذكر المصدر وفق ترخيصه، ويُضاف في المرحلة 4. تُذكر كل المصادر وتراخيصها هنا عند إضافتها.'**
  String get aboutSourcesBody;

  /// No description provided for @aboutFonts.
  ///
  /// In ar, this message translates to:
  /// **'الخطوط: Noto Sans Arabic وNoto Naskh Arabic بترخيص SIL Open Font License 1.1.'**
  String get aboutFonts;

  /// No description provided for @aboutLicenses.
  ///
  /// In ar, this message translates to:
  /// **'تراخيص البرمجيات والخطوط'**
  String get aboutLicenses;

  /// No description provided for @myLibraryTitle.
  ///
  /// In ar, this message translates to:
  /// **'مكتبتي'**
  String get myLibraryTitle;

  /// No description provided for @myLibraryDesc.
  ///
  /// In ar, this message translates to:
  /// **'الآيات والأحاديث والأذكار المفضلة والملاحظات والفوائد والأسئلة السابقة في مكان واحد، مع البحث والتصنيف والمزامنة.'**
  String get myLibraryDesc;

  /// No description provided for @journeysTitle.
  ///
  /// In ar, this message translates to:
  /// **'الرحلات'**
  String get journeysTitle;

  /// No description provided for @journeysDesc.
  ///
  /// In ar, this message translates to:
  /// **'رحلات تعليمية وتعبدية مرنة: الحفظ، المراجعة، الصلاة، الفقه، الحديث، الأذكار، القراءة — بخطة تناسب وقتك ومستواك.'**
  String get journeysDesc;

  /// No description provided for @quranIndexTitle.
  ///
  /// In ar, this message translates to:
  /// **'فهرس المصحف'**
  String get quranIndexTitle;

  /// No description provided for @researchTitle.
  ///
  /// In ar, this message translates to:
  /// **'البحث العلمي الموحّد'**
  String get researchTitle;

  /// No description provided for @researchCardDesc.
  ///
  /// In ar, this message translates to:
  /// **'افتح المواقع الرسمية للمكتبات والموسوعات الشرعية والمصادر الأكاديمية، وابحث فيها بعبارتك.'**
  String get researchCardDesc;

  /// No description provided for @researchSubtitle.
  ///
  /// In ar, this message translates to:
  /// **'اكتب عبارتك، ثم افتح الموقع الرسمي للمصدر الذي تختاره.'**
  String get researchSubtitle;

  /// No description provided for @researchNoteTitle.
  ///
  /// In ar, this message translates to:
  /// **'بحث خارجي'**
  String get researchNoteTitle;

  /// No description provided for @researchNote.
  ///
  /// In ar, this message translates to:
  /// **'يفتح أثر الصفحة الرسمية للمصدر في المتصفح، وقد تحتاج إلى لصق عبارة البحث داخل موقعه. لا يعرض أثر نتائج من هذه المصادر، ولا يحفظ عبارتك ولا يرسلها إلى أي جهة.'**
  String get researchNote;

  /// No description provided for @researchQueryLabel.
  ///
  /// In ar, this message translates to:
  /// **'عبارة البحث'**
  String get researchQueryLabel;

  /// No description provided for @researchQueryHint.
  ///
  /// In ar, this message translates to:
  /// **'اكتب الكلمة أو العبارة'**
  String get researchQueryHint;

  /// No description provided for @researchClear.
  ///
  /// In ar, this message translates to:
  /// **'مسح العبارة'**
  String get researchClear;

  /// No description provided for @researchCopy.
  ///
  /// In ar, this message translates to:
  /// **'نسخ العبارة'**
  String get researchCopy;

  /// No description provided for @researchCopied.
  ///
  /// In ar, this message translates to:
  /// **'نُسخت العبارة. الصقها في خانة البحث داخل موقع المصدر.'**
  String get researchCopied;

  /// No description provided for @researchOpen.
  ///
  /// In ar, this message translates to:
  /// **'فتح الموقع الرسمي'**
  String get researchOpen;

  /// No description provided for @researchOpenSemantics.
  ///
  /// In ar, this message translates to:
  /// **'فتح موقع {name} في المتصفح'**
  String researchOpenSemantics(String name);

  /// No description provided for @researchOpenFailed.
  ///
  /// In ar, this message translates to:
  /// **'تعذّر فتح الرابط.'**
  String get researchOpenFailed;

  /// No description provided for @researchCopyLink.
  ///
  /// In ar, this message translates to:
  /// **'نسخ الرابط'**
  String get researchCopyLink;

  /// No description provided for @researchLinkCopied.
  ///
  /// In ar, this message translates to:
  /// **'نُسخ الرابط.'**
  String get researchLinkCopied;

  /// No description provided for @researchGroupSharia.
  ///
  /// In ar, this message translates to:
  /// **'مصادر شرعية وحديثية'**
  String get researchGroupSharia;

  /// No description provided for @researchGroupBooks.
  ///
  /// In ar, this message translates to:
  /// **'مكتبات الكتب والمخطوطات'**
  String get researchGroupBooks;

  /// No description provided for @researchGroupAcademic.
  ///
  /// In ar, this message translates to:
  /// **'مصادر بحثية وأكاديمية'**
  String get researchGroupAcademic;

  /// No description provided for @researchModeExternal.
  ///
  /// In ar, this message translates to:
  /// **'بحث خارجي'**
  String get researchModeExternal;

  /// No description provided for @researchStatusExternal.
  ///
  /// In ar, this message translates to:
  /// **'بحث خارجي فقط'**
  String get researchStatusExternal;

  /// No description provided for @researchStatusNeedsPermission.
  ///
  /// In ar, this message translates to:
  /// **'التكامل يحتاج إلى تصريح'**
  String get researchStatusNeedsPermission;

  /// No description provided for @researchStatusApiNotIntegrated.
  ///
  /// In ar, this message translates to:
  /// **'واجهة API لم تُدمج بعد'**
  String get researchStatusApiNotIntegrated;

  /// No description provided for @researchSrcDorar.
  ///
  /// In ar, this message translates to:
  /// **'الدرر السنية'**
  String get researchSrcDorar;

  /// No description provided for @researchSrcDorarDesc.
  ///
  /// In ar, this message translates to:
  /// **'موسوعات في الحديث والعلوم الشرعية.'**
  String get researchSrcDorarDesc;

  /// No description provided for @researchSrcAlifta.
  ///
  /// In ar, this message translates to:
  /// **'جامع خادم الحرمين الشريفين للسنة النبوية'**
  String get researchSrcAlifta;

  /// No description provided for @researchSrcAliftaDesc.
  ///
  /// In ar, this message translates to:
  /// **'جامع لمصادر السنة النبوية.'**
  String get researchSrcAliftaDesc;

  /// No description provided for @researchSrcShamela.
  ///
  /// In ar, this message translates to:
  /// **'المكتبة الشاملة'**
  String get researchSrcShamela;

  /// No description provided for @researchSrcShamelaDesc.
  ///
  /// In ar, this message translates to:
  /// **'مكتبة رقمية لكتب التراث الإسلامي.'**
  String get researchSrcShamelaDesc;

  /// No description provided for @researchSrcKetab.
  ///
  /// In ar, this message translates to:
  /// **'مكتبة الكتاب'**
  String get researchSrcKetab;

  /// No description provided for @researchSrcKetabDesc.
  ///
  /// In ar, this message translates to:
  /// **'مكتبة رقمية للكتب الإسلامية.'**
  String get researchSrcKetabDesc;

  /// No description provided for @researchSrcWaqfeya.
  ///
  /// In ar, this message translates to:
  /// **'المكتبة الوقفية'**
  String get researchSrcWaqfeya;

  /// No description provided for @researchSrcWaqfeyaDesc.
  ///
  /// In ar, this message translates to:
  /// **'مكتبة رقمية للكتب والمخطوطات.'**
  String get researchSrcWaqfeyaDesc;

  /// No description provided for @researchSrcTurath.
  ///
  /// In ar, this message translates to:
  /// **'تراث'**
  String get researchSrcTurath;

  /// No description provided for @researchSrcTurathDesc.
  ///
  /// In ar, this message translates to:
  /// **'منصة لقراءة كتب التراث والبحث فيها.'**
  String get researchSrcTurathDesc;

  /// No description provided for @researchSrcOpenalex.
  ///
  /// In ar, this message translates to:
  /// **'OpenAlex'**
  String get researchSrcOpenalex;

  /// No description provided for @researchSrcOpenalexDesc.
  ///
  /// In ar, this message translates to:
  /// **'فهرس مفتوح للأبحاث والمنشورات العلمية.'**
  String get researchSrcOpenalexDesc;

  /// No description provided for @researchSrcCrossref.
  ///
  /// In ar, this message translates to:
  /// **'Crossref'**
  String get researchSrcCrossref;

  /// No description provided for @researchSrcCrossrefDesc.
  ///
  /// In ar, this message translates to:
  /// **'بحث في البيانات الوصفية للمنشورات العلمية ومعرّفات DOI.'**
  String get researchSrcCrossrefDesc;

  /// No description provided for @prayerSetupTitle.
  ///
  /// In ar, this message translates to:
  /// **'حدّد موقعك وطريقة الحساب'**
  String get prayerSetupTitle;

  /// No description provided for @prayerSetupBody.
  ///
  /// In ar, this message translates to:
  /// **'لا تُعرض الأوقات حتى تختار طريقة الحساب وتُدخل إحداثيات موقعك ومنطقته الزمنية.'**
  String get prayerSetupBody;

  /// No description provided for @prayerMissingMethod.
  ///
  /// In ar, this message translates to:
  /// **'لم تُختر طريقة الحساب'**
  String get prayerMissingMethod;

  /// No description provided for @prayerMissingLocation.
  ///
  /// In ar, this message translates to:
  /// **'لم يُحدَّد الموقع'**
  String get prayerMissingLocation;

  /// No description provided for @prayerOpenSettings.
  ///
  /// In ar, this message translates to:
  /// **'إعداد المواقيت'**
  String get prayerOpenSettings;

  /// No description provided for @prayerSettingsTitle.
  ///
  /// In ar, this message translates to:
  /// **'إعدادات المواقيت'**
  String get prayerSettingsTitle;

  /// No description provided for @prayerUnavailableTitle.
  ///
  /// In ar, this message translates to:
  /// **'تعذّر حساب المواقيت اليوم'**
  String get prayerUnavailableTitle;

  /// No description provided for @prayerUnavailableBody.
  ///
  /// In ar, this message translates to:
  /// **'لا يعطي الحساب أوقاتًا صالحة لهذا الموقع في هذا اليوم، مثلًا حين لا تغرب الشمس أو لا تشرق، أو حين تُخل التعديلات بترتيب الأوقات. لا تُعرض أوقات تقريبية.'**
  String get prayerUnavailableBody;

  /// No description provided for @prayerRemaining.
  ///
  /// In ar, this message translates to:
  /// **'بعد {duration}'**
  String prayerRemaining(String duration);

  /// No description provided for @prayerTomorrow.
  ///
  /// In ar, this message translates to:
  /// **'غدًا'**
  String get prayerTomorrow;

  /// No description provided for @prayerCurrent.
  ///
  /// In ar, this message translates to:
  /// **'الحالية'**
  String get prayerCurrent;

  /// No description provided for @prayerNoNext.
  ///
  /// In ar, this message translates to:
  /// **'لا وقت قادم محسوب'**
  String get prayerNoNext;

  /// No description provided for @prayerNotSavedNote.
  ///
  /// In ar, this message translates to:
  /// **'هذه الإعدادات في الذاكرة فقط، وتُفقد عند إغلاق التطبيق حتى يُضاف الحفظ.'**
  String get prayerNotSavedNote;

  /// No description provided for @prayerSavedNote.
  ///
  /// In ar, this message translates to:
  /// **'محفوظة على هذا الجهاز. تُحفظ الإحداثيات بأربع منازل عشرية (نحو 11 م).'**
  String get prayerSavedNote;

  /// No description provided for @prayerSavingNote.
  ///
  /// In ar, this message translates to:
  /// **'جارٍ الحفظ على هذا الجهاز…'**
  String get prayerSavingNote;

  /// No description provided for @prayerSaveFailedNote.
  ///
  /// In ar, this message translates to:
  /// **'تعذّر الحفظ على هذا الجهاز. ستُفقد آخر التغييرات عند إغلاق التطبيق.'**
  String get prayerSaveFailedNote;

  /// No description provided for @prayerSaveRetry.
  ///
  /// In ar, this message translates to:
  /// **'أعد المحاولة'**
  String get prayerSaveRetry;

  /// No description provided for @prayerRestoreTitle.
  ///
  /// In ar, this message translates to:
  /// **'لم تُستعد بعض إعدادات الصلاة المحفوظة'**
  String get prayerRestoreTitle;

  /// No description provided for @prayerReadFailed.
  ///
  /// In ar, this message translates to:
  /// **'تعذّرت قراءة إعدادات الصلاة المحفوظة. لا يُكتب فوق المحفوظ حتى تغيّر أحد الإعدادات.'**
  String get prayerReadFailed;

  /// No description provided for @prayerRestoreNewerFormat.
  ///
  /// In ar, this message translates to:
  /// **'حُفظت بإصدار أحدث من التطبيق، فاستُعيد ما يفهمه هذا الإصدار فقط.'**
  String get prayerRestoreNewerFormat;

  /// No description provided for @prayerRestoreInvalidFormat.
  ///
  /// In ar, this message translates to:
  /// **'لم يكن للبيانات المحفوظة رقم صيغة صالح، فاستُعيد ما أمكنت قراءته.'**
  String get prayerRestoreInvalidFormat;

  /// No description provided for @prayerRestoreUnknownMethod.
  ///
  /// In ar, this message translates to:
  /// **'طريقة الحساب المحفوظة لم تعد متاحة. اختر طريقة من جديد.'**
  String get prayerRestoreUnknownMethod;

  /// No description provided for @prayerRestoreInvalidMadhab.
  ///
  /// In ar, this message translates to:
  /// **'إعداد العصر المحفوظ غير صالح، فأُعيد إلى الجمهور.'**
  String get prayerRestoreInvalidMadhab;

  /// No description provided for @prayerRestoreInvalidRule.
  ///
  /// In ar, this message translates to:
  /// **'قاعدة خطوط العرض العالية المحفوظة غير صالحة، فأُعيدت إلى التلقائي.'**
  String get prayerRestoreInvalidRule;

  /// No description provided for @prayerRestoreInvalidAdjustment.
  ///
  /// In ar, this message translates to:
  /// **'تعديل محفوظ أو أكثر غير صالح، فأُعيد إلى 0.'**
  String get prayerRestoreInvalidAdjustment;

  /// No description provided for @prayerRestoreInvalidLocation.
  ///
  /// In ar, this message translates to:
  /// **'الموقع المحفوظ ناقص أو غير صالح، فأُزيل. أدخله من جديد.'**
  String get prayerRestoreInvalidLocation;

  /// No description provided for @prayerRestoreUnknownTimeZone.
  ///
  /// In ar, this message translates to:
  /// **'المنطقة الزمنية للموقع المحفوظ لم تعد معروفة، فأُزيل الموقع. أدخله من جديد.'**
  String get prayerRestoreUnknownTimeZone;

  /// No description provided for @prayerRestoreDismiss.
  ///
  /// In ar, this message translates to:
  /// **'إغلاق'**
  String get prayerRestoreDismiss;

  /// No description provided for @prayerCoordinates.
  ///
  /// In ar, this message translates to:
  /// **'{latitude}، {longitude}'**
  String prayerCoordinates(String latitude, String longitude);

  /// No description provided for @prayerTimeZoneValue.
  ///
  /// In ar, this message translates to:
  /// **'المنطقة الزمنية: {zone}'**
  String prayerTimeZoneValue(String zone);

  /// No description provided for @prayerRuleValue.
  ///
  /// In ar, this message translates to:
  /// **'خطوط العرض العالية: {rule}'**
  String prayerRuleValue(String rule);

  /// No description provided for @prayerRowSemantics.
  ///
  /// In ar, this message translates to:
  /// **'{prayer}، {time}'**
  String prayerRowSemantics(String prayer, String time);

  /// No description provided for @prayerNextSemantics.
  ///
  /// In ar, this message translates to:
  /// **'الصلاة القادمة {prayer} الساعة {time}، {remaining}'**
  String prayerNextSemantics(String prayer, String time, String remaining);

  /// No description provided for @methodMuslimWorldLeague.
  ///
  /// In ar, this message translates to:
  /// **'رابطة العالم الإسلامي'**
  String get methodMuslimWorldLeague;

  /// No description provided for @methodEgyptian.
  ///
  /// In ar, this message translates to:
  /// **'الهيئة المصرية العامة للمساحة'**
  String get methodEgyptian;

  /// No description provided for @methodKarachi.
  ///
  /// In ar, this message translates to:
  /// **'جامعة العلوم الإسلامية، كراتشي'**
  String get methodKarachi;

  /// No description provided for @methodUmmAlQura.
  ///
  /// In ar, this message translates to:
  /// **'أم القرى، مكة المكرمة'**
  String get methodUmmAlQura;

  /// No description provided for @methodDubai.
  ///
  /// In ar, this message translates to:
  /// **'الإمارات (الهيئة العامة للشؤون الإسلامية والأوقاف)'**
  String get methodDubai;

  /// No description provided for @methodMoonsightingCommittee.
  ///
  /// In ar, this message translates to:
  /// **'لجنة رؤية الهلال'**
  String get methodMoonsightingCommittee;

  /// No description provided for @methodNorthAmerica.
  ///
  /// In ar, this message translates to:
  /// **'أمريكا الشمالية (ISNA)'**
  String get methodNorthAmerica;

  /// No description provided for @methodKuwait.
  ///
  /// In ar, this message translates to:
  /// **'الكويت'**
  String get methodKuwait;

  /// No description provided for @methodQatar.
  ///
  /// In ar, this message translates to:
  /// **'قطر'**
  String get methodQatar;

  /// No description provided for @methodSingapore.
  ///
  /// In ar, this message translates to:
  /// **'سنغافورة'**
  String get methodSingapore;

  /// No description provided for @methodTurkey.
  ///
  /// In ar, this message translates to:
  /// **'تركيا (رئاسة الشؤون الدينية)'**
  String get methodTurkey;

  /// No description provided for @methodTehran.
  ///
  /// In ar, this message translates to:
  /// **'معهد الجيوفيزياء، جامعة طهران'**
  String get methodTehran;

  /// No description provided for @prayerRefOfficial.
  ///
  /// In ar, this message translates to:
  /// **'مطابقة في الاختبارات لجدول من الجهة الرسمية'**
  String get prayerRefOfficial;

  /// No description provided for @prayerRefUnofficial.
  ///
  /// In ar, this message translates to:
  /// **'مطابقة في الاختبارات لجدول من مصدر غير رسمي'**
  String get prayerRefUnofficial;

  /// No description provided for @prayerRefNone.
  ///
  /// In ar, this message translates to:
  /// **'لا جدول مرجعي في الاختبارات: زوايا الطريقة المنشورة فقط'**
  String get prayerRefNone;

  /// No description provided for @prayerUmmAlQuraRamadanNote.
  ///
  /// In ar, this message translates to:
  /// **'العشاء بعد المغرب بـ 90 دقيقة. لا تُطبَّق تلقائيًا الـ 120 دقيقة في رمضان.'**
  String get prayerUmmAlQuraRamadanNote;

  /// No description provided for @asrStandard.
  ///
  /// In ar, this message translates to:
  /// **'الجمهور: ظل الشيء مثله'**
  String get asrStandard;

  /// No description provided for @asrHanafi.
  ///
  /// In ar, this message translates to:
  /// **'الحنفي: ظل الشيء مثلاه'**
  String get asrHanafi;

  /// No description provided for @prayerHighLatitude.
  ///
  /// In ar, this message translates to:
  /// **'خطوط العرض العالية'**
  String get prayerHighLatitude;

  /// No description provided for @prayerHighLatitudeHint.
  ///
  /// In ar, this message translates to:
  /// **'تحدّ الفجر والعشاء حين تطول الليالي أو لا تبلغ الشمس زاويتيهما.'**
  String get prayerHighLatitudeHint;

  /// No description provided for @highLatitudeAuto.
  ///
  /// In ar, this message translates to:
  /// **'تلقائي (موصى به)'**
  String get highLatitudeAuto;

  /// No description provided for @highLatitudeMiddle.
  ///
  /// In ar, this message translates to:
  /// **'نصف الليل'**
  String get highLatitudeMiddle;

  /// No description provided for @highLatitudeSeventh.
  ///
  /// In ar, this message translates to:
  /// **'سُبع الليل'**
  String get highLatitudeSeventh;

  /// No description provided for @highLatitudeTwilight.
  ///
  /// In ar, this message translates to:
  /// **'زاوية الشفق'**
  String get highLatitudeTwilight;

  /// No description provided for @prayerAdjustments.
  ///
  /// In ar, this message translates to:
  /// **'تعديلات بالدقائق'**
  String get prayerAdjustments;

  /// No description provided for @prayerAdjustmentsHint.
  ///
  /// In ar, this message translates to:
  /// **'من ‎-30 إلى +30 دقيقة لكل وقت.'**
  String get prayerAdjustmentsHint;

  /// No description provided for @prayerAdjustIncrease.
  ///
  /// In ar, this message translates to:
  /// **'زيادة دقيقة إلى {prayer}'**
  String prayerAdjustIncrease(String prayer);

  /// No description provided for @prayerAdjustDecrease.
  ///
  /// In ar, this message translates to:
  /// **'إنقاص دقيقة من {prayer}'**
  String prayerAdjustDecrease(String prayer);

  /// No description provided for @prayerAdjustValue.
  ///
  /// In ar, this message translates to:
  /// **'{prayer}: {minutes} دقيقة'**
  String prayerAdjustValue(String prayer, String minutes);

  /// No description provided for @locationLabelField.
  ///
  /// In ar, this message translates to:
  /// **'اسم الموقع (اختياري)'**
  String get locationLabelField;

  /// No description provided for @locationLatitude.
  ///
  /// In ar, this message translates to:
  /// **'خط العرض'**
  String get locationLatitude;

  /// No description provided for @locationLongitude.
  ///
  /// In ar, this message translates to:
  /// **'خط الطول'**
  String get locationLongitude;

  /// No description provided for @locationLatitudeHint.
  ///
  /// In ar, this message translates to:
  /// **'من ‎-90 إلى 90، والجنوب بالسالب'**
  String get locationLatitudeHint;

  /// No description provided for @locationLongitudeHint.
  ///
  /// In ar, this message translates to:
  /// **'من ‎-180 إلى 180، والغرب بالسالب'**
  String get locationLongitudeHint;

  /// No description provided for @locationTimeZone.
  ///
  /// In ar, this message translates to:
  /// **'المنطقة الزمنية للموقع'**
  String get locationTimeZone;

  /// No description provided for @locationTimeZoneHint.
  ///
  /// In ar, this message translates to:
  /// **'ابحث بالاسم، مثل Asia/Gaza'**
  String get locationTimeZoneHint;

  /// No description provided for @locationSave.
  ///
  /// In ar, this message translates to:
  /// **'اعتماد الموقع'**
  String get locationSave;

  /// No description provided for @locationClear.
  ///
  /// In ar, this message translates to:
  /// **'مسح الموقع'**
  String get locationClear;

  /// No description provided for @locationErrorLatitude.
  ///
  /// In ar, this message translates to:
  /// **'أدخل رقمًا بين ‎-90 و90'**
  String get locationErrorLatitude;

  /// No description provided for @locationErrorLongitude.
  ///
  /// In ar, this message translates to:
  /// **'أدخل رقمًا بين ‎-180 و180'**
  String get locationErrorLongitude;

  /// No description provided for @locationErrorTimeZone.
  ///
  /// In ar, this message translates to:
  /// **'اختر منطقة زمنية من القائمة'**
  String get locationErrorTimeZone;

  /// No description provided for @locationAccuracyNote.
  ///
  /// In ar, this message translates to:
  /// **'أدخل الإحداثيات بدقة: خطأ درجة واحدة في خط الطول يغيّر الأوقات نحو 4 دقائق.'**
  String get locationAccuracyNote;

  /// No description provided for @prayerReset.
  ///
  /// In ar, this message translates to:
  /// **'إعادة ضبط إعدادات المواقيت'**
  String get prayerReset;

  /// No description provided for @quranMeccan.
  ///
  /// In ar, this message translates to:
  /// **'مكية'**
  String get quranMeccan;

  /// No description provided for @quranMedinan.
  ///
  /// In ar, this message translates to:
  /// **'مدنية'**
  String get quranMedinan;

  /// No description provided for @quranSurahMeta.
  ///
  /// In ar, this message translates to:
  /// **'{place} · عدد الآيات: {count}'**
  String quranSurahMeta(String place, String count);

  /// No description provided for @quranSurahSemantics.
  ///
  /// In ar, this message translates to:
  /// **'سورة {name}، رقم {number}، {place}، عدد الآيات: {count}'**
  String quranSurahSemantics(
    String number,
    String name,
    String place,
    String count,
  );

  /// No description provided for @quranTextAwaitsFont.
  ///
  /// In ar, this message translates to:
  /// **'الفهرس من بيانات Tanzil. فتح السورة وعرض آياتها ينتظر اعتماد خط عثماني متخصص، فلا يُعرض النص القرآني بخط غير متخصص.'**
  String get quranTextAwaitsFont;

  /// No description provided for @quranSourceAttribution.
  ///
  /// In ar, this message translates to:
  /// **'نص القرآن الكريم وبياناته من مشروع Tanzil (tanzil.net)، الإصدار 1.1، برخصة CC BY 3.0، دون أي تعديل.'**
  String get quranSourceAttribution;

  /// No description provided for @quranOpenTanzil.
  ///
  /// In ar, this message translates to:
  /// **'افتح tanzil.net'**
  String get quranOpenTanzil;

  /// No description provided for @quranLoadFailedTitle.
  ///
  /// In ar, this message translates to:
  /// **'تعذّر تحميل نص المصحف'**
  String get quranLoadFailedTitle;

  /// No description provided for @quranLoadFailedBody.
  ///
  /// In ar, this message translates to:
  /// **'الملف لا يطابق المصدر الموثق أو تعذّرت قراءته، فلا يُعرض منه شيء.'**
  String get quranLoadFailedBody;

  /// No description provided for @quranAyahIdentity.
  ///
  /// In ar, this message translates to:
  /// **'سورة {surah}، الآية {ayah}'**
  String quranAyahIdentity(String surah, String ayah);

  /// No description provided for @quranAyahOf.
  ///
  /// In ar, this message translates to:
  /// **'الآية {ayah} من {count}'**
  String quranAyahOf(String ayah, String count);

  /// No description provided for @quranPrevAyah.
  ///
  /// In ar, this message translates to:
  /// **'الآية السابقة'**
  String get quranPrevAyah;

  /// No description provided for @quranNextAyah.
  ///
  /// In ar, this message translates to:
  /// **'الآية التالية'**
  String get quranNextAyah;

  /// No description provided for @quranChooseAyah.
  ///
  /// In ar, this message translates to:
  /// **'اختر الآية'**
  String get quranChooseAyah;

  /// No description provided for @quranAyahTextAwaitsFont.
  ///
  /// In ar, this message translates to:
  /// **'نص هذه الآية مضمّن ومتحقق من بصمته، ويظهر هنا حين يُعتمد خط المصحف العثماني.'**
  String get quranAyahTextAwaitsFont;

  /// No description provided for @quranSurahNotFound.
  ///
  /// In ar, this message translates to:
  /// **'السورة غير موجودة'**
  String get quranSurahNotFound;

  /// No description provided for @quranSurahNotFoundBody.
  ///
  /// In ar, this message translates to:
  /// **'رقم السورة في الرابط خارج 1–114.'**
  String get quranSurahNotFoundBody;

  /// No description provided for @quranContinueTitle.
  ///
  /// In ar, this message translates to:
  /// **'متابعة القراءة'**
  String get quranContinueTitle;

  /// No description provided for @quranContinueBody.
  ///
  /// In ar, this message translates to:
  /// **'سورة {surah}، الآية {ayah} — آخر موضع في هذه الجلسة، ولا يُحفظ بعد إغلاق التطبيق بعد.'**
  String quranContinueBody(String surah, String ayah);

  /// No description provided for @tafsirTitle.
  ///
  /// In ar, this message translates to:
  /// **'التفسير المختصر للآية {ref}'**
  String tafsirTitle(String ref);

  /// No description provided for @tafsirSourceName.
  ///
  /// In ar, this message translates to:
  /// **'المختصر في تفسير القرآن الكريم'**
  String get tafsirSourceName;

  /// No description provided for @tafsirPublisher.
  ///
  /// In ar, this message translates to:
  /// **'إصدار مركز تفسير للدراسات القرآنية'**
  String get tafsirPublisher;

  /// No description provided for @tafsirNotBundled.
  ///
  /// In ar, this message translates to:
  /// **'لم يثبت بعد ترخيص يسمح بتضمين نص هذا التفسير في التطبيق، فلا يُعرض منه شيء هنا. يمكنك الرجوع إلى تفسير الآية في الموقع الرسمي للمركز.'**
  String get tafsirNotBundled;

  /// No description provided for @tafsirOpenOfficial.
  ///
  /// In ar, this message translates to:
  /// **'افتح الموقع الرسمي'**
  String get tafsirOpenOfficial;

  /// No description provided for @recitationTitle.
  ///
  /// In ar, this message translates to:
  /// **'الاستماع'**
  String get recitationTitle;

  /// No description provided for @recitationUnavailable.
  ///
  /// In ar, this message translates to:
  /// **'المشغل جاهز، لكن التلاوات غير متاحة بعد: لم يثبت مصدر تسجيلات يسمح باستخدامها داخل التطبيق.'**
  String get recitationUnavailable;

  /// No description provided for @recitationMurattal.
  ///
  /// In ar, this message translates to:
  /// **'مرتل'**
  String get recitationMurattal;

  /// No description provided for @recitationMujawwad.
  ///
  /// In ar, this message translates to:
  /// **'مجود'**
  String get recitationMujawwad;

  /// No description provided for @recitationMuallim.
  ///
  /// In ar, this message translates to:
  /// **'معلم'**
  String get recitationMuallim;

  /// No description provided for @recitationSource.
  ///
  /// In ar, this message translates to:
  /// **'{riwaya} · {style} · المصدر: {source}'**
  String recitationSource(String riwaya, String style, String source);

  /// No description provided for @recitationSurahUnavailable.
  ///
  /// In ar, this message translates to:
  /// **'هذه السورة غير متاحة بصوت هذا القارئ في المصدر.'**
  String get recitationSurahUnavailable;

  /// No description provided for @recitationAyahRepeat.
  ///
  /// In ar, this message translates to:
  /// **'تكرار الآية'**
  String get recitationAyahRepeat;

  /// No description provided for @recitationRangeRepeat.
  ///
  /// In ar, this message translates to:
  /// **'تكرار المقطع'**
  String get recitationRangeRepeat;

  /// No description provided for @recitationPlayAyah.
  ///
  /// In ar, this message translates to:
  /// **'استمع للآية'**
  String get recitationPlayAyah;

  /// No description provided for @recitationPlayFromHere.
  ///
  /// In ar, this message translates to:
  /// **'من هذه الآية إلى آخر السورة'**
  String get recitationPlayFromHere;

  /// No description provided for @recitationNowPlaying.
  ///
  /// In ar, this message translates to:
  /// **'تُتلى الآن: الآية {ref}'**
  String recitationNowPlaying(String ref);

  /// No description provided for @recitationLoadFailed.
  ///
  /// In ar, this message translates to:
  /// **'تعذّر تحميل التسجيل.'**
  String get recitationLoadFailed;

  /// No description provided for @recitationInterrupted.
  ///
  /// In ar, this message translates to:
  /// **'انقطع التشغيل.'**
  String get recitationInterrupted;

  /// No description provided for @recitationRetry.
  ///
  /// In ar, this message translates to:
  /// **'إعادة المحاولة'**
  String get recitationRetry;

  /// No description provided for @recitationPause.
  ///
  /// In ar, this message translates to:
  /// **'إيقاف مؤقت'**
  String get recitationPause;

  /// No description provided for @recitationResume.
  ///
  /// In ar, this message translates to:
  /// **'متابعة'**
  String get recitationResume;

  /// No description provided for @recitationStop.
  ///
  /// In ar, this message translates to:
  /// **'إيقاف'**
  String get recitationStop;

  /// No description provided for @recitationPlaySurah.
  ///
  /// In ar, this message translates to:
  /// **'السورة كاملة'**
  String get recitationPlaySurah;

  /// No description provided for @recitationNowPlayingSurah.
  ///
  /// In ar, this message translates to:
  /// **'تُتلى الآن: السورة {surah} كاملة، دون تحديد الآية (لا توقيتات موثقة لها)'**
  String recitationNowPlayingSurah(String surah);

  /// No description provided for @recitationTimingsUnavailable.
  ///
  /// In ar, this message translates to:
  /// **'تعذّر جلب توقيتات الآيات من المصدر، فلا يمكن البدء من آية أو تكرارها الآن. يمكنك تشغيل السورة كاملة أو إعادة المحاولة.'**
  String get recitationTimingsUnavailable;

  /// No description provided for @recitationOpenSource.
  ///
  /// In ar, this message translates to:
  /// **'صفحة القارئ في المصدر'**
  String get recitationOpenSource;

  /// No description provided for @recitationVolume.
  ///
  /// In ar, this message translates to:
  /// **'مستوى الصوت'**
  String get recitationVolume;

  /// No description provided for @isnadTitle.
  ///
  /// In ar, this message translates to:
  /// **'شجرة الأسانيد ومداراتها'**
  String get isnadTitle;

  /// No description provided for @isnadCardDesc.
  ///
  /// In ar, this message translates to:
  /// **'طرق الحديث ورواتها ومدار الأسانيد، بإدخال موثق ومراجعة شرعية.'**
  String get isnadCardDesc;

  /// No description provided for @isnadSearchHint.
  ///
  /// In ar, this message translates to:
  /// **'ابحث في المتن أو الرواة أو المصادر'**
  String get isnadSearchHint;

  /// No description provided for @isnadModeMatn.
  ///
  /// In ar, this message translates to:
  /// **'المتن'**
  String get isnadModeMatn;

  /// No description provided for @isnadModeNarrator.
  ///
  /// In ar, this message translates to:
  /// **'الراوي'**
  String get isnadModeNarrator;

  /// No description provided for @isnadModeSource.
  ///
  /// In ar, this message translates to:
  /// **'المصدر'**
  String get isnadModeSource;

  /// No description provided for @isnadEmptyTitle.
  ///
  /// In ar, this message translates to:
  /// **'لا أحاديث بعد'**
  String get isnadEmptyTitle;

  /// No description provided for @isnadEmptyMessage.
  ///
  /// In ar, this message translates to:
  /// **'أضف حديثًا بمتنه كما في مصدره، ثم أضف طرقه كما وردت في المصادر. لا يظهر هنا شيء لم يُدخل ويوثق.'**
  String get isnadEmptyMessage;

  /// No description provided for @isnadNoResults.
  ///
  /// In ar, this message translates to:
  /// **'لا نتائج'**
  String get isnadNoResults;

  /// No description provided for @isnadAddHadith.
  ///
  /// In ar, this message translates to:
  /// **'إضافة حديث'**
  String get isnadAddHadith;

  /// No description provided for @isnadAddIsnad.
  ///
  /// In ar, this message translates to:
  /// **'إضافة طريق'**
  String get isnadAddIsnad;

  /// No description provided for @isnadAddNarrator.
  ///
  /// In ar, this message translates to:
  /// **'إضافة راوٍ'**
  String get isnadAddNarrator;

  /// No description provided for @isnadAddSource.
  ///
  /// In ar, this message translates to:
  /// **'إضافة مصدر'**
  String get isnadAddSource;

  /// No description provided for @isnadAddMadar.
  ///
  /// In ar, this message translates to:
  /// **'توثيق مدار'**
  String get isnadAddMadar;

  /// No description provided for @isnadTabRoutes.
  ///
  /// In ar, this message translates to:
  /// **'الطرق'**
  String get isnadTabRoutes;

  /// No description provided for @isnadTabNetwork.
  ///
  /// In ar, this message translates to:
  /// **'الشبكة'**
  String get isnadTabNetwork;

  /// No description provided for @isnadTabMadar.
  ///
  /// In ar, this message translates to:
  /// **'المدار'**
  String get isnadTabMadar;

  /// No description provided for @isnadRouteN.
  ///
  /// In ar, this message translates to:
  /// **'الطريق {n}'**
  String isnadRouteN(int n);

  /// No description provided for @isnadRawText.
  ///
  /// In ar, this message translates to:
  /// **'نص الإسناد كما في المصدر'**
  String get isnadRawText;

  /// No description provided for @isnadVolume.
  ///
  /// In ar, this message translates to:
  /// **'الجزء'**
  String get isnadVolume;

  /// No description provided for @isnadPage.
  ///
  /// In ar, this message translates to:
  /// **'الصفحة'**
  String get isnadPage;

  /// No description provided for @isnadNumber.
  ///
  /// In ar, this message translates to:
  /// **'الرقم'**
  String get isnadNumber;

  /// No description provided for @isnadEdition.
  ///
  /// In ar, this message translates to:
  /// **'الطبعة'**
  String get isnadEdition;

  /// No description provided for @isnadUnlinked.
  ///
  /// In ar, this message translates to:
  /// **'غير مربوط بهوية راوٍ'**
  String get isnadUnlinked;

  /// No description provided for @isnadShared.
  ///
  /// In ar, this message translates to:
  /// **'الرواة المشتركون'**
  String get isnadShared;

  /// No description provided for @isnadConvergence.
  ///
  /// In ar, this message translates to:
  /// **'نقاط الالتقاء'**
  String get isnadConvergence;

  /// No description provided for @isnadLevel.
  ///
  /// In ar, this message translates to:
  /// **'المستوى {n} من آخر الإسناد'**
  String isnadLevel(int n);

  /// No description provided for @isnadNetworkNote.
  ///
  /// In ar, this message translates to:
  /// **'تجتمع الطرق في الشبكة بهوية الراوي المحررة فقط؛ الأسماء غير المربوطة تبقى منفصلة ولو تشابهت.'**
  String get isnadNetworkNote;

  /// No description provided for @isnadMadarDocumented.
  ///
  /// In ar, this message translates to:
  /// **'مدارات موثقة'**
  String get isnadMadarDocumented;

  /// No description provided for @isnadMadarCandidates.
  ///
  /// In ar, this message translates to:
  /// **'مرشحون آليًا'**
  String get isnadMadarCandidates;

  /// No description provided for @isnadAutomatedBadge.
  ///
  /// In ar, this message translates to:
  /// **'اقتراح آلي — غير معتمد'**
  String get isnadAutomatedBadge;

  /// No description provided for @isnadCandidateStats.
  ///
  /// In ar, this message translates to:
  /// **'{routes} طرق · {students} تلاميذ'**
  String isnadCandidateStats(int routes, int students);

  /// No description provided for @isnadBranches.
  ///
  /// In ar, this message translates to:
  /// **'الرواة عن المدار'**
  String get isnadBranches;

  /// No description provided for @isnadBranchRoutes.
  ///
  /// In ar, this message translates to:
  /// **'{n} طرق'**
  String isnadBranchRoutes(int n);

  /// No description provided for @isnadMutabaat.
  ///
  /// In ar, this message translates to:
  /// **'متابعات مقترحة'**
  String get isnadMutabaat;

  /// No description provided for @isnadShawahid.
  ///
  /// In ar, this message translates to:
  /// **'شواهد مقترحة'**
  String get isnadShawahid;

  /// No description provided for @isnadRelations.
  ///
  /// In ar, this message translates to:
  /// **'متابعات وشواهد موثقة'**
  String get isnadRelations;

  /// No description provided for @isnadNoGradeNote.
  ///
  /// In ar, this message translates to:
  /// **'اجتماع الطرق أو كثرتها لا يعني حكمًا على الحديث. الحكم يُنقل عن أهل العلم بعزوه.'**
  String get isnadNoGradeNote;

  /// No description provided for @isnadRationale.
  ///
  /// In ar, this message translates to:
  /// **'وجه اختيار المدار'**
  String get isnadRationale;

  /// No description provided for @isnadCriticQuote.
  ///
  /// In ar, this message translates to:
  /// **'قول الناقد كما في مصدره'**
  String get isnadCriticQuote;

  /// No description provided for @isnadStatusDraft.
  ///
  /// In ar, this message translates to:
  /// **'مسودة'**
  String get isnadStatusDraft;

  /// No description provided for @isnadStatusInReview.
  ///
  /// In ar, this message translates to:
  /// **'قيد المراجعة'**
  String get isnadStatusInReview;

  /// No description provided for @isnadStatusApproved.
  ///
  /// In ar, this message translates to:
  /// **'معتمد'**
  String get isnadStatusApproved;

  /// No description provided for @isnadStatusRejected.
  ///
  /// In ar, this message translates to:
  /// **'مردود'**
  String get isnadStatusRejected;

  /// No description provided for @isnadProvTransmitted.
  ///
  /// In ar, this message translates to:
  /// **'منقول'**
  String get isnadProvTransmitted;

  /// No description provided for @isnadProvAutomated.
  ///
  /// In ar, this message translates to:
  /// **'آلي'**
  String get isnadProvAutomated;

  /// No description provided for @isnadProvEditorial.
  ///
  /// In ar, this message translates to:
  /// **'تحرير علمي'**
  String get isnadProvEditorial;

  /// No description provided for @isnadSubmit.
  ///
  /// In ar, this message translates to:
  /// **'إرسال للمراجعة'**
  String get isnadSubmit;

  /// No description provided for @isnadShaykhs.
  ///
  /// In ar, this message translates to:
  /// **'شيوخه في الأسانيد'**
  String get isnadShaykhs;

  /// No description provided for @isnadStudents.
  ///
  /// In ar, this message translates to:
  /// **'تلاميذه في الأسانيد'**
  String get isnadStudents;

  /// No description provided for @isnadBio.
  ///
  /// In ar, this message translates to:
  /// **'الترجمة'**
  String get isnadBio;

  /// No description provided for @isnadKunya.
  ///
  /// In ar, this message translates to:
  /// **'الكنية'**
  String get isnadKunya;

  /// No description provided for @isnadNisba.
  ///
  /// In ar, this message translates to:
  /// **'النسبة'**
  String get isnadNisba;

  /// No description provided for @isnadTabaqa.
  ///
  /// In ar, this message translates to:
  /// **'الطبقة'**
  String get isnadTabaqa;

  /// No description provided for @isnadDeathAh.
  ///
  /// In ar, this message translates to:
  /// **'سنة الوفاة (هـ)'**
  String get isnadDeathAh;

  /// No description provided for @isnadName.
  ///
  /// In ar, this message translates to:
  /// **'الاسم'**
  String get isnadName;

  /// No description provided for @isnadHadithTitle.
  ///
  /// In ar, this message translates to:
  /// **'العنوان'**
  String get isnadHadithTitle;

  /// No description provided for @isnadMatn.
  ///
  /// In ar, this message translates to:
  /// **'المتن كما في المصدر'**
  String get isnadMatn;

  /// No description provided for @isnadRouteMatn.
  ///
  /// In ar, this message translates to:
  /// **'لفظ هذا الطريق'**
  String get isnadRouteMatn;

  /// No description provided for @isnadSourceTitle.
  ///
  /// In ar, this message translates to:
  /// **'عنوان الكتاب'**
  String get isnadSourceTitle;

  /// No description provided for @isnadAuthor.
  ///
  /// In ar, this message translates to:
  /// **'المؤلف'**
  String get isnadAuthor;

  /// No description provided for @isnadPublisher.
  ///
  /// In ar, this message translates to:
  /// **'الناشر'**
  String get isnadPublisher;

  /// No description provided for @isnadSource.
  ///
  /// In ar, this message translates to:
  /// **'المصدر'**
  String get isnadSource;

  /// No description provided for @isnadNoSources.
  ///
  /// In ar, this message translates to:
  /// **'أضف مصدرًا أولًا'**
  String get isnadNoSources;

  /// No description provided for @isnadSuggestChain.
  ///
  /// In ar, this message translates to:
  /// **'اقتراح تقسيم الرواة'**
  String get isnadSuggestChain;

  /// No description provided for @isnadSuggestNote.
  ///
  /// In ar, this message translates to:
  /// **'اقتراح آلي من صيغ الأداء. راجع كل حلقة، واربطها بهوية راوٍ أو اتركها غير مربوطة.'**
  String get isnadSuggestNote;

  /// No description provided for @isnadAddLink.
  ///
  /// In ar, this message translates to:
  /// **'إضافة حلقة'**
  String get isnadAddLink;

  /// No description provided for @isnadForm.
  ///
  /// In ar, this message translates to:
  /// **'صيغة الأداء'**
  String get isnadForm;

  /// No description provided for @isnadLinkNarrator.
  ///
  /// In ar, this message translates to:
  /// **'ربط بهوية راوٍ'**
  String get isnadLinkNarrator;

  /// No description provided for @isnadUnlink.
  ///
  /// In ar, this message translates to:
  /// **'إلغاء الربط'**
  String get isnadUnlink;

  /// No description provided for @isnadRemove.
  ///
  /// In ar, this message translates to:
  /// **'حذف'**
  String get isnadRemove;

  /// No description provided for @isnadChooseNarrator.
  ///
  /// In ar, this message translates to:
  /// **'اختر الراوي'**
  String get isnadChooseNarrator;

  /// No description provided for @isnadSave.
  ///
  /// In ar, this message translates to:
  /// **'حفظ'**
  String get isnadSave;

  /// No description provided for @isnadRequired.
  ///
  /// In ar, this message translates to:
  /// **'مطلوب'**
  String get isnadRequired;

  /// No description provided for @isnadSaved.
  ///
  /// In ar, this message translates to:
  /// **'حُفظ مسودة'**
  String get isnadSaved;

  /// No description provided for @isnadBioNeedsSource.
  ///
  /// In ar, this message translates to:
  /// **'الترجمة تحتاج مصدرها'**
  String get isnadBioNeedsSource;

  /// No description provided for @isnadSaveFailed.
  ///
  /// In ar, this message translates to:
  /// **'تعذّر الحفظ: {error}'**
  String isnadSaveFailed(String error);

  /// No description provided for @isnadSelectedShared.
  ///
  /// In ar, this message translates to:
  /// **'المشترك بين الطرق المحددة'**
  String get isnadSelectedShared;

  /// No description provided for @isnadPairHadiths.
  ///
  /// In ar, this message translates to:
  /// **'أحاديث بينهما رواية مباشرة'**
  String get isnadPairHadiths;

  /// No description provided for @isnadOpenNarrator.
  ///
  /// In ar, this message translates to:
  /// **'صفحة الراوي'**
  String get isnadOpenNarrator;

  /// No description provided for @isnadHadithsAsNarrator.
  ///
  /// In ar, this message translates to:
  /// **'أحاديثه'**
  String get isnadHadithsAsNarrator;

  /// No description provided for @isnadHadithsAsSahabi.
  ///
  /// In ar, this message translates to:
  /// **'أحاديثه في آخر الإسناد'**
  String get isnadHadithsAsSahabi;

  /// No description provided for @isnadHadithsAsMadar.
  ///
  /// In ar, this message translates to:
  /// **'أحاديث هو مدارها'**
  String get isnadHadithsAsMadar;

  /// No description provided for @isnadMergedInto.
  ///
  /// In ar, this message translates to:
  /// **'دُمج هذا السجل في راوٍ آخر'**
  String get isnadMergedInto;

  /// No description provided for @isnadNone.
  ///
  /// In ar, this message translates to:
  /// **'لا شيء بعد'**
  String get isnadNone;

  /// No description provided for @isnadNotFound.
  ///
  /// In ar, this message translates to:
  /// **'لم يُعثر على السجل'**
  String get isnadNotFound;

  /// No description provided for @accountTitle.
  ///
  /// In ar, this message translates to:
  /// **'الحساب والمزامنة'**
  String get accountTitle;

  /// No description provided for @accountSubtitle.
  ///
  /// In ar, this message translates to:
  /// **'حفظ بياناتك في حسابك ومزامنتها بين الأجهزة'**
  String get accountSubtitle;

  /// No description provided for @accountLocalOnly.
  ///
  /// In ar, this message translates to:
  /// **'هذه النسخة محلية بالكامل: بياناتك على هذا الجهاز فقط، ولم يُربط التطبيق بخادم. تُتاح الحسابات والمزامنة في نسخة مُعدة للاتصال.'**
  String get accountLocalOnly;

  /// No description provided for @accountGuestNote.
  ///
  /// In ar, this message translates to:
  /// **'أنت تستخدم التطبيق ضيفًا. عند الدخول أو إنشاء حساب تنتقل بياناتك الحالية على هذا الجهاز (العلامات والملاحظات والخطط ومسودات الأسانيد) إلى حسابك، ولا يضيع منها شيء.'**
  String get accountGuestNote;

  /// No description provided for @accountEmail.
  ///
  /// In ar, this message translates to:
  /// **'البريد الإلكتروني'**
  String get accountEmail;

  /// No description provided for @accountPassword.
  ///
  /// In ar, this message translates to:
  /// **'كلمة المرور (8 أحرف على الأقل)'**
  String get accountPassword;

  /// No description provided for @accountSignIn.
  ///
  /// In ar, this message translates to:
  /// **'الدخول'**
  String get accountSignIn;

  /// No description provided for @accountSignUp.
  ///
  /// In ar, this message translates to:
  /// **'إنشاء حساب'**
  String get accountSignUp;

  /// No description provided for @accountInvalidInput.
  ///
  /// In ar, this message translates to:
  /// **'أدخل بريدًا صحيحًا وكلمة مرور من 8 أحرف على الأقل.'**
  String get accountInvalidInput;

  /// No description provided for @accountConfirmEmail.
  ///
  /// In ar, this message translates to:
  /// **'أُنشئ الحساب. افتح رسالة التأكيد في بريدك، ثم ادخل.'**
  String get accountConfirmEmail;

  /// No description provided for @accountOffline.
  ///
  /// In ar, this message translates to:
  /// **'لا اتصال بالإنترنت. بياناتك محفوظة على الجهاز؛ حاول الدخول عند عودة الاتصال.'**
  String get accountOffline;

  /// No description provided for @accountRejected.
  ///
  /// In ar, this message translates to:
  /// **'تعذر الدخول: البريد أو كلمة المرور غير صحيحة، أو الحساب غير مؤكد.'**
  String get accountRejected;

  /// No description provided for @accountFailed.
  ///
  /// In ar, this message translates to:
  /// **'تعذر الاتصال بالخادم. حاول لاحقًا.'**
  String get accountFailed;

  /// No description provided for @accountSignedIn.
  ///
  /// In ar, this message translates to:
  /// **'داخل بحسابك'**
  String get accountSignedIn;

  /// No description provided for @accountSyncNow.
  ///
  /// In ar, this message translates to:
  /// **'زامن الآن'**
  String get accountSyncNow;

  /// No description provided for @accountSyncIdle.
  ///
  /// In ar, this message translates to:
  /// **'لم تجرِ مزامنة بعد في هذه الجلسة'**
  String get accountSyncIdle;

  /// No description provided for @accountSyncDone.
  ///
  /// In ar, this message translates to:
  /// **'تمت المزامنة'**
  String get accountSyncDone;

  /// No description provided for @accountSyncOffline.
  ///
  /// In ar, this message translates to:
  /// **'دون اتصال: التغييرات محفوظة على الجهاز وتُرسل عند عودة الاتصال'**
  String get accountSyncOffline;

  /// No description provided for @accountSyncFailed.
  ///
  /// In ar, this message translates to:
  /// **'تعذرت المزامنة هذه المرة؛ التغييرات محفوظة وستُعاد المحاولة'**
  String get accountSyncFailed;

  /// No description provided for @accountSyncCounts.
  ///
  /// In ar, this message translates to:
  /// **'أُرسل {pushed}، ووصل {pulled}، وينتظر {pending}'**
  String accountSyncCounts(int pushed, int pulled, int pending);

  /// No description provided for @accountSignOut.
  ///
  /// In ar, this message translates to:
  /// **'الخروج'**
  String get accountSignOut;

  /// No description provided for @accountSignOutNote.
  ///
  /// In ar, this message translates to:
  /// **'بعد الخروج تبقى بيانات حسابك على الجهاز معزولة ولا يراها الضيف، وتعود عند الدخول مرة أخرى.'**
  String get accountSignOutNote;

  /// No description provided for @isnadImportTitle.
  ///
  /// In ar, this message translates to:
  /// **'استيراد من ملف'**
  String get isnadImportTitle;

  /// No description provided for @isnadImportIntro.
  ///
  /// In ar, this message translates to:
  /// **'الصق ملف الاستيراد بصيغة JSON الموثقة في docs/IMPORT.md. يُفحص الملف أولًا، ثم يُحفظ كله مسودات أو لا يُحفظ منه شيء. لا يُعتمد شيء هنا: المسودات تُراجع وتُصحح ثم تُرسل للمراجعة الشرعية.'**
  String get isnadImportIntro;

  /// No description provided for @isnadImportPaste.
  ///
  /// In ar, this message translates to:
  /// **'نص ملف الاستيراد'**
  String get isnadImportPaste;

  /// No description provided for @isnadImportCheck.
  ///
  /// In ar, this message translates to:
  /// **'افحص الملف'**
  String get isnadImportCheck;

  /// No description provided for @isnadImportReady.
  ///
  /// In ar, this message translates to:
  /// **'الملف سليم: جاهز للحفظ مسودات'**
  String get isnadImportReady;

  /// No description provided for @isnadImportBlocked.
  ///
  /// In ar, this message translates to:
  /// **'في الملف أخطاء: لن يُحفظ منه شيء حتى تُصحح'**
  String get isnadImportBlocked;

  /// No description provided for @isnadImportCounts.
  ///
  /// In ar, this message translates to:
  /// **'المصادر {sources}، الرواة {narrators}، الأحاديث {hadiths}، الطرق {isnads}؛ المجموع {total}'**
  String isnadImportCounts(
    int sources,
    int narrators,
    int hadiths,
    int isnads,
    int total,
  );

  /// No description provided for @isnadImportApply.
  ///
  /// In ar, this message translates to:
  /// **'احفظ مسودات'**
  String get isnadImportApply;

  /// No description provided for @isnadImportDone.
  ///
  /// In ar, this message translates to:
  /// **'حُفظ {n} سجلًا مسودات. راجعها ثم أرسلها للمراجعة.'**
  String isnadImportDone(int n);

  /// No description provided for @isnadImportFailed.
  ///
  /// In ar, this message translates to:
  /// **'لم يُحفظ شيء: {error}'**
  String isnadImportFailed(String error);

  /// No description provided for @libTitle.
  ///
  /// In ar, this message translates to:
  /// **'المكتبة المركزية'**
  String get libTitle;

  /// No description provided for @libIntro.
  ///
  /// In ar, this message translates to:
  /// **'بحث واحد في مصادر العلوم الشرعية. تظهر نتائج كل مصدر منفصلة بحالتها ومصدرها، ولا يُدمج نص مع غيره.'**
  String get libIntro;

  /// No description provided for @libQuery.
  ///
  /// In ar, this message translates to:
  /// **'عبارة البحث'**
  String get libQuery;

  /// No description provided for @libSearch.
  ///
  /// In ar, this message translates to:
  /// **'ابحث'**
  String get libSearch;

  /// No description provided for @libFilters.
  ///
  /// In ar, this message translates to:
  /// **'عوامل التصفية'**
  String get libFilters;

  /// No description provided for @libFilterScience.
  ///
  /// In ar, this message translates to:
  /// **'العلم'**
  String get libFilterScience;

  /// No description provided for @libFilterSourceType.
  ///
  /// In ar, this message translates to:
  /// **'نوع المصدر'**
  String get libFilterSourceType;

  /// No description provided for @libFilterMaterial.
  ///
  /// In ar, this message translates to:
  /// **'نوع المادة'**
  String get libFilterMaterial;

  /// No description provided for @libFilterDocumentation.
  ///
  /// In ar, this message translates to:
  /// **'درجة التوثيق'**
  String get libFilterDocumentation;

  /// No description provided for @libFilterBook.
  ///
  /// In ar, this message translates to:
  /// **'الكتاب'**
  String get libFilterBook;

  /// No description provided for @libFilterAuthor.
  ///
  /// In ar, this message translates to:
  /// **'المؤلف'**
  String get libFilterAuthor;

  /// No description provided for @libFilterEdition.
  ///
  /// In ar, this message translates to:
  /// **'الطبعة'**
  String get libFilterEdition;

  /// No description provided for @libFilterDeath.
  ///
  /// In ar, this message translates to:
  /// **'الوفاة قبل سنة (هـ)'**
  String get libFilterDeath;

  /// No description provided for @libSeparateNote.
  ///
  /// In ar, this message translates to:
  /// **'النتائج مفصولة بحسب المصدر. المكتبات الخارجية تُفتح في المتصفح ولا يُنسخ منها شيء.'**
  String get libSeparateNote;

  /// No description provided for @libFilteredOut.
  ///
  /// In ar, this message translates to:
  /// **'لا نتيجة تطابق عوامل التصفية.'**
  String get libFilteredOut;

  /// No description provided for @libOpenSearch.
  ///
  /// In ar, this message translates to:
  /// **'افتح البحث في الموقع'**
  String get libOpenSearch;

  /// No description provided for @libOpenSite.
  ///
  /// In ar, this message translates to:
  /// **'افتح الموقع الرسمي'**
  String get libOpenSite;

  /// No description provided for @libCopyPhrase.
  ///
  /// In ar, this message translates to:
  /// **'انسخ العبارة'**
  String get libCopyPhrase;

  /// No description provided for @libOpenInApp.
  ///
  /// In ar, this message translates to:
  /// **'افتح في التطبيق'**
  String get libOpenInApp;

  /// No description provided for @libSelectForCompare.
  ///
  /// In ar, this message translates to:
  /// **'اختر للمقارنة'**
  String get libSelectForCompare;

  /// No description provided for @libCompare.
  ///
  /// In ar, this message translates to:
  /// **'قارن {count} نصوص'**
  String libCompare(int count);

  /// No description provided for @libComparison.
  ///
  /// In ar, this message translates to:
  /// **'المقارنة'**
  String get libComparison;

  /// No description provided for @libComparisonNote.
  ///
  /// In ar, this message translates to:
  /// **'كل نص بمصدره كما هو. المقارنة عرض فقط، ولا ترجيح آليًا بين النصوص.'**
  String get libComparisonNote;

  /// No description provided for @libBook.
  ///
  /// In ar, this message translates to:
  /// **'الكتاب'**
  String get libBook;

  /// No description provided for @libAuthor.
  ///
  /// In ar, this message translates to:
  /// **'المؤلف'**
  String get libAuthor;

  /// No description provided for @libEdition.
  ///
  /// In ar, this message translates to:
  /// **'الطبعة'**
  String get libEdition;

  /// No description provided for @libVolume.
  ///
  /// In ar, this message translates to:
  /// **'الجزء'**
  String get libVolume;

  /// No description provided for @libPage.
  ///
  /// In ar, this message translates to:
  /// **'الصفحة'**
  String get libPage;

  /// No description provided for @libPosition.
  ///
  /// In ar, this message translates to:
  /// **'الموضع'**
  String get libPosition;

  /// No description provided for @libSourceLink.
  ///
  /// In ar, this message translates to:
  /// **'رابط المصدر'**
  String get libSourceLink;

  /// No description provided for @libNotStated.
  ///
  /// In ar, this message translates to:
  /// **'غير مذكور في المصدر'**
  String get libNotStated;

  /// No description provided for @libRegistry.
  ///
  /// In ar, this message translates to:
  /// **'سجل المكتبات'**
  String get libRegistry;

  /// No description provided for @libRegistryIntro.
  ///
  /// In ar, this message translates to:
  /// **'كل مصدر بحالة تكامل موثقة وتاريخ آخر تحقق. المتصل هو ما نجح فيه بحث حقيقي فقط.'**
  String get libRegistryIntro;

  /// No description provided for @libEntries.
  ///
  /// In ar, this message translates to:
  /// **'{count} مدخلات'**
  String libEntries(int count);

  /// No description provided for @libLastVerified.
  ///
  /// In ar, this message translates to:
  /// **'آخر تحقق'**
  String get libLastVerified;

  /// No description provided for @libHeldBy.
  ///
  /// In ar, this message translates to:
  /// **'يوجد في:'**
  String get libHeldBy;

  /// No description provided for @libCatHadith.
  ///
  /// In ar, this message translates to:
  /// **'الحديث والسنة'**
  String get libCatHadith;

  /// No description provided for @libCatQuran.
  ///
  /// In ar, this message translates to:
  /// **'القرآن والتفسير'**
  String get libCatQuran;

  /// No description provided for @libCatFiqh.
  ///
  /// In ar, this message translates to:
  /// **'الفقه وأصوله'**
  String get libCatFiqh;

  /// No description provided for @libCatAqidah.
  ///
  /// In ar, this message translates to:
  /// **'العقيدة والفرق'**
  String get libCatAqidah;

  /// No description provided for @libCatRijal.
  ///
  /// In ar, this message translates to:
  /// **'الرجال والتراجم'**
  String get libCatRijal;

  /// No description provided for @libCatLugha.
  ///
  /// In ar, this message translates to:
  /// **'اللغة العربية'**
  String get libCatLugha;

  /// No description provided for @libCatTarikh.
  ///
  /// In ar, this message translates to:
  /// **'التاريخ والسيرة'**
  String get libCatTarikh;

  /// No description provided for @libCatManuscripts.
  ///
  /// In ar, this message translates to:
  /// **'المخطوطات'**
  String get libCatManuscripts;

  /// No description provided for @libCatGeneral.
  ///
  /// In ar, this message translates to:
  /// **'المكتبات العامة'**
  String get libCatGeneral;

  /// No description provided for @libStatusConnected.
  ///
  /// In ar, this message translates to:
  /// **'متصل'**
  String get libStatusConnected;

  /// No description provided for @libStatusNeedsKey.
  ///
  /// In ar, this message translates to:
  /// **'واجهة موثقة تنتظر المفتاح'**
  String get libStatusNeedsKey;

  /// No description provided for @libStatusMcp.
  ///
  /// In ar, this message translates to:
  /// **'MCP موثق'**
  String get libStatusMcp;

  /// No description provided for @libStatusExternal.
  ///
  /// In ar, this message translates to:
  /// **'رابط بحث خارجي'**
  String get libStatusExternal;

  /// No description provided for @libStatusCatalog.
  ///
  /// In ar, this message translates to:
  /// **'فهرسة فقط'**
  String get libStatusCatalog;

  /// No description provided for @libStatusRights.
  ///
  /// In ar, this message translates to:
  /// **'يحتاج موافقة حقوقية'**
  String get libStatusRights;

  /// No description provided for @libStatusStudy.
  ///
  /// In ar, this message translates to:
  /// **'قيد الدراسة'**
  String get libStatusStudy;

  /// No description provided for @libStateOk.
  ///
  /// In ar, this message translates to:
  /// **'نتائج'**
  String get libStateOk;

  /// No description provided for @libStateEmpty.
  ///
  /// In ar, this message translates to:
  /// **'لا نتائج'**
  String get libStateEmpty;

  /// No description provided for @libStateOffline.
  ///
  /// In ar, this message translates to:
  /// **'لا اتصال'**
  String get libStateOffline;

  /// No description provided for @libStateFailed.
  ///
  /// In ar, this message translates to:
  /// **'تعذر البحث'**
  String get libStateFailed;

  /// No description provided for @libStateTimedOut.
  ///
  /// In ar, this message translates to:
  /// **'انتهت المهلة'**
  String get libStateTimedOut;

  /// No description provided for @libStateNeedsKey.
  ///
  /// In ar, this message translates to:
  /// **'ينتظر المفتاح على الخادم'**
  String get libStateNeedsKey;

  /// No description provided for @libStateNeedsAccount.
  ///
  /// In ar, this message translates to:
  /// **'سجّل الدخول أولًا'**
  String get libStateNeedsAccount;

  /// No description provided for @libStateExternal.
  ///
  /// In ar, this message translates to:
  /// **'رابط خارجي'**
  String get libStateExternal;

  /// No description provided for @libStateRights.
  ///
  /// In ar, this message translates to:
  /// **'ينتظر الموافقة'**
  String get libStateRights;

  /// No description provided for @libStateNotLinked.
  ///
  /// In ar, this message translates to:
  /// **'العنوان لم يُتحقق منه'**
  String get libStateNotLinked;

  /// No description provided for @libProvTransmitted.
  ///
  /// In ar, this message translates to:
  /// **'منقول'**
  String get libProvTransmitted;

  /// No description provided for @libProvUser.
  ///
  /// In ar, this message translates to:
  /// **'توثيق المستخدم'**
  String get libProvUser;

  /// No description provided for @libProvAutomated.
  ///
  /// In ar, this message translates to:
  /// **'آلي'**
  String get libProvAutomated;

  /// No description provided for @libDocVerified.
  ///
  /// In ar, this message translates to:
  /// **'نص موثق'**
  String get libDocVerified;

  /// No description provided for @libDocApproved.
  ///
  /// In ar, this message translates to:
  /// **'معتمد'**
  String get libDocApproved;

  /// No description provided for @libDocDraft.
  ///
  /// In ar, this message translates to:
  /// **'مسودة'**
  String get libDocDraft;

  /// No description provided for @libDocProvider.
  ///
  /// In ar, this message translates to:
  /// **'نص المزوّد'**
  String get libDocProvider;

  /// No description provided for @libMatAyah.
  ///
  /// In ar, this message translates to:
  /// **'آية'**
  String get libMatAyah;

  /// No description provided for @libMatHadith.
  ///
  /// In ar, this message translates to:
  /// **'حديث'**
  String get libMatHadith;

  /// No description provided for @libMatNarrator.
  ///
  /// In ar, this message translates to:
  /// **'راوٍ'**
  String get libMatNarrator;

  /// No description provided for @libMatCritic.
  ///
  /// In ar, this message translates to:
  /// **'قول ناقد'**
  String get libMatCritic;

  /// No description provided for @libMatBook.
  ///
  /// In ar, this message translates to:
  /// **'كتاب'**
  String get libMatBook;

  /// No description provided for @libMatOther.
  ///
  /// In ar, this message translates to:
  /// **'أخرى'**
  String get libMatOther;

  /// No description provided for @libProvBundled.
  ///
  /// In ar, this message translates to:
  /// **'مضمّن'**
  String get libProvBundled;

  /// No description provided for @libProvLocal.
  ///
  /// In ar, this message translates to:
  /// **'محلي'**
  String get libProvLocal;

  /// No description provided for @libProvApi.
  ///
  /// In ar, this message translates to:
  /// **'واجهة برمجية'**
  String get libProvApi;

  /// No description provided for @libProvWebsite.
  ///
  /// In ar, this message translates to:
  /// **'موقع'**
  String get libProvWebsite;

  /// No description provided for @libProvCatalog.
  ///
  /// In ar, this message translates to:
  /// **'فهرس'**
  String get libProvCatalog;

  /// No description provided for @libHadithLinks.
  ///
  /// In ar, this message translates to:
  /// **'الحديث في المكتبة'**
  String get libHadithLinks;

  /// No description provided for @libSearchLibraries.
  ///
  /// In ar, this message translates to:
  /// **'ابحث في المكتبات'**
  String get libSearchLibraries;

  /// No description provided for @libRoutes.
  ///
  /// In ar, this message translates to:
  /// **'الطرق ومصادرها'**
  String get libRoutes;

  /// No description provided for @libNarratorsAndCritics.
  ///
  /// In ar, this message translates to:
  /// **'الرواة وأقوال النقاد'**
  String get libNarratorsAndCritics;

  /// No description provided for @libHadithWorks.
  ///
  /// In ar, this message translates to:
  /// **'التخريج والعلل والشروح والمصطلح'**
  String get libHadithWorks;

  /// No description provided for @libNoneDocumented.
  ///
  /// In ar, this message translates to:
  /// **'لم يُوثَّق شيء بعد.'**
  String get libNoneDocumented;

  /// No description provided for @libAyahLinks.
  ///
  /// In ar, this message translates to:
  /// **'الآية في المكتبة'**
  String get libAyahLinks;

  /// No description provided for @libAyahLinksNote.
  ///
  /// In ar, this message translates to:
  /// **'أحاديث ربطها مصدر بالآية، ومكتبات التفسير وأسباب النزول والقراءات. لا يُعرض نص تفسير حتى يتوفر نص مرخص.'**
  String get libAyahLinksNote;

  /// No description provided for @fiqhTitle.
  ///
  /// In ar, this message translates to:
  /// **'موسوعة المسائل الفقهية'**
  String get fiqhTitle;

  /// No description provided for @fiqhCardDesc.
  ///
  /// In ar, this message translates to:
  /// **'مسائل بأقوال المذاهب والعلماء وأدلتها، كل قول بنصه المنقول ومصدره.'**
  String get fiqhCardDesc;

  /// No description provided for @fiqhNotice.
  ///
  /// In ar, this message translates to:
  /// **'مادة منقولة بمصادرها للدراسة والمقارنة، وليست فتوى ولا حكمًا معتمدًا لحالة بعينها.'**
  String get fiqhNotice;

  /// No description provided for @fiqhEmpty.
  ///
  /// In ar, this message translates to:
  /// **'لا مسائل بعد. أضف مسألة بمصدرها أو استورد ملفًا موثقًا.'**
  String get fiqhEmpty;

  /// No description provided for @fiqhSearchIssues.
  ///
  /// In ar, this message translates to:
  /// **'ابحث في المسائل'**
  String get fiqhSearchIssues;

  /// No description provided for @fiqhSearchPositions.
  ///
  /// In ar, this message translates to:
  /// **'ابحث في الأقوال'**
  String get fiqhSearchPositions;

  /// No description provided for @fiqhAllChapters.
  ///
  /// In ar, this message translates to:
  /// **'كل الأبواب'**
  String get fiqhAllChapters;

  /// No description provided for @fiqhNewIssue.
  ///
  /// In ar, this message translates to:
  /// **'مسألة جديدة'**
  String get fiqhNewIssue;

  /// No description provided for @fiqhEditIssue.
  ///
  /// In ar, this message translates to:
  /// **'تعديل المسألة'**
  String get fiqhEditIssue;

  /// No description provided for @fiqhIssueTitle.
  ///
  /// In ar, this message translates to:
  /// **'عنوان المسألة'**
  String get fiqhIssueTitle;

  /// No description provided for @fiqhDescription.
  ///
  /// In ar, this message translates to:
  /// **'الوصف'**
  String get fiqhDescription;

  /// No description provided for @fiqhChapter.
  ///
  /// In ar, this message translates to:
  /// **'الباب'**
  String get fiqhChapter;

  /// No description provided for @fiqhTopic.
  ///
  /// In ar, this message translates to:
  /// **'الموضوع'**
  String get fiqhTopic;

  /// No description provided for @fiqhClassification.
  ///
  /// In ar, this message translates to:
  /// **'التصنيف'**
  String get fiqhClassification;

  /// No description provided for @fiqhKeywords.
  ///
  /// In ar, this message translates to:
  /// **'كلمات مفتاحية'**
  String get fiqhKeywords;

  /// No description provided for @fiqhPositions.
  ///
  /// In ar, this message translates to:
  /// **'الأقوال'**
  String get fiqhPositions;

  /// No description provided for @fiqhNoPositions.
  ///
  /// In ar, this message translates to:
  /// **'لا أقوال موثقة في هذه المسألة بعد.'**
  String get fiqhNoPositions;

  /// No description provided for @fiqhAddPosition.
  ///
  /// In ar, this message translates to:
  /// **'إضافة قول'**
  String get fiqhAddPosition;

  /// No description provided for @fiqhSchool.
  ///
  /// In ar, this message translates to:
  /// **'المذهب'**
  String get fiqhSchool;

  /// No description provided for @fiqhScholar.
  ///
  /// In ar, this message translates to:
  /// **'العالم'**
  String get fiqhScholar;

  /// No description provided for @fiqhNoSchool.
  ///
  /// In ar, this message translates to:
  /// **'عالم خارج المذاهب'**
  String get fiqhNoSchool;

  /// No description provided for @fiqhOtherSchool.
  ///
  /// In ar, this message translates to:
  /// **'مذهب آخر (مفتاح لاتيني صغير)'**
  String get fiqhOtherSchool;

  /// No description provided for @fiqhSpeakerRequired.
  ///
  /// In ar, this message translates to:
  /// **'اذكر المذهب أو العالم'**
  String get fiqhSpeakerRequired;

  /// No description provided for @fiqhPositionText.
  ///
  /// In ar, this message translates to:
  /// **'القول كما في المصدر'**
  String get fiqhPositionText;

  /// No description provided for @fiqhInternalNote.
  ///
  /// In ar, this message translates to:
  /// **'رواية أو وجه داخل المذهب'**
  String get fiqhInternalNote;

  /// No description provided for @fiqhLayerQuoted.
  ///
  /// In ar, this message translates to:
  /// **'النص المنقول'**
  String get fiqhLayerQuoted;

  /// No description provided for @fiqhLayerEvidence.
  ///
  /// In ar, this message translates to:
  /// **'الدليل'**
  String get fiqhLayerEvidence;

  /// No description provided for @fiqhLayerIstidlal.
  ///
  /// In ar, this message translates to:
  /// **'وجه الاستدلال المنقول'**
  String get fiqhLayerIstidlal;

  /// No description provided for @fiqhLayerAnalysis.
  ///
  /// In ar, this message translates to:
  /// **'تحليل علمي'**
  String get fiqhLayerAnalysis;

  /// No description provided for @fiqhLayerTarjih.
  ///
  /// In ar, this message translates to:
  /// **'ترجيح محرر'**
  String get fiqhLayerTarjih;

  /// No description provided for @fiqhEditorialLabel.
  ///
  /// In ar, this message translates to:
  /// **'تحرير بشري موسوم، وليس من النصوص المنقولة.'**
  String get fiqhEditorialLabel;

  /// No description provided for @fiqhAddEvidence.
  ///
  /// In ar, this message translates to:
  /// **'إضافة دليل'**
  String get fiqhAddEvidence;

  /// No description provided for @fiqhEvidenceKind.
  ///
  /// In ar, this message translates to:
  /// **'نوع الدليل'**
  String get fiqhEvidenceKind;

  /// No description provided for @fiqhKindQuran.
  ///
  /// In ar, this message translates to:
  /// **'آية'**
  String get fiqhKindQuran;

  /// No description provided for @fiqhKindHadith.
  ///
  /// In ar, this message translates to:
  /// **'حديث'**
  String get fiqhKindHadith;

  /// No description provided for @fiqhKindIjma.
  ///
  /// In ar, this message translates to:
  /// **'إجماع'**
  String get fiqhKindIjma;

  /// No description provided for @fiqhKindQiyas.
  ///
  /// In ar, this message translates to:
  /// **'قياس'**
  String get fiqhKindQiyas;

  /// No description provided for @fiqhKindOther.
  ///
  /// In ar, this message translates to:
  /// **'دليل آخر'**
  String get fiqhKindOther;

  /// No description provided for @fiqhAyahKey.
  ///
  /// In ar, this message translates to:
  /// **'الآية (سورة:آية)'**
  String get fiqhAyahKey;

  /// No description provided for @fiqhAyahInvalid.
  ///
  /// In ar, this message translates to:
  /// **'لا توجد آية بهذا الرقم'**
  String get fiqhAyahInvalid;

  /// No description provided for @fiqhHadith.
  ///
  /// In ar, this message translates to:
  /// **'الحديث'**
  String get fiqhHadith;

  /// No description provided for @fiqhNoHadiths.
  ///
  /// In ar, this message translates to:
  /// **'لا أحاديث في شجرة الأسانيد بعد'**
  String get fiqhNoHadiths;

  /// No description provided for @fiqhEvidenceText.
  ///
  /// In ar, this message translates to:
  /// **'الدليل كما نقله المصدر'**
  String get fiqhEvidenceText;

  /// No description provided for @fiqhTakhrij.
  ///
  /// In ar, this message translates to:
  /// **'التخريج'**
  String get fiqhTakhrij;

  /// No description provided for @fiqhNotes.
  ///
  /// In ar, this message translates to:
  /// **'ملاحظة علمية'**
  String get fiqhNotes;

  /// No description provided for @fiqhForPosition.
  ///
  /// In ar, this message translates to:
  /// **'للقول'**
  String get fiqhForPosition;

  /// No description provided for @fiqhGeneralEvidence.
  ///
  /// In ar, this message translates to:
  /// **'أدلة المسألة عامة'**
  String get fiqhGeneralEvidence;

  /// No description provided for @fiqhAddNote.
  ///
  /// In ar, this message translates to:
  /// **'إضافة تحليل أو ترجيح'**
  String get fiqhAddNote;

  /// No description provided for @fiqhNoteKind.
  ///
  /// In ar, this message translates to:
  /// **'نوع التحرير'**
  String get fiqhNoteKind;

  /// No description provided for @fiqhNoteBody.
  ///
  /// In ar, this message translates to:
  /// **'النص'**
  String get fiqhNoteBody;

  /// No description provided for @fiqhTarjihHidden.
  ///
  /// In ar, this message translates to:
  /// **'لا يظهر الترجيح للقراء إلا بعد اعتماده من المعتمد الشرعي.'**
  String get fiqhTarjihHidden;

  /// No description provided for @fiqhOpenAyah.
  ///
  /// In ar, this message translates to:
  /// **'الآية وتفسيرها'**
  String get fiqhOpenAyah;

  /// No description provided for @fiqhOpenHadith.
  ///
  /// In ar, this message translates to:
  /// **'الحديث وأسانيده'**
  String get fiqhOpenHadith;

  /// No description provided for @fiqhOpenSource.
  ///
  /// In ar, this message translates to:
  /// **'المصدر الأصلي في المكتبة'**
  String get fiqhOpenSource;

  /// No description provided for @fiqhFiqhLibraries.
  ///
  /// In ar, this message translates to:
  /// **'مكتبات الفقه'**
  String get fiqhFiqhLibraries;

  /// No description provided for @fiqhCompare.
  ///
  /// In ar, this message translates to:
  /// **'مقارنة الأقوال'**
  String get fiqhCompare;

  /// No description provided for @fiqhCompareNote.
  ///
  /// In ar, this message translates to:
  /// **'كل قول في عموده بنصه ومصدره، دون دمج ولا ترجيح.'**
  String get fiqhCompareNote;

  /// No description provided for @fiqhFavorite.
  ///
  /// In ar, this message translates to:
  /// **'المفضلة'**
  String get fiqhFavorite;

  /// No description provided for @fiqhSubmitIssue.
  ///
  /// In ar, this message translates to:
  /// **'إرسال المسألة وأقوالها للمراجعة'**
  String get fiqhSubmitIssue;

  /// No description provided for @fiqhBabTaharah.
  ///
  /// In ar, this message translates to:
  /// **'الطهارة'**
  String get fiqhBabTaharah;

  /// No description provided for @fiqhBabSalah.
  ///
  /// In ar, this message translates to:
  /// **'الصلاة'**
  String get fiqhBabSalah;

  /// No description provided for @fiqhBabJanaiz.
  ///
  /// In ar, this message translates to:
  /// **'الجنائز'**
  String get fiqhBabJanaiz;

  /// No description provided for @fiqhBabZakah.
  ///
  /// In ar, this message translates to:
  /// **'الزكاة'**
  String get fiqhBabZakah;

  /// No description provided for @fiqhBabSiyam.
  ///
  /// In ar, this message translates to:
  /// **'الصيام'**
  String get fiqhBabSiyam;

  /// No description provided for @fiqhBabHajj.
  ///
  /// In ar, this message translates to:
  /// **'الحج'**
  String get fiqhBabHajj;

  /// No description provided for @fiqhBabMuamalat.
  ///
  /// In ar, this message translates to:
  /// **'المعاملات'**
  String get fiqhBabMuamalat;

  /// No description provided for @fiqhBabNikah.
  ///
  /// In ar, this message translates to:
  /// **'النكاح'**
  String get fiqhBabNikah;

  /// No description provided for @fiqhBabTalaq.
  ///
  /// In ar, this message translates to:
  /// **'الطلاق'**
  String get fiqhBabTalaq;

  /// No description provided for @fiqhBabJinayat.
  ///
  /// In ar, this message translates to:
  /// **'الجنايات'**
  String get fiqhBabJinayat;

  /// No description provided for @fiqhBabHudud.
  ///
  /// In ar, this message translates to:
  /// **'الحدود'**
  String get fiqhBabHudud;

  /// No description provided for @fiqhBabAqdiyah.
  ///
  /// In ar, this message translates to:
  /// **'القضاء'**
  String get fiqhBabAqdiyah;

  /// No description provided for @fiqhBabAtimah.
  ///
  /// In ar, this message translates to:
  /// **'الأطعمة'**
  String get fiqhBabAtimah;

  /// No description provided for @fiqhBabAyman.
  ///
  /// In ar, this message translates to:
  /// **'الأيمان والنذور'**
  String get fiqhBabAyman;

  /// No description provided for @fiqhBabFaraid.
  ///
  /// In ar, this message translates to:
  /// **'الفرائض'**
  String get fiqhBabFaraid;

  /// No description provided for @fiqhBabOther.
  ///
  /// In ar, this message translates to:
  /// **'أخرى'**
  String get fiqhBabOther;

  /// No description provided for @fiqhSchoolHanafi.
  ///
  /// In ar, this message translates to:
  /// **'الحنفية'**
  String get fiqhSchoolHanafi;

  /// No description provided for @fiqhSchoolMaliki.
  ///
  /// In ar, this message translates to:
  /// **'المالكية'**
  String get fiqhSchoolMaliki;

  /// No description provided for @fiqhSchoolShafii.
  ///
  /// In ar, this message translates to:
  /// **'الشافعية'**
  String get fiqhSchoolShafii;

  /// No description provided for @fiqhSchoolHanbali.
  ///
  /// In ar, this message translates to:
  /// **'الحنابلة'**
  String get fiqhSchoolHanbali;

  /// No description provided for @libMatFiqh.
  ///
  /// In ar, this message translates to:
  /// **'قول فقهي'**
  String get libMatFiqh;

  /// No description provided for @fiqhChapterCount.
  ///
  /// In ar, this message translates to:
  /// **'مسائل: {count}'**
  String fiqhChapterCount(int count);

  /// No description provided for @fiqhPendingTarjih.
  ///
  /// In ar, this message translates to:
  /// **'ترجيحات لك بانتظار الاعتماد: {count}'**
  String fiqhPendingTarjih(int count);

  /// No description provided for @fiqhCitingIssues.
  ///
  /// In ar, this message translates to:
  /// **'مسائل فقهية يُستدل فيها بهذا'**
  String get fiqhCitingIssues;

  /// No description provided for @reviewTitle.
  ///
  /// In ar, this message translates to:
  /// **'قائمة المراجعة'**
  String get reviewTitle;

  /// No description provided for @reviewEntry.
  ///
  /// In ar, this message translates to:
  /// **'قائمة المراجعة'**
  String get reviewEntry;

  /// No description provided for @reviewEntrySubtitle.
  ///
  /// In ar, this message translates to:
  /// **'ما أُرسل للمراجعة من المحتوى العلمي'**
  String get reviewEntrySubtitle;

  /// No description provided for @reviewNoCloud.
  ///
  /// In ar, this message translates to:
  /// **'المراجعة تحتاج حسابًا سحابيًا مسجلًا.'**
  String get reviewNoCloud;

  /// No description provided for @reviewNoRole.
  ///
  /// In ar, this message translates to:
  /// **'ليس لحسابك دور مراجعة أو اعتماد. تُمنح الأدوار على الخادم فقط.'**
  String get reviewNoRole;

  /// No description provided for @reviewEmpty.
  ///
  /// In ar, this message translates to:
  /// **'لا شيء في المراجعة الآن.'**
  String get reviewEmpty;

  /// No description provided for @reviewLoadFailed.
  ///
  /// In ar, this message translates to:
  /// **'تعذر تحميل قائمة المراجعة. تحقق من الاتصال ثم أعد المحاولة.'**
  String get reviewLoadFailed;

  /// No description provided for @reviewReviewerNotice.
  ///
  /// In ar, this message translates to:
  /// **'دورك مراجع: تطّلع على ما في المراجعة، والقرار للمعتمد الشرعي.'**
  String get reviewReviewerNotice;

  /// No description provided for @reviewServerNotice.
  ///
  /// In ar, this message translates to:
  /// **'القرار يحكم فيه الخادم ويسجله. لا تعتمد ما ليس له مصدر موثق، ولا تعتمد ما كتبته بنفسك.'**
  String get reviewServerNotice;

  /// No description provided for @reviewApprove.
  ///
  /// In ar, this message translates to:
  /// **'اعتماد'**
  String get reviewApprove;

  /// No description provided for @reviewReject.
  ///
  /// In ar, this message translates to:
  /// **'رد'**
  String get reviewReject;

  /// No description provided for @reviewCancel.
  ///
  /// In ar, this message translates to:
  /// **'إلغاء'**
  String get reviewCancel;

  /// No description provided for @reviewRefresh.
  ///
  /// In ar, this message translates to:
  /// **'تحديث'**
  String get reviewRefresh;

  /// No description provided for @reviewConfirmApprove.
  ///
  /// In ar, this message translates to:
  /// **'اعتماد هذا السجل؟ سيظهر لكل القراء بعد المزامنة.'**
  String get reviewConfirmApprove;

  /// No description provided for @reviewConfirmReject.
  ///
  /// In ar, this message translates to:
  /// **'رد هذا السجل إلى كاتبه؟'**
  String get reviewConfirmReject;

  /// No description provided for @reviewDone.
  ///
  /// In ar, this message translates to:
  /// **'سُجّل القرار.'**
  String get reviewDone;

  /// No description provided for @reviewOffline.
  ///
  /// In ar, this message translates to:
  /// **'لا اتصال. لم يُسجَّل القرار.'**
  String get reviewOffline;

  /// No description provided for @reviewRefused.
  ///
  /// In ar, this message translates to:
  /// **'رفض الخادم القرار: {reason}'**
  String reviewRefused(String reason);

  /// No description provided for @reviewEntity.
  ///
  /// In ar, this message translates to:
  /// **'{entity, select, scholarly_sources{مصدر} narrators{راوٍ} hadiths{حديث} isnads{طريق} madars{مدار} hadith_relations{علاقة بين حديثين} critic_statements{قول ناقد} narrator_links{صلة شيخ بتلميذ} ayah_hadith_links{ربط آية بحديث} fiqh_issues{مسألة فقهية} fiqh_positions{قول فقهي} fiqh_evidences{دليل} fiqh_editorial_notes{تحرير علمي} other{{entity}}}'**
  String reviewEntity(String entity);

  /// No description provided for @reviewTabQueue.
  ///
  /// In ar, this message translates to:
  /// **'في المراجعة'**
  String get reviewTabQueue;

  /// No description provided for @reviewTabLog.
  ///
  /// In ar, this message translates to:
  /// **'سجل القرارات'**
  String get reviewTabLog;

  /// No description provided for @reviewLogEmpty.
  ///
  /// In ar, this message translates to:
  /// **'لا قيود في السجل بعد.'**
  String get reviewLogEmpty;

  /// No description provided for @reviewLogMore.
  ///
  /// In ar, this message translates to:
  /// **'تحميل المزيد'**
  String get reviewLogMore;

  /// No description provided for @reviewAction.
  ///
  /// In ar, this message translates to:
  /// **'{action, select, approve{اعتماد} reject{رد} withdraw{سحب اعتماد} create{إنشاء} update{تعديل} submit{إرسال للمراجعة} return_to_draft{إعادة إلى مسودة} delete{حذف} edit_chain{تعديل السلسلة} merge{دمج راويين} relink_after_merge{إعادة ربط بعد الدمج} other{{action}}}'**
  String reviewAction(String action);

  /// No description provided for @isnadSelectRoute.
  ///
  /// In ar, this message translates to:
  /// **'تحديد الطريق {n} للمقارنة'**
  String isnadSelectRoute(int n);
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
