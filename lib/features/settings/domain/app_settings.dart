import 'package:material_ui/material_ui.dart';

import '../../../core/theme/app_typography.dart';
import '../../clock/data/time_zone_service.dart';
import '../../prayer/domain/prayer_settings.dart';

/// شكل الساعة في شاشة الساعة والتقويم.
enum ClockFace { digital, analog }

/// إعدادات المستخدم. الحفظ المحلي يُضاف في المرحلة 3 (Drift).
@immutable
class AppSettings {
  const AppSettings({
    this.languageCode = 'ar',
    this.themeMode = ThemeMode.system,
    this.timeZoneId = defaultTimeZoneId,
    this.use24HourClock = false,
    this.showSeconds = true,
    this.clockFace = ClockFace.digital,
    this.hijriCalendarId = 'umm_al_qura',
    this.hijriAdjustmentDays = 0,
    this.fontScale = 1.0,
    this.scholarlyFont = ScholarlyFont.amiri,
    this.prayer = const PrayerSettings(),
  });

  final String languageCode;
  final ThemeMode themeMode;
  final String timeZoneId;
  final bool use24HourClock;
  final bool showSeconds;
  final ClockFace clockFace;

  /// معرّف التقويم الهجري الحسابي (انظر hijriConvertersProvider).
  final String hijriCalendarId;

  /// -1 أو 0 أو +1.
  final int hijriAdjustmentDays;

  /// من 1.0 إلى 2.0 (لكبار السن وضعاف البصر).
  final double fontScale;

  /// خط الأحاديث والنصوص العلمية (Amiri أو Noto Naskh). لا يوجد إعداد
  /// لخط المصحف: يبقى خطًا عثمانيًا متخصصًا ثابتًا.
  final ScholarlyFont scholarlyFont;

  /// إعدادات مواقيت الصلاة. منطقتها الزمنية في موقعها، لا [timeZoneId].
  final PrayerSettings prayer;

  static const minFontScale = 1.0;
  static const maxFontScale = 2.0;

  AppSettings copyWith({
    String? languageCode,
    ThemeMode? themeMode,
    String? timeZoneId,
    bool? use24HourClock,
    bool? showSeconds,
    ClockFace? clockFace,
    String? hijriCalendarId,
    int? hijriAdjustmentDays,
    double? fontScale,
    ScholarlyFont? scholarlyFont,
    PrayerSettings? prayer,
  }) {
    return AppSettings(
      languageCode: languageCode ?? this.languageCode,
      themeMode: themeMode ?? this.themeMode,
      timeZoneId: timeZoneId ?? this.timeZoneId,
      use24HourClock: use24HourClock ?? this.use24HourClock,
      showSeconds: showSeconds ?? this.showSeconds,
      clockFace: clockFace ?? this.clockFace,
      hijriCalendarId: hijriCalendarId ?? this.hijriCalendarId,
      hijriAdjustmentDays: hijriAdjustmentDays ?? this.hijriAdjustmentDays,
      fontScale: fontScale ?? this.fontScale,
      scholarlyFont: scholarlyFont ?? this.scholarlyFont,
      prayer: prayer ?? this.prayer,
    );
  }
}
