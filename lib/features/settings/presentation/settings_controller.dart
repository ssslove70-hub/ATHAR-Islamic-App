import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/theme/app_typography.dart';
import '../../clock/data/time_zone_service.dart';
import '../../clock/domain/hijri_converter.dart';
import '../domain/app_settings.dart';

final settingsProvider =
    NotifierProvider<SettingsController, AppSettings>(SettingsController.new);

class SettingsController extends Notifier<AppSettings> {
  @override
  AppSettings build() => const AppSettings();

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
}
