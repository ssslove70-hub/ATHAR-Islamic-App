import 'package:athar/core/router/app_router.dart';
import 'package:athar/core/widgets/athar_motion.dart';
import 'package:athar/features/clock/data/time_zone_service.dart';
import 'package:athar/features/qibla/domain/qibla_calculator.dart';
import 'package:athar/features/qibla/presentation/compass_dial.dart';
import 'package:athar/features/settings/domain/app_settings.dart';
import 'package:athar/features/settings/presentation/settings_controller.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import '../helpers/test_app.dart';

Future<ProviderContainer> _open(WidgetTester tester, String route) async {
  usePhoneSize(tester);
  final c = makeContainer();
  await tester.pumpWidget(appFor(c));
  await tester.pumpAndSettle();
  c.read(appRouterProvider).go(route);
  await tester.pumpAndSettle();
  return c;
}

/// أي نص يشبه وقتًا فعليًا (مثل 04:52 أو ٤:٥٢).
final _timeLike = RegExp(r'[0-9٠-٩]{1,2}:[0-9٠-٩]{2}');

Iterable<String> _texts(WidgetTester tester) => tester
    .widgetList<Text>(find.byType(Text))
    .map((t) => t.data ?? t.textSpan?.toPlainText() ?? '');

void main() {
  setUpAll(TimeZoneService.ensureInitialized);

  group('الصدق في العرض (لا وظائف أو بيانات وهمية)', () {
    testWidgets('شاشة الصلاة لا تعرض أي وقت صلاة قبل اختيار الطريقة والموقع',
        (tester) async {
      await _open(tester, AppRoutes.prayer);
      expect(_texts(tester).where(_timeLike.hasMatch), isEmpty);
      expect(find.text('حدّد موقعك وطريقة الحساب'), findsOneWidget);
      expect(find.text('لم تُختر طريقة الحساب'), findsOneWidget);
      expect(find.text('لم يُحدَّد الموقع'), findsOneWidget);
      expect(find.byKey(const Key('prayer-open-settings')), findsOneWidget);
    });

    testWidgets('بطاقة الصلاة في الرئيسية بلا أوقات مخترعة', (tester) async {
      await _open(tester, AppRoutes.home);
      final card = find.byKey(const Key('prayer-card'));
      final times = tester
          .widgetList<Text>(find.descendant(of: card, matching: find.byType(Text)))
          .map((t) => t.data ?? '')
          .where(_timeLike.hasMatch);
      expect(times, isEmpty);
    });

    // تغيير مقصود في P5: القبلة صارت تُحسب، فالصدق هنا أن لا زاوية بلا موقع،
    // وأن الزاوية المعروضة بموقع هي قيمة المحرك نفسها.
    testWidgets('القبلة: بلا موقع لا زاوية ولا خط، والقرص ثابت لا يقرأ مستشعرًا', (tester) async {
      await _open(tester, AppRoutes.qibla);
      expect(find.byType(CompassDial), findsOneWidget);
      expect(tester.widget<CompassDial>(find.byType(CompassDial)).qiblaBearing, isNull);
      expect(find.byKey(const Key('qibla-line')), findsNothing);
      expect(find.byIcon(Icons.navigation_rounded), findsNothing);
      expect(_texts(tester).where((t) => RegExp(r'[0-9٠-٩]+\s*°').hasMatch(t)), isEmpty);
      expect(find.byKey(const Key('qibla-no-location')), findsOneWidget);
      expect(find.text('اتجاه محسوب، لا بوصلة حية'), findsOneWidget);
    });

    testWidgets('القبلة: بموقع تُعرض زاوية المحرك نفسها، لا قيمة ثابتة', (tester) async {
      final c = await _open(tester, AppRoutes.qibla);
      c.read(settingsProvider.notifier).setPrayerLocation(
            latitude: 51.5074,
            longitude: -0.1278,
            timeZoneId: 'Europe/London',
          );
      await tester.pumpAndSettle();
      final expected = qiblaBearing(51.5074, -0.1278);
      final dial = tester.widget<CompassDial>(find.byType(CompassDial));
      expect(dial.qiblaBearing, expected);
      final digits = expected.toStringAsFixed(1).split('').map((ch) {
        final d = int.tryParse(ch);
        return d == null ? '٫' : String.fromCharCode(0x0660 + d);
      }).join();
      expect(find.textContaining('$digits°'), findsOneWidget);
    });

    testWidgets('المساعد غير متصل: الإدخال والإرسال والصوت معطلة', (tester) async {
      await _open(tester, AppRoutes.assistant);
      final input = tester.widget<TextField>(find.byKey(const Key('assistant-input')));
      expect(input.enabled, isFalse);
      final send = tester.widget<IconButton>(find.byKey(const Key('assistant-send')));
      expect(send.onPressed, isNull);
      expect(find.byKey(const Key('assistant-status')), findsOneWidget);
      await tester.scrollUntilVisible(find.byKey(const Key('assistant-anatomy')), 200,
          scrollable: find.byType(Scrollable).first);
      expect(find.byKey(const Key('assistant-anatomy')), findsOneWidget);
    });

    testWidgets('التحفيظ: لا نسب مئوية ولا تقدم وهمي', (tester) async {
      await _open(tester, AppRoutes.memorization);
      expect(_texts(tester).where((t) => RegExp(r'[0-9٠-٩]+\s*[%٪]').hasMatch(t)), isEmpty);
      expect(find.byKey(const Key('hifz-progress')), findsOneWidget);
    });

    // تغيّر عمدًا مع تضمين Tanzil: قائمة السور صارت من البيانات المحققة،
    // فلا يُشترط غياب «الفاتحة»، بل أن يكون اسمها داخل الفهرس المحقق فقط،
    // وألا تُعرض آيات قبل اعتماد الخط العثماني.
    testWidgets('القرآن: البحث معطل، والسور من بيانات Tanzil فقط، ولا آيات', (tester) async {
      await _open(tester, AppRoutes.quran);
      final search = tester.widget<TextField>(find.byKey(const Key('quran-search')));
      expect(search.enabled, isFalse);
      final fatiha = find.text('الفاتحة', skipOffstage: false);
      expect(
        find.descendant(of: find.byKey(const Key('surah-1'), skipOffstage: false), matching: fatiha),
        findsNWidgets(fatiha.evaluate().length),
      );
      final ayah = tanzilFromFiles().ayahs[1].text;
      expect(find.textContaining(ayah, skipOffstage: false), findsNothing);
      expect(find.textContaining('المرحلة 4'), findsOneWidget);
    });

    testWidgets('الأذكار: الفئة الداخلية بلا نصوص أذكار', (tester) async {
      await _open(tester, AppRoutes.adhkarCategory('morning'));
      expect(find.textContaining('أصبحنا'), findsNothing);
      expect(find.text('لم يُضف متن هذا القسم بعد'), findsOneWidget);
    });
  });

  group('الساعة والتقويم', () {
    testWidgets('التبديل إلى الساعة التناظرية يحدّث الإعداد', (tester) async {
      final c = await _open(tester, AppRoutes.calendar);
      expect(find.byKey(const Key('calendar-digital')), findsOneWidget);
      await tester.tap(find.text('تناظرية'));
      await tester.pumpAndSettle();
      expect(c.read(settingsProvider).clockFace, ClockFace.analog);
      expect(find.byKey(const Key('analog-clock')), findsOneWidget);
    });

    testWidgets('عرض الشهر: الهجري 30 يومًا لرمضان 1445، والميلادي 31 لمارس', (tester) async {
      await _open(tester, AppRoutes.calendar);
      final hijriGrid = find.byKey(const Key('hijri-month-grid'));
      await tester.scrollUntilVisible(hijriGrid, 200,
          scrollable: find.byType(Scrollable).first);
      // عنوان الشهر من أم القرى، وآخر خلية هي 30 رمضان (= 9 أبريل 2024).
      expect(find.descendant(of: hijriGrid, matching: find.textContaining('رمضان ١٤٤٥')),
          findsOneWidget);
      expect(find.descendant(of: hijriGrid, matching: find.text('٣٠')), findsWidgets);

      await tester.scrollUntilVisible(find.byKey(const Key('month-mode')), -200,
          scrollable: find.byType(Scrollable).first);
      await tester.tap(find.descendant(
        of: find.byKey(const Key('month-mode')),
        matching: find.text('التاريخ الميلادي'),
      ));
      await tester.pumpAndSettle();
      final gregGrid = find.byKey(const Key('gregorian-month-grid'));
      await tester.scrollUntilVisible(gregGrid, 200,
          scrollable: find.byType(Scrollable).first);
      expect(find.descendant(of: gregGrid, matching: find.text('٣١')), findsWidgets);
    });

    testWidgets('السنة الهجرية بلا فاصل آلاف', (tester) async {
      await _open(tester, AppRoutes.home);
      final hijri = find.descendant(
        of: find.byKey(const Key('hijri-date')),
        matching: find.textContaining('رمضان'),
      );
      final text = tester.widget<Text>(hijri).data!;
      // ١٤٤٥ بالأرقام العربية المشرقية، كباقي أرقام البطاقة، وبلا فاصل آلاف.
      expect(text, contains('١٤٤٥'));
      expect(text, isNot(matches(RegExp('[0-9]'))));
      expect(text, isNot(matches(RegExp('[,٬]'))));
    });

    testWidgets('أرقام الهجري والميلادي من نظام واحد في الإنجليزية', (tester) async {
      final c = await _open(tester, AppRoutes.home);
      c.read(settingsProvider.notifier).setLanguage('en');
      await tester.pumpAndSettle();
      final hijri = find.descendant(
        of: find.byKey(const Key('hijri-date')),
        matching: find.textContaining('1445'),
      );
      expect(hijri, findsOneWidget);
    });
  });

  group('المظهر والإعدادات', () {
    testWidgets('تغيير المظهر من الإعدادات يطبَّق على التطبيق', (tester) async {
      final c = await _open(tester, AppRoutes.settings);
      final selector = find.byKey(const Key('theme-selector'));
      expect(selector, findsOneWidget);
      c.read(settingsProvider.notifier).setThemeMode(ThemeMode.dark);
      await tester.pumpAndSettle();
      final app = tester.widget<MaterialApp>(find.byType(MaterialApp));
      expect(app.themeMode, ThemeMode.dark);
      expect(app.darkTheme!.brightness, Brightness.dark);
    });

    testWidgets('حجم الخط ينعكس على مقياس النص', (tester) async {
      final c = await _open(tester, AppRoutes.home);
      c.read(settingsProvider.notifier).setFontScale(1.5);
      await tester.pumpAndSettle();
      final ctx = tester.element(find.byKey(const Key('clock-card')));
      expect(MediaQuery.textScalerOf(ctx).scale(10), closeTo(15, 0.01));
    });

    testWidgets('صفحة «حول» تعرض الإصدار وزر التراخيص', (tester) async {
      await _open(tester, AppRoutes.about);
      expect(find.byKey(const Key('about-version')), findsOneWidget);
      expect(find.textContaining('1.0.0'), findsWidgets);
      await tester.scrollUntilVisible(find.byKey(const Key('show-licenses')), 200,
          scrollable: find.byType(Scrollable).first);
      await tester.tap(find.byKey(const Key('show-licenses')));
      await tester.pumpAndSettle();
      expect(find.byType(LicensePage), findsOneWidget);
    });
  });

  group('الحركة', () {
    testWidgets('تقليل الحركة: لا تحريك عند تفعيله في النظام', (tester) async {
      late bool reduced;
      await tester.pumpWidget(MediaQuery(
        data: const MediaQueryData(disableAnimations: true),
        child: Builder(builder: (context) {
          reduced = reduceMotion(context);
          return const Directionality(
            textDirection: TextDirection.rtl,
            child: AtharFadeIn(child: Text('x')),
          );
        }),
      ));
      expect(reduced, isTrue);
      // بلا تحريك: لا TweenAnimationBuilder ولا Opacity.
      expect(find.byType(TweenAnimationBuilder<double>), findsNothing);
      expect(find.byType(Opacity), findsNothing);
    });

    testWidgets('دون تقليل الحركة: ظهور ناعم ينتهي بشفافية كاملة', (tester) async {
      await tester.pumpWidget(const Directionality(
        textDirection: TextDirection.rtl,
        child: AtharFadeIn(child: Text('x')),
      ));
      expect(find.byType(TweenAnimationBuilder<double>), findsOneWidget);
      await tester.pumpAndSettle();
      expect(tester.widget<Opacity>(find.byType(Opacity)).opacity, 1);
    });

    testWidgets('التطبيق يعمل كاملًا مع تقليل الحركة', (tester) async {
      usePhoneSize(tester);
      tester.platformDispatcher.accessibilityFeaturesTestValue =
          const FakeAccessibilityFeatures(disableAnimations: true);
      addTearDown(tester.platformDispatcher.clearAccessibilityFeaturesTestValue);
      final c = makeContainer();
      await tester.pumpWidget(appFor(c));
      await tester.pumpAndSettle();
      c.read(appRouterProvider).go(AppRoutes.qibla);
      await tester.pumpAndSettle();
      expect(find.byType(CompassDial), findsOneWidget);
      expect(tester.takeException(), isNull);
    });
  });
}
