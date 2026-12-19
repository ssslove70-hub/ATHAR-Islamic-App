import 'package:athar/app.dart';
import 'package:athar/features/clock/data/time_zone_service.dart';
import 'package:athar/features/clock/presentation/clock_providers.dart';
import 'package:athar/features/settings/presentation/settings_screen.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

/// 2024-03-11 09:00 UTC = 11:00 بتوقيت غزة = 1 رمضان 1445 (أم القرى).
final _fixedNow = DateTime.utc(2024, 3, 11, 9);

Widget _app() => ProviderScope(
      overrides: [
        clockTickProvider.overrideWith((ref) => Stream.value(_fixedNow)),
      ],
      child: const AtharApp(),
    );

/// مقاس هاتف (الافتراضي في الاختبارات 800×600 يُعد لوحيًا).
void _usePhoneSize(WidgetTester tester) {
  tester.view.physicalSize = const Size(1080, 2340);
  tester.view.devicePixelRatio = 3.0;
  addTearDown(tester.view.reset);
}

void main() {
  setUpAll(TimeZoneService.ensureInitialized);

  testWidgets('العربية افتراضية والاتجاه من اليمين لليسار', (tester) async {
    _usePhoneSize(tester);
    await tester.pumpWidget(_app());
    await tester.pumpAndSettle();

    final dir = Directionality.of(tester.element(find.byKey(const Key('clock-card'))));
    expect(dir, TextDirection.rtl);
    expect(find.text('السلام عليكم'), findsOneWidget);
  });

  testWidgets('الشريط السفلي بخمسة عناصر بالترتيب المطلوب', (tester) async {
    _usePhoneSize(tester);
    await tester.pumpWidget(_app());
    await tester.pumpAndSettle();

    final nav = find.byKey(const Key('bottom-nav'));
    expect(nav, findsOneWidget);
    for (final label in ['الرئيسية', 'القرآن', 'التحفيظ', 'العلوم', 'رفيق أثر']) {
      expect(
        find.descendant(of: nav, matching: find.text(label)),
        findsOneWidget,
        reason: label,
      );
    }
  });

  testWidgets('بطاقة الساعة تعرض التاريخ الهجري وتنبيه الرؤية', (tester) async {
    _usePhoneSize(tester);
    await tester.pumpWidget(_app());
    await tester.pumpAndSettle();

    expect(find.byKey(const Key('clock-time')), findsOneWidget);
    final hijri = find.descendant(
      of: find.byKey(const Key('hijri-date')),
      matching: find.textContaining('رمضان'),
    );
    expect(hijri, findsOneWidget);
    expect(find.byKey(const Key('hijri-disclaimer')), findsOneWidget);
    expect(find.textContaining('Asia/Gaza'), findsOneWidget);
  });

  testWidgets('التنقل إلى تبويب القرآن يعرض «قيد التطوير» مع المرحلة',
      (tester) async {
    _usePhoneSize(tester);
    await tester.pumpWidget(_app());
    await tester.pumpAndSettle();

    await tester.tap(find.descendant(
      of: find.byKey(const Key('bottom-nav')),
      matching: find.text('القرآن'),
    ));
    await tester.pumpAndSettle();

    expect(find.text('قيد التطوير'), findsOneWidget);
    expect(find.textContaining('المرحلة 4'), findsOneWidget);
  });

  testWidgets('الإعدادات: التبديل إلى الإنجليزية يغيّر الاتجاه', (tester) async {
    _usePhoneSize(tester);
    await tester.pumpWidget(_app());
    await tester.pumpAndSettle();

    await tester.tap(find.byKey(const Key('open-settings')));
    await tester.pumpAndSettle();
    expect(find.text('الإعدادات'), findsWidgets);

    await tester.tap(find.text('English'));
    await tester.pumpAndSettle();

    expect(find.text('Settings'), findsWidgets);
    final dir = Directionality.of(tester.element(find.text('Settings').first));
    expect(dir, TextDirection.ltr);
  });

  testWidgets('تعديل الهجري +1 من الإعدادات ينعكس في البطاقة', (tester) async {
    _usePhoneSize(tester);
    await tester.pumpWidget(_app());
    await tester.pumpAndSettle();

    await tester.tap(find.byKey(const Key('open-settings')));
    await tester.pumpAndSettle();
    await tester.scrollUntilVisible(
      find.byKey(const Key('hijri-adjustment')),
      200,
      scrollable: find
          .descendant(
            of: find.byType(SettingsScreen),
            matching: find.byType(Scrollable),
          )
          .first,
    );
    await tester.pumpAndSettle();
    await tester.tap(find.descendant(
      of: find.byKey(const Key('hijri-adjustment')),
      matching: find.text('+1'),
    ));
    await tester.pumpAndSettle();

    await tester.tap(find.byType(BackButton));
    await tester.pumpAndSettle();

    // 1 رمضان + يوم = 2 رمضان (الأرقام قد تُعرض بالأرقام العربية المشرقية).
    final hijriText = tester
        .widget<Text>(
          find.descendant(
            of: find.byKey(const Key('hijri-date')),
            matching: find.textContaining('رمضان'),
          ),
        )
        .data!;
    expect(hijriText, anyOf(startsWith('2 '), startsWith('٢ ')));
    expect(find.textContaining('+1'), findsOneWidget);
  });

  testWidgets('على الأجهزة اللوحية يظهر NavigationRail', (tester) async {
    tester.view.physicalSize = const Size(1600, 1000);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.reset);

    await tester.pumpWidget(_app());
    await tester.pumpAndSettle();

    expect(find.byType(NavigationRail), findsOneWidget);
    expect(find.byKey(const Key('bottom-nav')), findsNothing);
  });
}
