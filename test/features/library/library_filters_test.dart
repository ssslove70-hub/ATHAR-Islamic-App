import 'package:athar/features/library/domain/library_registry.dart';
import 'package:athar/features/library/domain/library_search.dart';
import 'package:athar/features/library/domain/library_source.dart';
import 'package:athar/features/library/presentation/library_search_screen.dart';
import 'package:flutter_test/flutter_test.dart';

LibraryHit _hit({
  HitMaterial material = HitMaterial.narrator,
  DocumentationLevel doc = DocumentationLevel.approved,
  String work = 'كتاب أ',
  String? author,
  String? edition,
  int? death,
}) => LibraryHit(
  sourceId: 'local-isnad',
  excerpt: 'نص',
  work: work,
  author: author,
  edition: edition,
  deathAh: death,
  provenance: HitProvenance.userDocumented,
  documentation: doc,
  material: material,
);

void main() {
  test('no filter keeps everything', () {
    expect(const LibraryFilters().hitAllowed(_hit()), isTrue);
  });

  test(
    'book, author, edition, material, documentation and date each filter',
    () {
      const f = LibraryFilters();
      expect(f.copyWith(work: 'ج').hitAllowed(_hit()), isFalse);
      expect(
        f.copyWith(author: 'مؤلف').hitAllowed(_hit(author: 'مؤلف س')),
        isTrue,
      );
      expect(f.copyWith(author: 'مؤلف').hitAllowed(_hit()), isFalse);
      expect(
        f.copyWith(edition: 'الثانية').hitAllowed(_hit(edition: 'الأولى')),
        isFalse,
      );
      expect(
        f.copyWith(materials: {HitMaterial.hadith}).hitAllowed(_hit()),
        isFalse,
      );
      expect(
        f
            .copyWith(documentation: {DocumentationLevel.draft})
            .hitAllowed(_hit()),
        isFalse,
      );
      final byDate = f.copyWith(maxDeathAh: () => 300);
      expect(byDate.hitAllowed(_hit(death: 256)), isTrue);
      expect(byDate.hitAllowed(_hit(death: 456)), isFalse);
      // بلا تاريخ موثق لا يُفترض أنه داخل المدة.
      expect(byDate.hitAllowed(_hit()), isFalse);
    },
  );

  test('source type filters whole sources', () {
    final f = const LibraryFilters().copyWith(
      providers: {ProviderType.bundled},
    );
    expect(f.sourceAllowed(librarySource('tanzil')!), isTrue);
    expect(f.sourceAllowed(librarySource('shamela')!), isFalse);
  });
}
