import 'dart:io';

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
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';

PrayerSettings _full() => PrayerSettings(
  methodId: 'muslim_world_league',
  madhab: AsrMadhab.hanafi,
  highLatitudeRule: HighLatitudeRule.twilightAngle,
  adjustments: PrayerAdjustments.none.withValue(Prayer.maghrib, 2),
  location: PrayerLocation(
    latitude: 59.9139,
    longitude: 10.7522,
    timeZoneId: 'Europe/Oslo',
    label: 'Oslo',
  ),
);

Future<Map<String, String>> _rows(AtharDatabase db) async => {
  for (final r in await db.select(db.userSettings).get()) r.key: r.value,
};

/// يجعل SQLite يرفض إدراج [key]، لمحاكاة فشل في منتصف الكتابة.
Future<void> _failInsertOf(AtharDatabase db, String key) => db.customStatement(
  'CREATE TRIGGER fail_insert BEFORE INSERT ON user_settings '
  "WHEN NEW.key = '$key' BEGIN SELECT RAISE(ABORT, 'simulated'); END;",
);

void main() {
  setUpAll(TimeZoneService.ensureInitialized);

  late AtharDatabase db;
  late PrayerSettingsStore store;

  setUp(() {
    db = AtharDatabase(NativeDatabase.memory());
    store = PrayerSettingsStore(db);
  });
  tearDown(() => db.close());

  test('قاعدة جديدة: لا إعدادات ولا مشكلات', () async {
    final loaded = await store.load();
    expect(loaded.settings, const PrayerSettings());
    expect(loaded.issues, isEmpty);
  });

  test('حفظ ثم قراءة يعيد الإعدادات كاملة', () async {
    await store.save(_full());
    final loaded = await store.load();
    expect(loaded.settings, _full());
    expect(loaded.issues, isEmpty);
  });

  test('الصفوف المكتوبة هي مفاتيح الترميز نفسها', () async {
    await store.save(_full());
    expect(await _rows(db), encodePrayerSettings(_full()));
  });

  test('الحفظ يستبدل الحالة كاملة: لا تبقى مفاتيح قديمة', () async {
    await store.save(_full());
    await store.save(const PrayerSettings(methodId: 'egyptian'));
    expect(await _rows(db), {
      'prayer.format': '1',
      'prayer.method': 'egyptian',
    });
  });

  test('مسح الموقع يحذف مفاتيح الموقع وحدها', () async {
    await store.save(_full());
    await store.save(_full().copyWith(location: () => null));
    final rows = await _rows(db);
    expect(rows.keys.where((k) => k.startsWith('prayer.location.')), isEmpty);
    expect(rows['prayer.method'], 'muslim_world_league');
    expect((await store.load()).settings.location, isNull);
  });

  test('إعادة الضبط (حفظ الافتراضي) تحذف كل مفاتيح الصلاة', () async {
    await store.save(_full());
    await store.save(const PrayerSettings());
    expect(await _rows(db), isEmpty);
  });

  test('clear يحذف مفاتيح الصلاة فقط', () async {
    await db
        .into(db.userSettings)
        .insert(
          UserSettingsCompanion.insert(key: 'tasbeeh.haptics', value: 'true'),
        );
    await store.save(_full());
    await store.clear();
    expect(await _rows(db), {'tasbeeh.haptics': 'true'});
  });

  test('الحفظ وإعادة الضبط لا يمسان مفاتيح المسبحة', () async {
    await db
        .into(db.userSettings)
        .insert(
          UserSettingsCompanion.insert(key: 'tasbeeh.haptics', value: 'false'),
        );
    await store.save(_full());
    await store.save(const PrayerSettings());
    expect(await _rows(db), {'tasbeeh.haptics': 'false'});
  });

  test('مفتاح يشبه البادئة دون نقطة لا يُحذف', () async {
    await db
        .into(db.userSettings)
        .insert(UserSettingsCompanion.insert(key: 'prayerX', value: 'keep'));
    await store.save(_full());
    await store.clear();
    expect(await _rows(db), {'prayerX': 'keep'});
  });

  test('فشل في منتصف الكتابة يُلغي المعاملة كلها', () async {
    await store.save(const PrayerSettings(methodId: 'egyptian'));
    final before = await _rows(db);
    await _failInsertOf(db, PrayerKeys.latitude);

    await expectLater(store.save(_full()), throwsA(anything));
    expect(await _rows(db), before, reason: 'no half-written state');
  });

  test('بيانات تالفة في القاعدة تُقرأ بتسامح ولا ترمي', () async {
    await db.batch(
      (b) => b.insertAll(db.userSettings, [
        UserSettingsCompanion.insert(key: 'prayer.format', value: '1'),
        UserSettingsCompanion.insert(key: 'prayer.method', value: 'gone'),
        UserSettingsCompanion.insert(
          key: 'prayer.location.latitude',
          value: '999',
        ),
      ]),
    );
    final loaded = await store.load();
    expect(loaded.settings, const PrayerSettings());
    expect(loaded.issues, {
      PrayerRestoreIssue.unknownMethod,
      PrayerRestoreIssue.invalidLocation,
    });
  });

  group('على القرص (محاكاة إغلاق التطبيق وتحديثه)', () {
    late Directory dir;
    setUp(() => dir = Directory.systemTemp.createTempSync('athar_prayer_'));
    tearDown(() => dir.deleteSync(recursive: true));

    test('الإعدادات تبقى بعد إغلاق الملف وفتحه باتصال جديد', () async {
      final file = File('${dir.path}/athar.sqlite');
      final first = AtharDatabase(NativeDatabase(file));
      await PrayerSettingsStore(first).save(_full());
      await first.close();

      final second = AtharDatabase(NativeDatabase(file));
      addTearDown(second.close);
      final loaded = await PrayerSettingsStore(second).load();
      expect(loaded.settings, _full());
      expect(loaded.issues, isEmpty);
      expect(
        (await second.customSelect('PRAGMA user_version').getSingle())
            .read<int>('user_version'),
        second.schemaVersion,
      );
    });
  });
}
