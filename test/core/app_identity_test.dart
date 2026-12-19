import 'dart:convert';
import 'dart:io';

import 'package:athar/core/router/app_router.dart';
import 'package:athar/features/clock/data/time_zone_service.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import '../helpers/test_app.dart';

/// هوية التطبيق: الاسم «أَثَر» والعبارة «رفيقك في القرآن والعلم والعبادة».
/// «رفيق أثر» اسم المساعد الذكي فقط، ولا يظهر اسمًا للتطبيق.
const _appNameAr = 'أَثَر';
const _taglineAr = 'رفيقك في القرآن والعلم والعبادة';

/// المفاتيح الوحيدة المسموح فيها باسم المساعد (تبويبه وبطاقته ووصف ميزته).
const _assistantKeys = {'navAssistant', 'navAssistantShort', 'qaAssistant', 'featureAssistant'};
final _assistantName = RegExp(r'رفيق أ[َ]?ث[َ]?ر|Athar Companion');

Map<String, dynamic> _arb(String lang) =>
    jsonDecode(File('lib/l10n/app_$lang.arb').readAsStringSync()) as Map<String, dynamic>;

void main() {
  test('اسم التطبيق والعبارة في ملفات الترجمة', () {
    expect(_arb('ar')['appTitle'], _appNameAr);
    expect(_arb('ar')['appTagline'], _taglineAr);
    expect(_arb('en')['appTitle'], 'ATHAR');
  });

  test('«رفيق أثر» لا يظهر إلا في مفاتيح المساعد', () {
    for (final lang in ['ar', 'en']) {
      final misplaced = _arb(lang).entries
          .where((e) => !e.key.startsWith('@'))
          .where((e) => e.value is String && _assistantName.hasMatch(e.value as String))
          .map((e) => e.key)
          .where((k) => !_assistantKeys.contains(k));
      expect(misplaced, isEmpty, reason: lang);
      // والمساعد يحتفظ باسمه في موضعه.
      expect(_arb(lang)['navAssistant'], matches(_assistantName), reason: lang);
    }
  });

  test('اسم التطبيق في Android هو «أَثَر»', () {
    final manifest = File('android/app/src/main/AndroidManifest.xml').readAsStringSync();
    expect(manifest, contains('android:label="$_appNameAr"'));
    expect(manifest, isNot(matches(_assistantName)));
  });

  group('في الواجهة', () {
    setUpAll(TimeZoneService.ensureInitialized);

    testWidgets('عنوان التطبيق والشاشة الافتتاحية', (tester) async {
      usePhoneSize(tester);
      final c = makeContainer();
      await tester.pumpWidget(appFor(c));
      await tester.pump();
      final title = tester.widget<MaterialApp>(find.byType(MaterialApp))
          .onGenerateTitle!(tester.element(find.byKey(const Key('splash-screen'))));
      expect(title, _appNameAr);
      expect(find.text(_appNameAr), findsOneWidget);
      expect(find.text(_taglineAr), findsOneWidget);
      expect(find.textContaining(_assistantName), findsNothing);
      await tester.pumpAndSettle();
    });

    testWidgets('رأس الرئيسية وصفحة «عن أثر»', (tester) async {
      usePhoneSize(tester);
      final c = makeContainer();
      await tester.pumpWidget(appFor(c));
      await tester.pumpAndSettle();
      expect(find.text(_appNameAr), findsOneWidget); // رأس الرئيسية
      c.read(appRouterProvider).go(AppRoutes.about);
      await tester.pumpAndSettle();
      expect(find.text(_appNameAr), findsWidgets);
      expect(find.text(_taglineAr), findsOneWidget);
      expect(find.textContaining(_assistantName), findsNothing);
    });

    testWidgets('الإعدادات لا تسمّي التطبيق «رفيق أثر»', (tester) async {
      usePhoneSize(tester);
      final c = makeContainer();
      await tester.pumpWidget(appFor(c));
      await tester.pumpAndSettle();
      c.read(appRouterProvider).go(AppRoutes.settings);
      await tester.pumpAndSettle();
      await tester.scrollUntilVisible(find.byKey(const Key('open-about')), 300,
          scrollable: find.byType(Scrollable).first);
      expect(find.textContaining(_assistantName), findsNothing);
    });
  });
}
