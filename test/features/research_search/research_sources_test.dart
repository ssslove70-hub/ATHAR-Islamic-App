import 'package:athar/features/research_search/domain/research_source.dart';
import 'package:athar/features/research_search/domain/research_sources.dart';
import 'package:athar/features/research_search/presentation/research_source_view.dart';
import 'package:athar/l10n/generated/app_localizations.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

void main() {
  test('الكتالوج: 8 مصادر بمعرّفات فريدة', () {
    expect(researchSources, hasLength(8));
    expect(researchSources.map((s) => s.id).toSet(), hasLength(8));
  });

  test('الروابط هي الروابط الرسمية المعتمدة حرفيًا، دون معاملات استعلام', () {
    expect({for (final s in researchSources) s.id: s.url}, {
      'dorar': 'https://dorar.net',
      'alifta-sunnah': 'https://sunna.alifta.gov.sa',
      'shamela': 'https://shamela.ws/search',
      'ketabonline': 'https://ketabonline.com',
      'waqfeya': 'https://waqfeya.net/search',
      'turath': 'https://turath.io',
      'openalex': 'https://openalex.org',
      'crossref': 'https://search.crossref.org',
    });
    for (final s in researchSources) {
      expect(s.uri.scheme, 'https', reason: s.id);
      expect(s.uri.hasQuery, isFalse, reason: s.id);
      expect(s.uri.hasFragment, isFalse, reason: s.id);
      expect(s.host, isNotEmpty, reason: s.id);
    }
  });

  test('المجموعات الثلاث وترتيبها الثابت', () {
    List<String> ids(ResearchSourceGroup g) => [for (final s in researchSourcesIn(g)) s.id];
    expect(ids(ResearchSourceGroup.shariaHadith), ['dorar', 'alifta-sunnah']);
    expect(ids(ResearchSourceGroup.booksManuscripts), ['shamela', 'ketabonline', 'waqfeya', 'turath']);
    expect(ids(ResearchSourceGroup.academic), ['openalex', 'crossref']);
  });

  test('حالة التكامل: لا مصدر يدّعي تكاملًا منفذًا', () {
    final byStatus = {
      for (final status in ResearchIntegrationStatus.values)
        status: [for (final s in researchSources) if (s.status == status) s.id],
    };
    expect(byStatus[ResearchIntegrationStatus.needsPermission],
        ['alifta-sunnah', 'shamela', 'ketabonline', 'waqfeya', 'turath']);
    expect(byStatus[ResearchIntegrationStatus.apiNotIntegrated], ['dorar', 'openalex', 'crossref']);
  });

  for (final locale in const [Locale('ar'), Locale('en')]) {
    test('كل مصدر وحالة ومجموعة لها نص مترجم (${locale.languageCode})', () {
      final l10n = lookupAppLocalizations(locale);
      for (final s in researchSources) {
        final (_, name, desc) = researchSourceView(l10n, s);
        expect(name, isNotEmpty, reason: s.id);
        expect(desc, isNotEmpty, reason: s.id);
        expect(researchStatusLabel(l10n, s.status), isNotEmpty);
      }
      for (final g in ResearchSourceGroup.values) {
        expect(researchGroupTitle(l10n, g), isNotEmpty);
      }
    });
  }
}
