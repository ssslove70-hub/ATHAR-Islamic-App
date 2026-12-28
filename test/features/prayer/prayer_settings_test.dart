import 'dart:convert';
import 'dart:io';

import 'package:athar/features/clock/data/time_zone_service.dart';
import 'package:athar/features/prayer/domain/calculation_method.dart';
import 'package:athar/features/prayer/domain/high_latitude_rule.dart';
import 'package:athar/features/prayer/domain/madhab.dart';
import 'package:athar/features/prayer/domain/prayer_settings.dart';
import 'package:athar/features/prayer/domain/prayer_times.dart';
import 'package:athar/features/prayer/presentation/prayer_settings_screen.dart';
import 'package:athar/features/settings/domain/app_settings.dart';
import 'package:athar/features/settings/presentation/settings_controller.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

ProviderContainer _container() {
  final c = ProviderContainer();
  addTearDown(c.dispose);
  return c;
}

void main() {
  TimeZoneService.ensureInitialized();

  test('لا طريقة ولا موقع افتراضيان', () {
    final prayer = const AppSettings().prayer;
    expect(prayer.methodId, isNull);
    expect(prayer.location, isNull);
    expect(prayer.highLatitudeRule, isNull);
    expect(prayer.madhab, AsrMadhab.standard);
    expect(prayer.adjustments, PrayerAdjustments.none);
    expect(prayer.isConfigured, isFalse);
    expect(prayer.missing, {
      PrayerSetupMissing.method,
      PrayerSetupMissing.location,
    });
  });

  test('الإعداد يكتمل بالطريقة والموقع معًا', () {
    final c = _container();
    final ctrl = c.read(settingsProvider.notifier);
    ctrl.setPrayerMethod('umm_al_qura');
    expect(c.read(settingsProvider).prayer.missing, {
      PrayerSetupMissing.location,
    });
    ctrl.setPrayerLocation(
      latitude: 21.4225,
      longitude: 39.8262,
      timeZoneId: 'Asia/Riyadh',
      label: '  ',
    );
    final prayer = c.read(settingsProvider).prayer;
    expect(prayer.isConfigured, isTrue);
    expect(prayer.method, same(CalculationMethod.ummAlQura));
    expect(prayer.location!.label, isNull, reason: 'blank label is dropped');
  });

  group('رفض المدخلات غير الصالحة دون تغيير الحالة', () {
    for (final (name, call) in <(String, void Function(SettingsController))>[
      ('طريقة مجهولة', (c) => c.setPrayerMethod('unknown')),
      (
        'خط عرض 91',
        (c) =>
            c.setPrayerLocation(latitude: 91, longitude: 0, timeZoneId: 'UTC'),
      ),
      (
        'خط طول -181',
        (c) => c.setPrayerLocation(
          latitude: 0,
          longitude: -181,
          timeZoneId: 'UTC',
        ),
      ),
      (
        'منطقة زمنية مجهولة',
        (c) => c.setPrayerLocation(
          latitude: 0,
          longitude: 0,
          timeZoneId: 'Mars/Olympus',
        ),
      ),
      (
        'خط عرض NaN',
        (c) => c.setPrayerLocation(
          latitude: double.nan,
          longitude: 0,
          timeZoneId: 'UTC',
        ),
      ),
    ]) {
      test(name, () {
        final c = _container();
        final before = c.read(settingsProvider);
        expect(
          () => call(c.read(settingsProvider.notifier)),
          throwsArgumentError,
        );
        expect(c.read(settingsProvider).prayer, before.prayer);
      });
    }
  });

  test('التعديلات مقيدة بين ±30 لكل وقت على حدة', () {
    final c = _container();
    final ctrl = c.read(settingsProvider.notifier);
    ctrl
      ..setPrayerAdjustment(Prayer.isha, 45)
      ..setPrayerAdjustment(Prayer.fajr, -99)
      ..setPrayerAdjustment(Prayer.asr, 7);
    final a = c.read(settingsProvider).prayer.adjustments;
    expect(a.isha, 30);
    expect(a.fajr, -30);
    expect(a.asr, 7);
    expect(a.dhuhr, 0);
    expect(a.sunrise, 0);
    expect(a.maghrib, 0);
  });

  test('القاعدة والمذهب، والعودة إلى التلقائي، ومسح الموقع، وإعادة الضبط', () {
    final c = _container();
    final ctrl = c.read(settingsProvider.notifier);
    ctrl
      ..setPrayerMethod('muslim_world_league')
      ..setAsrMadhab(AsrMadhab.hanafi)
      ..setHighLatitudeRule(HighLatitudeRule.seventhOfTheNight)
      ..setPrayerLocation(latitude: 1, longitude: 2, timeZoneId: 'UTC');
    expect(
      c.read(settingsProvider).prayer.highLatitudeRule,
      HighLatitudeRule.seventhOfTheNight,
    );
    ctrl.setHighLatitudeRule(null);
    expect(c.read(settingsProvider).prayer.highLatitudeRule, isNull);
    expect(c.read(settingsProvider).prayer.madhab, AsrMadhab.hanafi);
    ctrl.clearPrayerLocation();
    expect(c.read(settingsProvider).prayer.location, isNull);
    expect(c.read(settingsProvider).prayer.methodId, 'muslim_world_league');
    ctrl.resetPrayerSettings();
    expect(c.read(settingsProvider).prayer, const PrayerSettings());
  });

  test('إعدادات الصلاة لا تمس الساعة والهجري والمظهر واللغة، والعكس', () {
    final c = _container();
    final ctrl = c.read(settingsProvider.notifier);
    ctrl
      ..setLanguage('en')
      ..setThemeMode(ThemeMode.dark)
      ..setTimeZone('Europe/London')
      ..setUse24HourClock(true)
      ..setHijriAdjustment(1)
      ..setFontScale(1.5);
    final before = c.read(settingsProvider);
    ctrl
      ..setPrayerMethod('egyptian')
      ..setPrayerLocation(
        latitude: 31.5,
        longitude: 34.47,
        timeZoneId: 'Asia/Gaza',
      )
      ..setPrayerAdjustment(Prayer.maghrib, 2)
      ..setAsrMadhab(AsrMadhab.hanafi);
    final after = c.read(settingsProvider);
    expect(after.languageCode, before.languageCode);
    expect(after.themeMode, before.themeMode);
    expect(
      after.timeZoneId,
      'Europe/London',
      reason: 'the prayer zone is separate from the clock zone',
    );
    expect(after.use24HourClock, before.use24HourClock);
    expect(after.showSeconds, before.showSeconds);
    expect(after.clockFace, before.clockFace);
    expect(after.hijriCalendarId, before.hijriCalendarId);
    expect(after.hijriAdjustmentDays, before.hijriAdjustmentDays);
    expect(after.fontScale, before.fontScale);
    expect(after.scholarlyFont, before.scholarlyFont);

    final prayer = after.prayer;
    ctrl
      ..setTimeZone('Asia/Riyadh')
      ..setLanguage('ar');
    expect(c.read(settingsProvider).prayer, prayer);
  });

  group('قراءة الإحداثيات', () {
    for (final (input, expected) in <(String, double?)>[
      ('21.4225', 21.4225),
      ('-0.1167', -0.1167),
      ('٢١٫٤٢٢٥', 21.4225),
      ('۳۹٫۸۲', 39.82),
      ('−33.5', -33.5),
      ('+12', 12),
      ('\u200E-12.5', -12.5),
      ('31,5', 31.5),
      ('', null),
      ('abc', null),
      ('1e5', null),
      ('12.', null),
      ('1.2.3', null),
    ]) {
      test('"$input" → $expected', () {
        expect(parseCoordinate(input), expected);
      });
    }
  });

  test('مستوى توثيق كل طريقة يطابق جدول ملفات المرجع', () {
    const fixtureMethod = <String, String>{
      'UmmAlQura': 'umm_al_qura',
      'Dubai': 'dubai',
      'Qatar': 'qatar',
      'Singapore': 'singapore',
      'MoonsightingCommittee': 'moonsighting_committee',
      'Turkey': 'turkey',
      'Kuwait': 'kuwait',
      'Tehran': 'tehran',
    };
    final readme = File('test/fixtures/prayer/README.md').readAsLinesSync();
    final covered = <String>{};
    for (final file in Directory(
      'test/fixtures/prayer',
    ).listSync().whereType<File>().where((f) => f.path.endsWith('.json'))) {
      final name = file.uri.pathSegments.last;
      final params =
          (jsonDecode(file.readAsStringSync())
                  as Map<String, dynamic>)['params']
              as Map<String, dynamic>;
      final id = fixtureMethod[params['method']]!;
      final row = readme.singleWhere((l) => l.startsWith('| `$name`'));
      final kind = row.split('|').where((c) => c.trim().isNotEmpty).last.trim();
      final official = kind == 'جهة رسمية' || kind == 'الجهة صاحبة الطريقة';
      expect(
        CalculationMethod.byId(id)!.referenceLevel,
        official
            ? ReferenceLevel.officialTable
            : ReferenceLevel.unofficialSource,
        reason: '$name: $kind',
      );
      covered.add(id);
    }
    for (final m in CalculationMethod.values.where(
      (m) => !covered.contains(m.id),
    )) {
      expect(m.referenceLevel, ReferenceLevel.none, reason: m.id);
    }
    expect(covered.length, 8);
  });
}
