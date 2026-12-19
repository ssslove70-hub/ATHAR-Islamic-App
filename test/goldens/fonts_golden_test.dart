@Tags(['golden'])
library;

// عرض النصوص الطويلة المشكولة بخطَّي النصوص العلمية (Amiri وNoto Naskh)
// على الهاتف واللوحي، بالمقياس العادي والمكبَّر، من اليمين إلى اليسار.
//
// النص نثر عربي محايد كُتب للاختبار، وليس آية ولا حديثًا: لا تُوضع نصوص
// شرعية تجريبية (docs/SHARIA-CONTENT.md). يغطي الحركات والتنوين والشدة
// المركّبة والسكون والمد والهمزات والألف الخنجرية وألف الوصل والترقيم
// العربي والأرقام العربية-الهندية.
import 'package:athar/core/theme/app_theme.dart';
import 'package:athar/core/theme/app_typography.dart';
import 'package:athar/core/widgets/athar_scholarly_text.dart';
import 'package:athar/features/settings/presentation/settings_controller.dart';
import 'package:cupertino_ui/cupertino_ui.dart' show GlobalCupertinoLocalizations;
import 'package:flutter_localizations/flutter_localizations.dart'
    show GlobalWidgetsLocalizations;
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

const _title = 'نَمُوذَجُ عَرْضٍ لِلنُّصُوصِ الْمَشْكُولَةِ';

const _paragraphs = [
  'تَقَعُ الْمَكْتَبَةُ فِي وَسَطِ الْمَدِينَةِ، وَيَقْصِدُهَا الطُّلَّابُ كُلَّ صَبَاحٍ '
      'لِيَقْرَؤُوا وَيَكْتُبُوا وَيَتَبَادَلُوا الْكُتُبَ؛ فَإِذَا جَاءَ الْمَسَاءُ أُغْلِقَتْ '
      'أَبْوَابُهَا، وَعَادَ كُلٌّ مِنْهُمْ إِلَى بَيْتِهِ مَسْرُورًا بِمَا تَعَلَّمَ.',
  'وَفِي آخِرِ الْأُسْبُوعِ يَسْأَلُ الْمُعَلِّمُ: «مَاذَا قَرَأْتُمُ الْيَوْمَ؟»، فَيُجِيبُ '
      'كُلُّ طَالِبٍ بِمَا فَهِمَ، وَيُدَوِّنُ مُلَاحَظَاتِهِ فِي دَفْتَرٍ صَغِيرٍ عَدَدُ '
      'صَفَحَاتِهِ ١٢٠ صَفْحَةً.',
];

/// تراكب العلامات: حروف مع حركات منفردة ومركّبة، لا كلمات.
const _marks = 'بَ بِ بُ بً بٍ بٌ بْ بّ بَّ بِّ بُّ بًّ بٌّ بٍّ آ أَ إِ ؤُ ئِ ٱ هٰذَا';

typedef _Case = ({
  String name,
  Size logical,
  double dpr,
  ThemeMode mode,
  ScholarlyFont font,
  double scale,
});

const _cases = <_Case>[
  (name: 'phone_amiri_light', logical: Size(360, 780), dpr: 2, mode: ThemeMode.light, font: ScholarlyFont.amiri, scale: 1),
  (name: 'phone_naskh_light', logical: Size(360, 780), dpr: 2, mode: ThemeMode.light, font: ScholarlyFont.naskh, scale: 1),
  (name: 'phone_amiri_x2_dark', logical: Size(360, 780), dpr: 2, mode: ThemeMode.dark, font: ScholarlyFont.amiri, scale: 2),
  (name: 'tablet_amiri_dark', logical: Size(1280, 800), dpr: 1, mode: ThemeMode.dark, font: ScholarlyFont.amiri, scale: 1),
];

class _Sample extends StatelessWidget {
  const _Sample(this.c);

  final _Case c;

  @override
  Widget build(BuildContext context) {
    final t = Theme.of(context).textTheme;
    final label = c.font == ScholarlyFont.amiri ? 'Amiri' : 'Noto Naskh Arabic';
    return Scaffold(
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(24),
          child: Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 720),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Text(_title, style: t.headlineSmall),
                  const SizedBox(height: 4),
                  Text(
                    'الخط: $label — المقياس ×${c.scale.toInt()}',
                    style: t.labelMedium?.copyWith(
                      fontFamily: AtharFonts.familyFor(ContentKind.ui),
                    ),
                  ),
                  const SizedBox(height: 16),
                  for (final p in _paragraphs) ...[
                    AtharScholarlyText(p),
                    const SizedBox(height: 12),
                  ],
                  const AtharScholarlyText(_marks),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

void main() {
  for (final c in _cases) {
    testWidgets('نص علمي مشكول ${c.name}', (tester) async {
      tester.view.physicalSize = c.logical * c.dpr;
      tester.view.devicePixelRatio = c.dpr;
      addTearDown(tester.view.reset);

      final container = ProviderContainer();
      addTearDown(container.dispose);
      container.read(settingsProvider.notifier).setScholarlyFont(c.font);

      await tester.pumpWidget(UncontrolledProviderScope(
        container: container,
        child: MaterialApp(
          debugShowCheckedModeBanner: false,
          locale: const Locale('ar'),
          supportedLocales: const [Locale('ar')],
          localizationsDelegates: const [
            GlobalMaterialLocalizations.delegate,
            GlobalWidgetsLocalizations.delegate,
            GlobalCupertinoLocalizations.delegate,
          ],
          theme: AppTheme.light(),
          darkTheme: AppTheme.dark(),
          themeMode: c.mode,
          builder: (context, child) => MediaQuery(
            data: MediaQuery.of(context).copyWith(textScaler: TextScaler.linear(c.scale)),
            child: child!,
          ),
          home: _Sample(c),
        ),
      ));
      await tester.pumpAndSettle();

      expect(Directionality.of(tester.element(find.byType(_Sample))), TextDirection.rtl);
      await expectLater(
        find.byType(MaterialApp),
        matchesGoldenFile('goldens/scholarly_${c.name}.png'),
      );
    });
  }
}
