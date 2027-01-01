import 'package:athar/core/cloud/cloud_config.dart';
import 'package:athar/core/data/data_providers.dart';
import 'package:athar/core/database/athar_database.dart';
import 'package:athar/core/database/database_provider.dart';
import 'package:athar/core/router/app_router.dart';
import 'package:athar/features/clock/data/time_zone_service.dart';
import 'package:athar/features/settings/presentation/settings_controller.dart';
import 'package:drift/native.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import '../helpers/test_app.dart';
import 'isnad_screens_test.dart' show settle;

void main() {
  setUpAll(TimeZoneService.ensureInitialized);

  Future<ProviderContainer> setup(
    WidgetTester tester, {
    CloudConfig config = const CloudConfig(url: '', anonKey: ''),
    String lang = 'ar',
    ThemeMode theme = ThemeMode.light,
  }) async {
    usePhoneSize(tester);
    final db = AtharDatabase(NativeDatabase.memory());
    addTearDown(() => tester.runAsync(db.close));
    final c = makeContainer(
      overrides: [
        atharDatabaseProvider.overrideWithValue(db),
        cloudConfigProvider.overrideWithValue(config),
      ],
    );
    c.read(settingsProvider.notifier)
      ..setLanguage(lang)
      ..setThemeMode(theme);
    await tester.pumpWidget(appFor(c));
    await settle(tester);
    return c;
  }

  test('only https (or localhost) with a key counts as configured', () {
    expect(const CloudConfig(url: '', anonKey: '').isConfigured, isFalse);
    expect(
      const CloudConfig(url: 'https://x.supabase.co', anonKey: '').isConfigured,
      isFalse,
    );
    expect(
      const CloudConfig(url: 'http://x.supabase.co', anonKey: 'k').isConfigured,
      isFalse,
    );
    expect(
      const CloudConfig(
        url: 'https://x.supabase.co/rest',
        anonKey: 'k',
      ).isConfigured,
      isFalse,
    );
    expect(
      const CloudConfig(
        url: 'https://x.supabase.co',
        anonKey: 'k',
      ).isConfigured,
      isTrue,
    );
    expect(
      const CloudConfig(
        url: 'http://127.0.0.1:54321',
        anonKey: 'k',
      ).isConfigured,
      isTrue,
    );
    // نسخة الاختبار تُبنى بلا --dart-define: محلية بالكامل.
    expect(CloudConfig.fromEnvironment.isConfigured, isFalse);
  });

  testWidgets('from settings: a build without a server explains local mode', (
    tester,
  ) async {
    final c = await setup(tester);
    c.read(appRouterProvider).go(AppRoutes.settings);
    await settle(tester);
    final open = find.byKey(const Key('open-account'));
    await tester.scrollUntilVisible(
      open,
      200,
      scrollable: find.byType(Scrollable).first,
    );
    // العنصر قد يقع تحت شريط التنقل السفلي؛ نستدعي فعله مباشرة.
    tester.widget<ListTile>(open).onTap!();
    await settle(tester);
    expect(find.byKey(const Key('account-local-only')), findsOneWidget);
    expect(find.byKey(const Key('account-email')), findsNothing);
  });

  testWidgets(
    'a configured build shows the guest sign-in form and checks input',
    (tester) async {
      // لا اتصال يحدث قبل الضغط على الدخول؛ الإدخال الخاطئ يُرفض محليًا.
      final c = await setup(
        tester,
        config: const CloudConfig(
          url: 'http://127.0.0.1:9',
          anonKey: 'test-key',
        ),
      );
      c.read(appRouterProvider).go(AppRoutes.account);
      await settle(tester);
      expect(find.byKey(const Key('account-email')), findsOneWidget);
      expect(find.textContaining('تنتقل بياناتك الحالية'), findsOneWidget);
      await tester.enterText(
        find.byKey(const Key('account-email')),
        'no-at-sign',
      );
      await tester.enterText(
        find.byKey(const Key('account-password')),
        'short',
      );
      await tester.tap(find.byKey(const Key('account-sign-in')));
      await settle(tester);
      expect(find.byKey(const Key('account-message')), findsOneWidget);
      expect(c.read(currentOwnerIdProvider).value, isNotNull);
    },
  );

  for (final (lang, theme) in [
    ('en', ThemeMode.dark),
    ('ar', ThemeMode.dark),
  ]) {
    testWidgets('account screen renders: $lang, ${theme.name}', (tester) async {
      final c = await setup(
        tester,
        lang: lang,
        theme: theme,
        config: const CloudConfig(
          url: 'http://127.0.0.1:9',
          anonKey: 'test-key',
        ),
      );
      c.read(appRouterProvider).go(AppRoutes.account);
      await settle(tester);
      expect(tester.takeException(), isNull);
      expect(
        Directionality.of(tester.element(find.byType(Scaffold).last)),
        lang == 'ar' ? TextDirection.rtl : TextDirection.ltr,
      );
    });
  }
}
