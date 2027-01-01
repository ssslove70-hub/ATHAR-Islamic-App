import 'package:athar/features/library/domain/library_registry.dart';
import 'package:athar/features/library/domain/library_source.dart';
import 'package:athar/features/research_search/domain/research_sources.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('ids are unique', () {
    final ids = [for (final s in libraryRegistry) s.id];
    expect(ids.toSet(), hasLength(ids.length));
  });

  test('connected means a connector with a passing real search test', () {
    // library_connectors_test.dart: Tanzil يبحث في النص المضمّن فعلًا، وشجرة
    // الأسانيد في قاعدة حقيقية. لا غيرهما حتى ينجح بحث حقيقي فيه.
    expect(
      {
        for (final s in libraryRegistry)
          if (s.status == IntegrationStatus.connected) s.id,
      },
      // fiqh-local: test/features/fiqh/fiqh_connector_test.dart.
      {'tanzil', 'local-isnad', 'fiqh-local'},
    );
  });

  test('keyed APIs stay unconnected and say they need a key', () {
    for (final id in ['quran-foundation', 'sunnah-com']) {
      final s = librarySource(id)!;
      expect(s.status, IntegrationStatus.documentedApiNeedsKey, reason: id);
      expect(s.authenticationRequired, isTrue, reason: id);
      expect(s.method, IntegrationMethod.serverRelay, reason: id);
    }
  });

  test(
    'every link is official https, with a date, and templates carry {q}',
    () {
      for (final s in libraryRegistry) {
        if (s.baseReference != null) {
          expect(Uri.parse(s.baseReference!).scheme, 'https', reason: s.id);
          expect(s.lastVerifiedAt, isNotNull, reason: s.id);
        }
        if (s.searchTemplate != null) {
          expect(s.searchTemplate, startsWith('https://'), reason: s.id);
          expect(s.searchTemplate, contains('{q}'), reason: s.id);
          expect(s.method, IntegrationMethod.searchLink, reason: s.id);
        }
      }
      // القوالب التي تحققت منها من نماذج البحث العامة فقط.
      expect(
        {
          for (final s in libraryRegistry)
            if (s.searchTemplate != null) s.id,
        },
        {'shamela', 'turath', 'iifa'},
      );
    },
  );

  test('an unverified address is not linked', () {
    for (final s in libraryRegistry) {
      if (s.status == IntegrationStatus.underStudy && s.baseReference == null) {
        expect(s.searchEnabled, isFalse, reason: s.id);
      }
    }
    expect(librarySource('hadith-independent')!.baseReference, isNull);
    expect(
      librarySource('alifta-sunnah')!.status,
      IntegrationStatus.needsRightsApproval,
    );
  });

  test('works and genres point only to libraries in the registry', () {
    for (final s in libraryRegistry) {
      if (s.kind == LibraryEntryKind.library) {
        expect(s.heldBy, isEmpty, reason: s.id);
        continue;
      }
      expect(s.status, IntegrationStatus.catalogOnly, reason: s.id);
      expect(s.baseReference, isNull, reason: '${s.id}: no invented deep link');
      expect(s.heldBy, isNotEmpty, reason: s.id);
      for (final h in s.heldBy) {
        expect(
          librarySource(h)?.kind,
          LibraryEntryKind.library,
          reason: '${s.id} → $h',
        );
      }
    }
  });

  test('every science has entries, and every phase-1 library the owner named is listed', () {
    for (final c in LibraryCategory.values) {
      expect(librariesIn(c), isNotEmpty, reason: c.name);
    }
    for (final id in [
      'shamela',
      'quran-foundation',
      'tanzil',
      'hadith-independent',
      'alifta-sunnah',
      'dorar',
    ]) {
      expect(librarySource(id)?.phase, 1, reason: id);
    }
  });

  test('stored text only where the source allows it', () {
    for (final s in libraryRegistry) {
      if (s.storage == StoragePermission.verbatimWithAttribution) {
        expect(s.id, 'tanzil');
        expect(s.attribution, isNotEmpty);
        expect(s.license, isNotEmpty);
      }
    }
  });

  test('the existing research sources all map to registry entries', () {
    for (final r in researchSources) {
      if (r.group.name == 'academic') continue;
      final id = researchSourceToRegistry[r.id];
      expect(id, isNotNull, reason: r.id);
      expect(librarySource(id!)!.baseUri!.host, r.host, reason: r.id);
    }
  });
}
