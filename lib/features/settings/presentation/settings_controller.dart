import 'dart:async';

import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/theme/app_typography.dart';
import '../../clock/data/time_zone_service.dart';
import '../../clock/domain/hijri_converter.dart';
import '../../prayer/domain/calculation_method.dart';
import '../../prayer/domain/high_latitude_rule.dart';
import '../../prayer/domain/madhab.dart';
import '../../prayer/domain/prayer_location.dart';
import '../../prayer/domain/prayer_settings.dart';
import '../../prayer/domain/prayer_times.dart';
import '../../prayer/presentation/prayer_persistence.dart';
import '../domain/app_settings.dart';

final settingsProvider =
    NotifierProvider<SettingsController, AppSettings>(SettingsController.new);

class SettingsController extends Notifier<AppSettings> {
  @override
  AppSettings build() =>
      AppSettings(prayer: ref.read(initialPrayerLoadProvider).settings);

  void setLanguage(String code) {
    if (code != 'ar' && code != 'en') {
      throw ArgumentError.value(code, 'code', 'unsupported language');
    }
    state = state.copyWith(languageCode: code);
  }

  void setThemeMode(ThemeMode mode) => state = state.copyWith(themeMode: mode);

  void setTimeZone(String id) {
    if (!TimeZoneService.isValid(id)) {
      throw ArgumentError.value(id, 'id', 'unknown time zone');
    }
    state = state.copyWith(timeZoneId: id);
  }

  void setUse24HourClock(bool value) =>
      state = state.copyWith(use24HourClock: value);

  void setShowSeconds(bool value) => state = state.copyWith(showSeconds: value);

  void setClockFace(ClockFace face) => state = state.copyWith(clockFace: face);

  /// [available] قائمة معرفات التقاويم المسجلة (من hijriConvertersProvider).
  void setHijriCalendar(String id, Iterable<String> available) {
    if (!available.contains(id)) {
      throw ArgumentError.value(id, 'id', 'unknown calendar');
    }
    state = state.copyWith(hijriCalendarId: id);
  }

  void setHijriAdjustment(int days) {
    final clamped =
        days.clamp(-maxHijriAdjustmentDays, maxHijriAdjustmentDays);
    state = state.copyWith(hijriAdjustmentDays: clamped);
  }

  void setFontScale(double scale) {
    final clamped =
        scale.clamp(AppSettings.minFontScale, AppSettings.maxFontScale);
    state = state.copyWith(fontScale: clamped.toDouble());
  }

  /// لا واجهة لهذا الإعداد بعد، والحفظ المحلي في المرحلة 3.
  void setScholarlyFont(ScholarlyFont font) =>
      state = state.copyWith(scholarlyFont: font);

  // ── مواقيت الصلاة (في الذاكرة؛ الحفظ الدائم في مرحلة لاحقة) ──

  /// كل تغيير في إعدادات الصلاة يمر من هنا، ثم يُحفظ على الجهاز إن وُجد مخزن.
  void _setPrayer(PrayerSettings prayer) {
    state = state.copyWith(prayer: prayer);
    unawaited(ref.read(prayerPersistenceProvider.notifier).save(prayer));
  }

  void setPrayerMethod(String id) {
    if (CalculationMethod.byId(id) == null) {
      throw ArgumentError.value(id, 'id', 'unknown calculation method');
    }
    _setPrayer(state.prayer.copyWith(methodId: id));
  }

  void setAsrMadhab(AsrMadhab madhab) =>
      _setPrayer(state.prayer.copyWith(madhab: madhab));

  /// null: القاعدة التلقائية الموصى بها.
  void setHighLatitudeRule(HighLatitudeRule? rule) =>
      _setPrayer(state.prayer.copyWith(highLatitudeRule: () => rule));

  /// يُقيَّد بين ±[PrayerSettings.maxAdjustmentMinutes].
  void setPrayerAdjustment(Prayer prayer, int minutes) {
    const max = PrayerSettings.maxAdjustmentMinutes;
    final clamped = minutes.clamp(-max, max);
    _setPrayer(
      state.prayer.copyWith(
        adjustments: state.prayer.adjustments.withValue(prayer, clamped),
      ),
    );
  }

  /// يرمي ArgumentError عند قيم غير صالحة، فلا يتغير شيء.
  void setPrayerLocation({
    required double latitude,
    required double longitude,
    required String timeZoneId,
    String? label,
  }) {
    final location = PrayerLocation(
      latitude: latitude,
      longitude: longitude,
      timeZoneId: timeZoneId,
      label: label,
    );
    _setPrayer(state.prayer.copyWith(location: () => location));
  }

  void clearPrayerLocation() =>
      _setPrayer(state.prayer.copyWith(location: () => null));

  void resetPrayerSettings() => _setPrayer(const PrayerSettings());
}
