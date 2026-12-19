// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Arabic (`ar`).
class AppLocalizationsAr extends AppLocalizations {
  AppLocalizationsAr([String locale = 'ar']) : super(locale);

  @override
  String get appTitle => 'أَثَر';

  @override
  String get appTagline => 'رفيقك في القرآن والعلم والعبادة';

  @override
  String get navHome => 'الرئيسية';

  @override
  String get navQuran => 'القرآن';

  @override
  String get navMemorization => 'التحفيظ';

  @override
  String get navSciences => 'العلوم';

  @override
  String get navAssistant => 'رفيق أثر';

  @override
  String get greeting => 'السلام عليكم';

  @override
  String get clockTitle => 'الساعة';

  @override
  String get gregorianDate => 'التاريخ الميلادي';

  @override
  String get hijriDate => 'التاريخ الهجري';

  @override
  String get hijriSuffix => 'هـ';

  @override
  String get gregorianSuffix => 'م';

  @override
  String get calendarUsed => 'التقويم المستخدم: أم القرى';

  @override
  String hijriAdjustment(String days) {
    return 'تعديل التاريخ الهجري: $days يوم';
  }

  @override
  String get hijriDisclaimer =>
      'التاريخ الهجري محسوب وفق تقويم أم القرى، وقد يختلف عن الإعلان الرسمي لدخول الشهر في بلدك بسبب اختلاف الرؤية الشرعية.';

  @override
  String get hijriOutOfRange =>
      'هذا التاريخ خارج نطاق بيانات تقويم أم القرى المتاحة.';

  @override
  String get timeZone => 'المنطقة الزمنية';

  @override
  String get settingsTitle => 'الإعدادات';

  @override
  String get appearance => 'المظهر';

  @override
  String get themeSystem => 'حسب النظام';

  @override
  String get themeLight => 'نهاري';

  @override
  String get themeDark => 'ليلي';

  @override
  String get language => 'اللغة';

  @override
  String get languageArabic => 'العربية';

  @override
  String get languageEnglish => 'English';

  @override
  String get clockAndCalendar => 'الساعة والتقويم';

  @override
  String get use24Hour => 'نظام 24 ساعة';

  @override
  String get showSeconds => 'إظهار الثواني';

  @override
  String get fontScale => 'حجم الخط';

  @override
  String get settingsNotPersisted =>
      'ملاحظة: الإعدادات لا تُحفظ بعد إغلاق التطبيق في هذه النسخة؛ سيُضاف الحفظ المحلي في المرحلة 3.';

  @override
  String get underDevelopmentTitle => 'قيد التطوير';

  @override
  String underDevelopmentBody(String phase) {
    return 'هذا القسم لم يُبنَ بعد، وهو مخطط له في المرحلة $phase من خارطة الطريق.';
  }

  @override
  String get plannedTitle => 'قريبًا في أثر';

  @override
  String plannedPhase(String phase) {
    return 'المرحلة $phase';
  }

  @override
  String get featurePrayerTimes => 'مواقيت الصلاة والصلاة القادمة';

  @override
  String get featureQibla => 'بوصلة القبلة';

  @override
  String get featureDailyAdhkar => 'أذكار اليوم';

  @override
  String get featureQuranWird => 'ورد القرآن';

  @override
  String get featureMemorizationProgress => 'متابعة الحفظ والمراجعة';

  @override
  String get featureAssistant => 'رفيق أثر — المساعد الذكي';

  @override
  String get openSettings => 'الإعدادات';
}
