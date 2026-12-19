import 'package:athar/features/clock/data/time_zone_service.dart';
import 'package:athar/features/clock/presentation/clock_providers.dart';
import 'package:athar/features/settings/presentation/settings_controller.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

void main() {
  late ProviderContainer container;

  setUp(() => container = ProviderContainer());
  tearDown(() => container.dispose());

  SettingsController ctrl() => container.read(settingsProvider.notifier);

  test('القيم الافتراضية', () {
    final s = container.read(settingsProvider);
    expect(s.languageCode, 'ar');
    expect(s.timeZoneId, defaultTimeZoneId);
    expect(s.hijriAdjustmentDays, 0);
    expect(s.themeMode, ThemeMode.system);
    expect(s.fontScale, 1.0);
  });

  test('تعديل الهجري محصور بين -1 و +1', () {
    ctrl().setHijriAdjustment(5);
    expect(container.read(settingsProvider).hijriAdjustmentDays, 1);
    ctrl().setHijriAdjustment(-3);
    expect(container.read(settingsProvider).hijriAdjustmentDays, -1);
  });

  test('حجم الخط محصور بين 100% و 200%', () {
    ctrl().setFontScale(3);
    expect(container.read(settingsProvider).fontScale, 2.0);
    ctrl().setFontScale(0.5);
    expect(container.read(settingsProvider).fontScale, 1.0);
  });

  test('يرفض منطقة زمنية ولغة غير مدعومتين', () {
    expect(() => ctrl().setTimeZone('Nowhere/City'), throwsArgumentError);
    expect(() => ctrl().setLanguage('xx'), throwsArgumentError);
    ctrl().setTimeZone('Asia/Riyadh');
    expect(container.read(settingsProvider).timeZoneId, 'Asia/Riyadh');
  });
  test('التقويم الهجري: يقبل المسجل فقط، وإخفاء الثواني', () {
    expect(container.read(settingsProvider).hijriCalendarId, 'umm_al_qura');
    expect(
      () => ctrl().setHijriCalendar('unknown', const ['umm_al_qura']),
      throwsArgumentError,
    );
    ctrl().setShowSeconds(false);
    expect(container.read(settingsProvider).showSeconds, isFalse);
  });
  test('سجل التقاويم يحوي أم القرى والمختار يُستخدم', () {
    final all = container.read(hijriConvertersProvider);
    expect(all.keys, contains('umm_al_qura'));
    expect(container.read(hijriConverterProvider).calendarId, 'umm_al_qura');
  });
}
