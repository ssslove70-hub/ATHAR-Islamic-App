import 'package:athar/app.dart';
import 'package:athar/core/router/app_router.dart';
import 'package:athar/core/theme/app_theme.dart';
import 'package:athar/core/widgets/athar_navigation_bar.dart';
import 'package:athar/features/clock/data/time_zone_service.dart';
import 'package:athar/features/clock/presentation/clock_providers.dart';
import 'package:athar/features/research_search/data/external_link_launcher.dart';
import 'package:athar/features/research_search/domain/research_sources.dart';
import 'package:athar/features/research_search/presentation/research_source_view.dart';
import 'package:athar/features/settings/presentation/settings_controller.dart';
import 'package:athar/l10n/generated/app_localizations.dart';
import 'package:flutter/semantics.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../helpers/test_app.dart';

/// مسجّل يحل محل المتصفح: يحفظ الروابط ولا يفتح شيئًا.
class _FakeLauncher implements ExternalLinkLauncher {
  _FakeLauncher({this.result = true});

  final bool result;
  final opened = <Uri>[];

  @override
  Future<bool> open(Uri uri) async {
    opened.add(uri);
    return result;
  }
}

String _location(ProviderContainer c) {
  final config = c.read(appRouterProvider).routerDelegate.currentConfiguration;
  final last = config.last;
  return last is ImperativeRouteMatch ? last.matches.uri.path : config.uri.path;
}

Future<void> _tapVisible(WidgetTester tester, Finder f) async {
  await tester.scrollUntilVisible(f, 200, scrollable: find.byType(Scrollable).first);
  await tester.pumpAndSettle();
  await tester.tap(f);
  await tester.pumpAndSettle();
}

/// يفتح التطبيق على شاشة البحث مع مسجّل روابط وحافظة مراقَبة.
Future<(ProviderContainer, _FakeLauncher, List<String>)> _pumpResearch(
  WidgetTester tester, {
  bool launchResult = true,
  String lang = 'ar',
  ThemeMode mode = ThemeMode.light,
  bool tablet = false,
}) async {
  tablet ? useTabletSize(tester) : usePhoneSize(tester);
  final launcher = _FakeLauncher(result: launchResult);
  final clipboard = <String>[];
  tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(SystemChannels.platform, (call) async {
    if (call.method == 'Clipboard.setData') {
      clipboard.add((call.arguments as Map)['text'] as String);
    }
    return null;
  });
  addTearDown(() => tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(SystemChannels.platform, null));

  final c = ProviderContainer(
    overrides: [
      clockTickProvider.overrideWith((ref) => Stream.value(fixedNow)),
      externalLinkLauncherProvider.overrideWithValue(launcher),
    ],
  );
  addTearDown(c.dispose);
  c.read(settingsProvider.notifier)
    ..setLanguage(lang)
    ..setThemeMode(mode);
  await tester.pumpWidget(UncontrolledProviderScope(container: c, child: const AtharApp()));
  await tester.pumpAndSettle();
  c.read(appRouterProvider).go(AppRoutes.researchSearch);
  await tester.pumpAndSettle();
  return (c, launcher, clipboard);
}

/// القائمة تبني عناصرها عند الاقتراب منها، فيُمرَّر إليها أولًا.
Future<void> _scrollTo(WidgetTester tester, Finder f) async {
  await tester.scrollUntilVisible(f, 200, scrollable: find.byType(Scrollable).first);
  await tester.pumpAndSettle();
}

/// يُظهر عنصرًا في القائمة الكسولة أينما كان (فوق الموضع الحالي أو تحته).
Future<void> _reveal(WidgetTester tester, Finder f) async {
  final scrollable = find.byType(Scrollable).first;
  for (final delta in const [300.0, -300.0]) {
    if (f.evaluate().isNotEmpty) break;
    try {
      await tester.scrollUntilVisible(f, delta, scrollable: scrollable, maxScrolls: 80);
    } catch (_) {
      // يجرب الاتجاه الآخر؛ إن لم يوجد العنصر يفشل ensureVisible أدناه.
    }
  }
  await tester.ensureVisible(f);
  await tester.pumpAndSettle();
}

void main() {
  setUpAll(TimeZoneService.ensureInitialized);

  testWidgets('بطاقة العلوم تفتح البحث الموحّد ضمن تبويب العلوم، والرجوع يعود إليه', (tester) async {
    usePhoneSize(tester);
    final c = makeContainer();
    await tester.pumpWidget(appFor(c));
    await tester.pumpAndSettle();
    c.read(appRouterProvider).go(AppRoutes.sciences);
    await tester.pumpAndSettle();

    await _tapVisible(tester, find.byKey(const Key('science-research-search')));
    expect(_location(c), '/sciences/research-search');
    expect(find.byKey(const Key('research-query')), findsOneWidget);
    // ما زال داخل إطار التبويبات، والتبويبات خمسة كما هي.
    final nav = tester.widget<AtharNavigationBar>(find.byKey(const Key('bottom-nav')));
    expect(nav.destinations, hasLength(5));
    expect(nav.selectedIndex, 3);

    await tester.tap(find.byType(BackButton));
    await tester.pumpAndSettle();
    expect(_location(c), AppRoutes.sciences);
    expect(tester.takeException(), isNull);
  });

  testWidgets('المسار لا يتعارض مع أقسام العلوم', (tester) async {
    final (c, _, _) = await _pumpResearch(tester);
    c.read(appRouterProvider).go(AppRoutes.scienceSection('hadith'));
    await tester.pumpAndSettle();
    expect(_location(c), AppRoutes.scienceSection('hadith'));
    expect(find.byKey(const Key('research-query')), findsNothing);
  });

  testWidgets('الكتابة والنسخ: زر النسخ معطّل والحقل فارغ، وينسخ العبارة المكتوبة', (tester) async {
    final (_, _, clipboard) = await _pumpResearch(tester);
    final field = find.byKey(const Key('research-query'), skipOffstage: false);
    final copy = find.byKey(const Key('research-copy'), skipOffstage: false);
    await tester.ensureVisible(copy);
    await tester.pumpAndSettle();
    expect(tester.widget<FilledButton>(copy).onPressed, isNull);

    await tester.ensureVisible(field);
    await tester.pumpAndSettle();
    await tester.enterText(field, '  الصبر  ');
    await tester.pump();
    await tester.ensureVisible(copy);
    await tester.pumpAndSettle();
    expect(tester.widget<FilledButton>(copy).onPressed, isNotNull);

    await tester.tap(copy);
    await tester.pumpAndSettle();
    expect(clipboard, ['الصبر']);
    expect(find.text('نُسخت العبارة. الصقها في خانة البحث داخل موقع المصدر.'), findsOneWidget);

    final clear = find.byKey(const Key('research-clear'), skipOffstage: false);
    await tester.ensureVisible(clear);
    await tester.pumpAndSettle();
    await tester.tap(clear);
    await tester.pump();
    expect(find.text('  الصبر  ', skipOffstage: false), findsNothing);
    expect(tester.widget<FilledButton>(copy).onPressed, isNull);
  });

  testWidgets('كل مصدر يفتح رابطه الرسمي فقط، دون تمرير العبارة', (tester) async {
    final (_, launcher, _) = await _pumpResearch(tester);
    await _scrollTo(tester, find.byKey(const Key('research-query')));
    await tester.enterText(find.byKey(const Key('research-query')), 'عبارة');
    await tester.pump();
    for (final s in researchSources) {
      await _tapVisible(tester, find.byKey(Key('research-open-${s.id}')));
    }
    expect(launcher.opened, [for (final s in researchSources) Uri.parse(s.url)]);
    for (final uri in launcher.opened) {
      expect(uri.hasQuery, isFalse);
    }
    expect(tester.takeException(), isNull);
  });

  testWidgets('فشل الفتح يُظهر رسالة، ويتيح نسخ الرابط', (tester) async {
    final (_, launcher, clipboard) = await _pumpResearch(tester, launchResult: false);
    await _tapVisible(tester, find.byKey(const Key('research-open-shamela')));
    expect(launcher.opened.single, Uri.parse('https://shamela.ws/search'));
    expect(find.text('تعذّر فتح الرابط.'), findsOneWidget);
    await tester.tap(find.text('نسخ الرابط'));
    await tester.pumpAndSettle();
    expect(clipboard, ['https://shamela.ws/search']);
  });

  testWidgets('المصادر مقسّمة في ثلاث مجموعات مع حالة كل مصدر', (tester) async {
    await _pumpResearch(tester);
    for (final g in ['shariaHadith', 'booksManuscripts', 'academic']) {
      await tester.scrollUntilVisible(find.byKey(Key('research-group-$g')), 200, scrollable: find.byType(Scrollable).first);
    }
    expect(find.text('بحث خارجي'), findsWidgets);
    expect(find.text('التكامل يحتاج إلى تصريح'), findsWidgets);
    expect(find.text('واجهة API لم تُدمج بعد'), findsWidgets);
  });

  testWidgets('العبارة في الذاكرة فقط: تُمحى بالخروج من الشاشة', (tester) async {
    final (c, _, _) = await _pumpResearch(tester);
    c.read(appRouterProvider).go(AppRoutes.sciences);
    await tester.pumpAndSettle();
    await _tapVisible(tester, find.byKey(const Key('science-research-search')));
    await _scrollTo(tester, find.byKey(const Key('research-query')));
    await tester.enterText(find.byKey(const Key('research-query')), 'عبارة مؤقتة');
    await tester.pump();
    await tester.tap(find.byType(BackButton));
    await tester.pumpAndSettle();
    await _tapVisible(tester, find.byKey(const Key('science-research-search')));
    await _scrollTo(tester, find.byKey(const Key('research-query')));
    expect(find.text('عبارة مؤقتة'), findsNothing);
  });

  Finder card(String id) => find.byKey(Key('research-source-$id'), skipOffstage: false);
  Finder open(String id) => find.byKey(Key('research-open-$id'), skipOffstage: false);

  for (final (lang, dir) in const [('ar', TextDirection.rtl), ('en', TextDirection.ltr)]) {
    for (final mode in const [ThemeMode.light, ThemeMode.dark]) {
      testWidgets('الاتجاه والمظهر: $lang / ${mode.name}', (tester) async {
        await _pumpResearch(tester, lang: lang, mode: mode);
        final l10n = lookupAppLocalizations(Locale(lang));
        final field = find.byKey(const Key('research-query'), skipOffstage: false);
        await tester.ensureVisible(field);
        await tester.pumpAndSettle();
        final ctx = tester.element(field);

        // الاتجاه المعلن.
        expect(Directionality.of(ctx), dir);

        // الاتجاه المرسوم فعلًا: الأيقونة في بداية السطر وزر الفتح في نهايته.
        await tester.ensureVisible(open('dorar'));
        await tester.pumpAndSettle();
        final (_, name, _) = researchSourceView(l10n, researchSources.first);
        final icon = tester.getCenter(find.descendant(of: card('dorar'), matching: find.byIcon(Icons.format_quote_rounded)));
        final title = tester.getCenter(find.descendant(of: card('dorar'), matching: find.text(name)));
        // داخل زر الفتح: الأيقونة في بداية السطر والنص بعدها (لا يعتمد على عرض الزر).
        final buttonIcon = tester.getCenter(find.descendant(of: open('dorar'), matching: find.byIcon(Icons.open_in_new_rounded)));
        final buttonText = tester.getCenter(find.descendant(of: open('dorar'), matching: find.text(l10n.researchOpen)));
        if (dir == TextDirection.rtl) {
          expect(icon.dx, greaterThan(title.dx), reason: 'الأيقونة يمين الاسم');
          expect(buttonIcon.dx, greaterThan(buttonText.dx), reason: 'أيقونة الزر يمين نصه');
        } else {
          expect(icon.dx, lessThan(title.dx), reason: 'icon left of name');
          expect(buttonIcon.dx, lessThan(buttonText.dx), reason: 'button icon left of its text');
        }
        // المحاذاة إلى نهاية السطر حسب الاتجاه.
        final align = tester.widget<Align>(find.ancestor(of: open('dorar'), matching: find.byType(Align)).first);
        expect(align.alignment, AlignmentDirectional.centerEnd);

        // المظهر: ألوان الثيم المعتمد، وخلفية البطاقة بلون الوضع.
        final expected = (mode == ThemeMode.dark ? AppTheme.dark() : AppTheme.light()).colorScheme;
        final actual = Theme.of(tester.element(card('dorar'))).colorScheme;
        expect(actual.brightness, mode == ThemeMode.dark ? Brightness.dark : Brightness.light);
        expect(actual.primary, expected.primary);
        expect(actual.surface, expected.surface);
        final box = tester.widget<DecoratedBox>(
          find.descendant(of: card('dorar'), matching: find.byType(DecoratedBox)).first,
        );
        expect(
          (box.decoration as BoxDecoration).color,
          mode == ThemeMode.dark ? expected.surfaceContainer : expected.surfaceContainerLowest,
        );
        expect(tester.takeException(), isNull);
      });
    }
  }

  for (final lang in const ['ar', 'en']) {
    testWidgets('تسميات قارئ الشاشة لكل المصادر وعناصر الإدخال ($lang)', (tester) async {
      final handle = tester.ensureSemantics();
      await _pumpResearch(tester, lang: lang);
      final l10n = lookupAppLocalizations(Locale(lang));

      final field = find.byKey(const Key('research-query'), skipOffstage: false);
      await tester.ensureVisible(field);
      await tester.pumpAndSettle();
      expect(tester.getSemantics(field).label, contains(l10n.researchQueryLabel));

      final copy = find.byKey(const Key('research-copy'), skipOffstage: false);
      expect(tester.getSemantics(copy).label, l10n.researchCopy);

      await tester.enterText(field, 'abc');
      await tester.pump();
      final clear = find.byKey(const Key('research-clear'), skipOffstage: false);
      // IconButton يقدّم تلميحه لقارئ الشاشة عبر خاصية tooltip.
      expect(tester.getSemantics(clear).getSemanticsData().tooltip, l10n.researchClear);
      expect(tester.getSemantics(clear).getSemanticsData().hasAction(SemanticsAction.tap), isTrue);

      for (final s in researchSources) {
        await tester.ensureVisible(open(s.id));
        await tester.pumpAndSettle();
        final (_, name, _) = researchSourceView(l10n, s);
        final node = tester.getSemantics(open(s.id));
        expect(node.label, l10n.researchOpenSemantics(name), reason: s.id);
        expect(node.getSemanticsData().hasAction(SemanticsAction.tap), isTrue, reason: s.id);
      }
      handle.dispose();
    });
  }

  testWidgets('أهداف اللمس والتسميات في كل مجموعة، بالحجم العادي وبتكبير ×2', (tester) async {
    final handle = tester.ensureSemantics();
    final (c, _, _) = await _pumpResearch(tester);
    Future<void> checkAll() async {
      await _reveal(tester, find.byKey(const Key('research-query'), skipOffstage: false));
      await expectLater(tester, meetsGuideline(androidTapTargetGuideline));
      await expectLater(tester, meetsGuideline(labeledTapTargetGuideline));
      for (final s in researchSources) {
        await _reveal(tester, open(s.id));
        await expectLater(tester, meetsGuideline(androidTapTargetGuideline), reason: s.id);
        await expectLater(tester, meetsGuideline(labeledTapTargetGuideline), reason: s.id);
      }
    }

    await checkAll();
    c.read(settingsProvider.notifier).setFontScale(2.0);
    await tester.pumpAndSettle();
    await checkAll();
    handle.dispose();
  });

  testWidgets('تكبير الخط ×2 مطبّق فعلًا، دون تجاوز للحدود، والأزرار تعمل', (tester) async {
    final (c, launcher, _) = await _pumpResearch(tester);
    c.read(settingsProvider.notifier).setFontScale(2.0);
    await tester.pumpAndSettle();
    final field = find.byKey(const Key('research-query'), skipOffstage: false);
    await _reveal(tester, field);
    expect(MediaQuery.textScalerOf(tester.element(field)).scale(10), 20);
    for (final s in researchSources) {
      await _reveal(tester, open(s.id));
      expect(tester.takeException(), isNull, reason: s.id);
    }
    await tester.tap(open('crossref'));
    await tester.pumpAndSettle();
    expect(launcher.opened, [Uri.parse('https://search.crossref.org')]);
    expect(tester.takeException(), isNull);
  });

  testWidgets('اللوحي: بطاقتان في الصف دون تجاوز للحدود', (tester) async {
    await _pumpResearch(tester, tablet: true, mode: ThemeMode.dark);
    await tester.ensureVisible(card('alifta-sunnah'));
    await tester.pumpAndSettle();
    final a = tester.getRect(card('dorar'));
    final b = tester.getRect(card('alifta-sunnah'));
    expect(a.top, b.top, reason: 'في الصف نفسه');
    expect(a.overlaps(b), isFalse);
    expect(a.width, b.width);
    expect(tester.takeException(), isNull);
  });
}
