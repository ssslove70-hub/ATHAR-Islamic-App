import 'dart:io';

import 'package:athar/app.dart';
import 'package:athar/core/cloud/cloud_config.dart';
import 'package:athar/core/data/data_providers.dart';
import 'package:athar/core/database/athar_database.dart';
import 'package:athar/core/database/database_provider.dart';
import 'package:athar/core/router/app_router.dart';
import 'package:athar/features/clock/data/time_zone_service.dart';
import 'package:athar/features/prayer/data/prayer_settings_store.dart';
import 'package:athar/features/prayer/presentation/prayer_persistence.dart';
import 'package:drift/drift.dart' show driftRuntimeOptions;
import 'package:drift/native.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_riverpod/misc.dart' show Override;
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

/// تشغيل التطبيق كما يشغّله `lib/main.dart`: الأصول الحقيقية، والموجّه من شاشة
/// البداية، وقاعدة SQLite على القرص في مجلد مؤقت يُحذف بعد الاختبار.
/// [restart] يغلق القاعدة والمزودات ثم يعيد فتح الملف نفسه، كإعادة تشغيل العملية.
class AppHarness {
  AppHarness(this.tester, {this.cloudUrl, this.overrides = const []});

  final WidgetTester tester;
  final String? cloudUrl;
  final List<Override> overrides;
  late final Directory dir;
  late final File dbFile;
  AtharDatabase? db;

  static bool _ready = false;

  Future<void> start() async {
    if (!_ready) {
      TimeZoneService.ensureInitialized();
      driftRuntimeOptions.dontWarnAboutMultipleDatabases = true;
      _ready = true;
    }
    // إدخال النص عبر قناة الاختبار، لا لوحة مفاتيح الجهاز: كتابة وإرسال ثابتان.
    if (!tester.testTextInput.isRegistered) {
      tester.testTextInput.register();
      addTearDown(tester.testTextInput.unregister);
    }
    dir = await Directory.systemTemp.createTemp('athar-it-');
    dbFile = File('${dir.path}/athar.sqlite');
    addTearDown(() async {
      await tester.pumpWidget(const SizedBox());
      await db?.close();
      if (dir.existsSync()) dir.deleteSync(recursive: true);
    });
    await _boot();
  }

  Future<void> restart() async {
    await tester.pumpWidget(const SizedBox());
    await db!.close();
    await _boot();
  }

  Future<void> _boot() async {
    if (!Platform.isAndroid && !Platform.isIOS) {
      // محرك الاختبار على الحاسوب: نافذة بمقاس هاتف عمودي كجهاز Android.
      tester.view.physicalSize = const Size(1080, 2340);
      tester.view.devicePixelRatio = 3.0;
      addTearDown(tester.view.reset);
    }
    final d = db = AtharDatabase(NativeDatabase(dbFile));
    final store = PrayerSettingsStore(d);
    final load = await loadPrayerSettingsSafely(store);
    await tester.pumpWidget(
      ProviderScope(
        key: UniqueKey(),
        overrides: [
          atharDatabaseProvider.overrideWithValue(d),
          prayerSettingsStoreProvider.overrideWithValue(store),
          initialPrayerLoadProvider.overrideWithValue(load),
          cloudConfigProvider.overrideWithValue(
            cloudUrl == null
                ? const CloudConfig(url: '', anonKey: '')
                : CloudConfig(url: cloudUrl!, anonKey: 'anon-test-key'),
          ),
          ...overrides,
        ],
        child: const AtharApp(),
      ),
    );
    // شاشة البداية تنتقل وحدها إلى الرئيسية.
    await until(k('qa-sciences'));
  }

  ProviderContainer get container =>
      ProviderScope.containerOf(tester.element(find.byType(AtharApp)));

  String get location => container.read(appRouterProvider).state.uri.path;

  Future<void> go(String route) async {
    container.read(appRouterProvider).go(route);
    await frames();
  }

  Future<void> push(String route) async {
    container.read(appRouterProvider).push(route);
    await frames();
  }

  /// عنصر بمفتاحه، ولو كان مبنيًا خارج الجزء الظاهر من قائمة قابلة للتمرير.
  static Finder k(String key) => find.byKey(Key(key), skipOffstage: false);

  /// يضخ الإطارات حتى يظهر [finder] (بلا انتظار ثابت)، ويفشل بعد حد أقصى.
  Future<void> until(Finder finder, {int maxFrames = 400}) async {
    for (var i = 0; i < maxFrames; i++) {
      if (finder.evaluate().isNotEmpty) return;
      await tester.pump(const Duration(milliseconds: 25));
    }
    final keys = {
      for (final w in tester.allWidgets)
        if (w.key case ValueKey<String>(:final value)) value,
    };
    fail('not found after $maxFrames frames: $finder\nkeys built: $keys');
  }

  /// ينتظر [f]، ويمرّر القائمة الرئيسية للشاشة إن لم يُبن بعد لأنه بعيد عن
  /// الجزء الظاهر (القوائم الكسولة لا تبني ما بعد حد التخزين).
  Future<void> reveal(Finder f) async {
    for (var i = 0; i < 40; i++) {
      if (f.evaluate().isNotEmpty) return;
      await tester.pump(const Duration(milliseconds: 25));
    }
    for (var i = 0; i < 30 && f.evaluate().isEmpty; i++) {
      final main = _mainScrollable();
      if (main == null) break;
      await tester.drag(main, const Offset(0, -300));
      await frames(4);
    }
    await until(f);
  }

  Finder? _mainScrollable() {
    Element? best;
    var area = 0.0;
    for (final e in find.byType(Scrollable).evaluate()) {
      final s = e.widget as Scrollable;
      if (s.axisDirection != AxisDirection.down) continue;
      final box = e.renderObject as RenderBox?;
      if (box == null || !box.hasSize) continue;
      final a = box.size.width * box.size.height;
      if (a > area) {
        area = a;
        best = e;
      }
    }
    return best == null ? null : find.byElementPredicate((e) => e == best);
  }

  /// يضخ الإطارات حتى يتحقق [cond] (حالة الخادم أو القاعدة).
  Future<void> untilTrue(
    Future<bool> Function() cond, {
    String what = 'condition',
    int maxFrames = 400,
  }) async {
    for (var i = 0; i < maxFrames; i++) {
      if (await cond()) return;
      await tester.pump(const Duration(milliseconds: 25));
    }
    fail('$what not met after $maxFrames frames');
  }

  Future<void> untilGone(Finder finder, {int maxFrames = 400}) async {
    for (var i = 0; i < maxFrames; i++) {
      if (finder.evaluate().isEmpty) return;
      await tester.pump(const Duration(milliseconds: 25));
    }
    fail('still present after $maxFrames frames: $finder');
  }

  /// بضعة إطارات لتستقر الحركات والقراءات غير المتزامنة القصيرة.
  Future<void> frames([int n = 12]) async {
    for (var i = 0; i < n; i++) {
      await tester.pump(const Duration(milliseconds: 25));
    }
  }

  Future<void> tap(Finder f) async {
    await reveal(f);
    // إلى منتصف الشاشة، لا إلى حافتها تحت شريط التنقل.
    await _center(_onstage(f));
    final hit = f.hitTestable();
    await tester.tap(hit.evaluate().isNotEmpty ? hit.first : _onstage(f));
    await frames();
  }

  Future<void> enter(String key, String text) async {
    final f = k(key);
    await reveal(f);
    await _center(_onstage(f));
    await tester.enterText(_onstage(f), text);
    await tester.pump();
  }

  /// النسخة الظاهرة إن وُجدت، لا نسخة فرع مخفي في الغلاف.
  Finder _onstage(Finder f) {
    final on = find.byElementPredicate(
      (e) => f.evaluate().contains(e),
      skipOffstage: true,
    );
    return on.evaluate().isNotEmpty ? on.first : f.first;
  }

  Future<void> _center(Finder f) async {
    final ctx = tester.element(f);
    if (Scrollable.maybeOf(ctx) != null) {
      await Scrollable.ensureVisible(ctx, alignment: 0.5);
    }
    await frames(4);
  }

  /// يختار عنصرًا من قائمة منسدلة بنصه الظاهر.
  Future<void> choose(String dropdown, String label) async {
    await tap(k(dropdown));
    await tap(find.text(label).last);
  }

  /// لا شاشة خطأ ولا استثناء غير معالج.
  void expectHealthy() {
    expect(tester.takeException(), isNull);
    expect(find.byType(ErrorWidget), findsNothing);
  }
}
