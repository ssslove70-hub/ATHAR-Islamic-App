import 'dart:async';

import 'package:athar/core/database/athar_database.dart';
import 'package:athar/features/clock/data/time_zone_service.dart';
import 'package:athar/features/prayer/data/prayer_settings_codec.dart';
import 'package:athar/features/prayer/data/prayer_settings_store.dart';
import 'package:athar/features/prayer/domain/calculation_method.dart';
import 'package:athar/features/prayer/domain/high_latitude_rule.dart';
import 'package:athar/features/prayer/domain/madhab.dart';
import 'package:athar/features/prayer/domain/prayer_location.dart';
import 'package:athar/features/prayer/domain/prayer_settings.dart';
import 'package:athar/features/prayer/domain/prayer_times.dart';
import 'package:athar/features/prayer/presentation/prayer_persistence.dart';
import 'package:athar/features/settings/presentation/settings_controller.dart';
import 'package:drift/native.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

/// مخزن تفشل قراءته، أو لا تكتمل أبدًا.
class _BrokenReadStore extends PrayerSettingsStore {
  _BrokenReadStore(super.db, {this.hang = false});
  final bool hang;

  @override
  Future<DecodedPrayerSettings> load() =>
      hang ? Completer<DecodedPrayerSettings>().future : Future.error('disk');
}

Future<Map<String, String>> _rows(AtharDatabase db) async => {
  for (final r in await db.select(db.userSettings).get()) r.key: r.value,
};

void main() {
  setUpAll(TimeZoneService.ensureInitialized);

  late AtharDatabase db;
  late PrayerSettingsStore store;

  setUp(() {
    db = AtharDatabase(NativeDatabase.memory());
    store = PrayerSettingsStore(db);
  });
  tearDown(() => db.close());

  ProviderContainer container({
    PrayerSettingsStore? withStore,
    PrayerStartupLoad load = const PrayerStartupLoad(),
    bool noStore = false,
  }) {
    final c = ProviderContainer(
      overrides: [
        if (!noStore)
          prayerSettingsStoreProvider.overrideWithValue(withStore ?? store),
        initialPrayerLoadProvider.overrideWithValue(load),
      ],
    );
    addTearDown(c.dispose);
    return c;
  }

  SettingsController ctl(ProviderContainer c) =>
      c.read(settingsProvider.notifier);
  PrayerPersistence persistence(ProviderContainer c) =>
      c.read(prayerPersistenceProvider.notifier);
  PrayerSaveStatus status(ProviderContainer c) =>
      c.read(prayerPersistenceProvider).status;

  test('بلا مخزن: الحالة «في الذاكرة فقط» والتغيير لا يرمي', () async {
    final c = container(noStore: true);
    ctl(c).setPrayerMethod('egyptian');
    await persistence(c).flush();
    expect(status(c), PrayerSaveStatus.memoryOnly);
    expect(c.read(settingsProvider).prayer.methodId, 'egyptian');
  });

  test('مع مخزن: «محفوظ» ابتداءً، ثم «جارٍ» ثم «محفوظ» بعد التغيير', () async {
    final c = container();
    expect(status(c), PrayerSaveStatus.saved);
    ctl(c).setPrayerMethod('egyptian');
    expect(status(c), PrayerSaveStatus.saving);
    await persistence(c).flush();
    expect(status(c), PrayerSaveStatus.saved);
    expect((await store.load()).settings.methodId, 'egyptian');
  });

  test('كل دالة تغيير في إعدادات الصلاة تحفظ', () async {
    final c = container();
    Future<PrayerSettings> saved() async {
      await persistence(c).flush();
      return (await store.load()).settings;
    }

    ctl(c).setPrayerMethod('karachi');
    expect((await saved()).methodId, 'karachi');
    ctl(c).setAsrMadhab(AsrMadhab.hanafi);
    expect((await saved()).madhab, AsrMadhab.hanafi);
    ctl(c).setHighLatitudeRule(HighLatitudeRule.middleOfTheNight);
    expect((await saved()).highLatitudeRule, HighLatitudeRule.middleOfTheNight);
    ctl(c).setPrayerAdjustment(Prayer.dhuhr, 45);
    expect((await saved()).adjustments.of(Prayer.dhuhr), 30, reason: 'clamped');
    ctl(c).setPrayerLocation(
      latitude: 24.4539,
      longitude: 54.3773,
      timeZoneId: 'Asia/Dubai',
      label: 'Abu Dhabi',
    );
    expect((await saved()).location?.label, 'Abu Dhabi');
    ctl(c).clearPrayerLocation();
    expect((await saved()).location, isNull);
    expect((await saved()).methodId, 'karachi');
    ctl(c).resetPrayerSettings();
    expect(await saved(), const PrayerSettings());
    expect(await _rows(db), isEmpty);
  });

  test('تغييرات متتالية سريعة: تُكتب الأخيرة', () async {
    final c = container();
    for (final m in CalculationMethod.values) {
      ctl(c).setPrayerMethod(m.id);
    }
    await persistence(c).flush();
    expect(
      (await store.load()).settings.methodId,
      CalculationMethod.values.last.id,
    );
    expect(status(c), PrayerSaveStatus.saved);
  });

  test('إدخال موقع غير صالح لا يغيّر شيئًا ولا يكتب', () async {
    final c = container();
    expect(
      () =>
          ctl(c)
              .setPrayerLocation(latitude: 91, longitude: 0, timeZoneId: 'UTC'),
      throwsArgumentError,
    );
    await persistence(c).flush();
    expect(await _rows(db), isEmpty);
    expect(status(c), PrayerSaveStatus.saved);
  });

  test('فشل الكتابة يظهر «فشل»، وإعادة المحاولة تحفظ آخر حالة', () async {
    final c = container();
    await db.customStatement(
      'CREATE TRIGGER fail_insert BEFORE INSERT ON user_settings '
      "BEGIN SELECT RAISE(ABORT, 'simulated'); END;",
    );
    ctl(c).setPrayerMethod('qatar');
    await persistence(c).flush();
    expect(status(c), PrayerSaveStatus.failed);
    expect(await _rows(db), isEmpty);
    expect(c.read(settingsProvider).prayer.methodId, 'qatar');

    await db.customStatement('DROP TRIGGER fail_insert');
    await persistence(c).retry();
    expect(status(c), PrayerSaveStatus.saved);
    expect((await store.load()).settings.methodId, 'qatar');
  });

  test('الإعدادات المستعادة تصير حالة المتحكم الابتدائية', () {
    final restored = PrayerSettings(
      methodId: 'turkey',
      location: PrayerLocation(
        latitude: 41.0082,
        longitude: 28.9784,
        timeZoneId: 'Europe/Istanbul',
      ),
    );
    final c = container(load: PrayerStartupLoad(settings: restored));
    expect(c.read(settingsProvider).prayer, restored);
  });

  test('منطقة الصلاة مستقلة عن منطقة الساعة بعد الاستعادة', () async {
    final restored = PrayerSettings(
      location: PrayerLocation(
        latitude: 59.9139,
        longitude: 10.7522,
        timeZoneId: 'Europe/Oslo',
      ),
    );
    final c = container(load: PrayerStartupLoad(settings: restored));
    expect(c.read(settingsProvider).timeZoneId, defaultTimeZoneId);
    ctl(c).setTimeZone('Asia/Tokyo');
    await persistence(c).flush();
    expect(c.read(settingsProvider).timeZoneId, 'Asia/Tokyo');
    expect(c.read(settingsProvider).prayer.location?.timeZoneId, 'Europe/Oslo');
    expect(await _rows(db), isEmpty, reason: 'clock zone is not a prayer key');
  });

  test('مشكلات الاستعادة تظهر حتى تُغلق', () {
    final c = container(
      load: const PrayerStartupLoad(
        issues: {PrayerRestoreIssue.unknownTimeZone},
      ),
    );
    expect(c.read(prayerPersistenceProvider).issues, {
      PrayerRestoreIssue.unknownTimeZone,
    });
    persistence(c).dismissIssues();
    expect(c.read(prayerPersistenceProvider).issues, isEmpty);
  });

  group('القراءة الآمنة عند التشغيل', () {
    test('قراءة ناجحة تعيد الإعدادات والمشكلات', () async {
      await store.save(const PrayerSettings(methodId: 'dubai'));
      await db.customStatement(
        "INSERT INTO user_settings VALUES ('prayer.madhab', 'shafii')",
      );
      final load = await loadPrayerSettingsSafely(store);
      expect(load.readFailed, isFalse);
      expect(load.settings.methodId, 'dubai');
      expect(load.issues, {PrayerRestoreIssue.invalidMadhab});
    });

    test('خطأ في القراءة: إعدادات فارغة مع readFailed، ولا كتابة', () async {
      await store.save(const PrayerSettings(methodId: 'tehran'));
      final before = await _rows(db);
      final load = await loadPrayerSettingsSafely(_BrokenReadStore(db));
      expect(load.readFailed, isTrue);
      expect(load.settings, const PrayerSettings());

      final c = container(withStore: _BrokenReadStore(db), load: load);
      expect(c.read(prayerPersistenceProvider).readFailed, isTrue);
      // لا يُقال «محفوظ» عن إعدادات فارغة لم تُقرأ من القاعدة.
      expect(status(c), PrayerSaveStatus.notLoaded);
      c.read(settingsProvider);
      await persistence(c).flush();
      expect(await _rows(db), before, reason: 'nothing overwritten');
      expect(status(c), PrayerSaveStatus.notLoaded);

      // أول تغيير صريح يُحفظ، فتصير الحالة «محفوظ».
      c.read(settingsProvider.notifier).setPrayerMethod('egyptian');
      await persistence(c).flush();
      expect(status(c), PrayerSaveStatus.saved);
      expect(await _rows(db), isNot(before));
    });

    test('قراءة لا تكتمل تنتهي بالمهلة ولا تعطّل التشغيل', () async {
      final load = await loadPrayerSettingsSafely(
        _BrokenReadStore(db, hang: true),
        timeout: const Duration(milliseconds: 50),
      );
      expect(load.readFailed, isTrue);
      expect(load.settings, const PrayerSettings());
    });
  });
}
