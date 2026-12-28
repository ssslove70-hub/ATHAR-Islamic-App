import 'dart:io';

import 'package:athar/app.dart';
import 'package:athar/core/database/athar_database.dart';
import 'package:athar/core/database/database_provider.dart';
import 'package:athar/core/router/app_router.dart';
import 'package:athar/features/clock/data/time_zone_service.dart';
import 'package:athar/features/clock/presentation/clock_providers.dart';
import 'package:athar/features/prayer/data/prayer_settings_codec.dart';
import 'package:athar/features/prayer/data/prayer_settings_store.dart';
import 'package:athar/features/prayer/domain/calculation_method.dart';
import 'package:athar/features/prayer/domain/prayer_calculator.dart';
import 'package:athar/features/prayer/domain/prayer_settings.dart';
import 'package:athar/features/prayer/presentation/prayer_persistence.dart';
import 'package:athar/features/settings/presentation/settings_controller.dart';
import 'package:drift/native.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:intl/intl.dart' show DateFormat;
import 'package:material_ui/material_ui.dart';

import '../helpers/test_app.dart';

// موقع للاختبار فقط: مكة، Asia/Riyadh.
const _lat = 21.427009;
const _lon = 39.828685;

String _fajrEn() {
  final fajr = PrayerCalculator(
    latitude: _lat,
    longitude: _lon,
    method: CalculationMethod.ummAlQura,
  ).timesFor(DateTime.utc(2024, 3, 11))!.fajr;
  final local = TimeZoneService.inZone(fajr, 'Asia/Riyadh');
  return '${DateFormat('hh:mm', 'en').format(local)} '
      '${DateFormat('a', 'en').format(local)}';
}

/// تشغيل كما في main.dart: قاعدة، ومخزن، وقراءة آمنة قبل أول إطار.
Future<ProviderContainer> _launch(
  WidgetTester tester,
  AtharDatabase db, {
  PrayerStartupLoad? load,
  String lang = 'en',
}) async {
  usePhoneSize(tester);
  final store = PrayerSettingsStore(db);
  final startup =
      load ?? (await tester.runAsync(() => loadPrayerSettingsSafely(store)))!;
  final c = ProviderContainer(
    overrides: [
      clockTickProvider.overrideWith((ref) => Stream.value(fixedNow)),
      atharDatabaseProvider.overrideWithValue(db),
      prayerSettingsStoreProvider.overrideWithValue(store),
      initialPrayerLoadProvider.overrideWithValue(startup),
    ],
  );
  addTearDown(c.dispose);
  c.read(settingsProvider.notifier).setLanguage(lang);
  await tester.pumpWidget(
    UncontrolledProviderScope(container: c, child: const AtharApp()),
  );
  await tester.pumpAndSettle();
  c.read(appRouterProvider).go(AppRoutes.prayer);
  await tester.pumpAndSettle();
  return c;
}

Future<void> _flush(WidgetTester tester, ProviderContainer c) async {
  await tester.runAsync(
    () => c.read(prayerPersistenceProvider.notifier).flush(),
  );
  await tester.pumpAndSettle();
}

/// يمرّر القائمة حتى يُبنى [f] ويظهر كاملًا (القائمة كسولة).
Future<void> _reveal(WidgetTester tester, Finder f) async {
  if (f.evaluate().isEmpty) {
    await tester.scrollUntilVisible(
      f,
      300,
      scrollable: find.byType(Scrollable).first,
      maxScrolls: 80,
    );
  }
  await tester.ensureVisible(f);
  await tester.pumpAndSettle();
}

void main() {
  setUpAll(TimeZoneService.ensureInitialized);

  testWidgets('الإعدادات تبقى بعد إغلاق التطبيق وإعادة فتحه من الملف نفسه', (
    tester,
  ) async {
    final dir = Directory.systemTemp.createTempSync('athar_restart_');
    addTearDown(() => dir.deleteSync(recursive: true));
    final file = File('${dir.path}/athar.sqlite');

    // التشغيل الأول: لا إعدادات، ثم يختار المستخدم الطريقة والموقع.
    final db1 = AtharDatabase(NativeDatabase(file));
    final first = await _launch(tester, db1);
    expect(find.text('Set your location and calculation method'), findsOne);
    first.read(settingsProvider.notifier)
      ..setPrayerMethod('umm_al_qura')
      ..setPrayerLocation(
        latitude: _lat,
        longitude: _lon,
        timeZoneId: 'Asia/Riyadh',
        label: 'Makkah',
      );
    await _flush(tester, first);
    expect(find.text(_fajrEn()), findsOneWidget);
    final saved = first.read(settingsProvider).prayer;
    await tester.pumpWidget(const SizedBox.shrink());
    first.dispose();
    await tester.runAsync(db1.close);

    // التشغيل الثاني: اتصال جديد بالملف نفسه.
    final db2 = AtharDatabase(NativeDatabase(file));
    addTearDown(() => tester.runAsync(db2.close));
    final second = await _launch(tester, db2);
    final restored = second.read(settingsProvider).prayer;
    expect(restored.methodId, saved.methodId);
    expect(restored.location?.label, 'Makkah');
    expect(restored.location?.timeZoneId, 'Asia/Riyadh');
    expect(find.text(_fajrEn()), findsOneWidget);
    expect(find.byKey(const Key('prayer-restore-banner')), findsNothing);
    await _reveal(tester, find.textContaining('Saved on this device'));
    expect(find.textContaining('Saved on this device'), findsOneWidget);
  });

  testWidgets('منطقة محفوظة لم تعد معروفة: لافتة بالسبب، والإغلاق يخفيها', (
    tester,
  ) async {
    final db = AtharDatabase(NativeDatabase.memory());
    addTearDown(() => tester.runAsync(db.close));
    await tester.runAsync(
      () => db.batch(
        (b) => b.insertAll(db.userSettings, [
          for (final e in {
            ...encodePrayerSettings(
              const PrayerSettings(methodId: 'umm_al_qura'),
            ),
            PrayerKeys.latitude: '21.4270',
            PrayerKeys.longitude: '39.8287',
            PrayerKeys.timeZone: 'Asia/Old_Zone_Name',
          }.entries)
            UserSettingsCompanion.insert(key: e.key, value: e.value),
        ]),
      ),
    );
    final c = await _launch(tester, db);
    expect(find.byKey(const Key('prayer-restore-banner')), findsOneWidget);
    expect(
      find.textContaining('time zone is no longer recognised'),
      findsOneWidget,
    );
    expect(c.read(settingsProvider).prayer.methodId, 'umm_al_qura');
    expect(c.read(settingsProvider).prayer.location, isNull);
    await tester.tap(find.byKey(const Key('prayer-restore-dismiss')));
    await tester.pumpAndSettle();
    expect(find.byKey(const Key('prayer-restore-banner')), findsNothing);
  });

  testWidgets('تعذّر القراءة: لافتة عربية، ولا كتابة فوق المحفوظ', (
    tester,
  ) async {
    final db = AtharDatabase(NativeDatabase.memory());
    addTearDown(() => tester.runAsync(db.close));
    await _launch(
      tester,
      db,
      lang: 'ar',
      load: const PrayerStartupLoad(readFailed: true),
    );
    final banner = find.byKey(const Key('prayer-restore-banner'));
    expect(banner, findsOneWidget);
    expect(
      find.descendant(
        of: banner,
        matching: find.textContaining('تعذّرت قراءة إعدادات الصلاة المحفوظة'),
      ),
      findsOneWidget,
    );
    // سطر الحالة في الإعدادات لا يقول «محفوظة» عن إعدادات لم تُقرأ،
    // بل يكرر السبب.
    final c = ProviderScope.containerOf(tester.element(banner));
    c.read(appRouterProvider).go(AppRoutes.prayerSettings);
    await tester.pumpAndSettle();
    final note = find.byKey(
      const Key('prayer-settings-not-saved'),
      skipOffstage: false,
    );
    await _reveal(tester, note);
    expect(find.textContaining('محفوظة على هذا الجهاز'), findsNothing);
    expect(
      find.descendant(
        of: note,
        matching: find.textContaining('تعذّرت قراءة إعدادات الصلاة المحفوظة'),
      ),
      findsOneWidget,
    );
    final rows = await tester.runAsync(() => db.select(db.userSettings).get());
    expect(rows, isEmpty);
  });

  testWidgets('فشل الحفظ يظهر مع زر إعادة المحاولة، والمحاولة تنجح', (
    tester,
  ) async {
    final db = AtharDatabase(NativeDatabase.memory());
    addTearDown(() => tester.runAsync(db.close));
    final c = await _launch(tester, db);
    await tester.runAsync(
      () => db.customStatement(
        'CREATE TRIGGER fail_insert BEFORE INSERT ON user_settings '
        "BEGIN SELECT RAISE(ABORT, 'simulated'); END;",
      ),
    );
    c.read(settingsProvider.notifier)
      ..setPrayerMethod('umm_al_qura')
      ..setPrayerLocation(
        latitude: _lat,
        longitude: _lon,
        timeZoneId: 'Asia/Riyadh',
      );
    await _flush(tester, c);
    final retry = find.byKey(const Key('prayer-save-retry'));
    await _reveal(tester, retry);
    expect(find.textContaining("Couldn't save on this device"), findsOne);

    await tester.runAsync(() => db.customStatement('DROP TRIGGER fail_insert'));
    await tester.tap(retry);
    await _flush(tester, c);
    expect(retry, findsNothing);
    expect(find.textContaining('Saved on this device'), findsOneWidget);
    final loaded = await tester.runAsync(() => PrayerSettingsStore(db).load());
    // الحفظ يقرّب الإحداثيات لأربع منازل عمدًا (PRIVACY.md)، فالمقارنة بالصيغة المحفوظة.
    expect(
      encodePrayerSettings(loaded!.settings),
      encodePrayerSettings(c.read(settingsProvider).prayer),
    );
    expect(loaded.settings.location!.latitude, 21.427);
    expect(loaded.settings.location!.longitude, 39.8287);
  });
}
