import '../../../core/router/app_routes.dart';
import '../../isnad/domain/arabic_normalize.dart';
import '../../quran/data/tanzil_quran.dart';
import '../../quran/domain/quran_models.dart';
import '../domain/library_search.dart';
import 'library_connector.dart';

/// بحث في نص المصحف المضمّن من Tanzil (مفحوص البصمة عند التحميل).
///
/// المطابقة على نص مطبَّع للبحث فقط؛ النتيجة تعرض نص الآية كما هو في الملف،
/// حرفًا بحرف، مع النسبة إلى Tanzil ورابطه. لا طريق لتعديل النص.
class TanzilConnector implements LibraryConnector {
  TanzilConnector(this._load, {this.limit = 50});

  final Future<QuranText> Function() _load;
  final int limit;
  List<String>? _index;

  @override
  String get sourceId => 'tanzil';

  @override
  Future<ConnectorOutcome> search(LibraryQuery query) async {
    final q = normalizeArabic(query.text);
    if (q.isEmpty) return const ConnectorOutcome('tanzil', SourceState.empty);
    final quran = await _load();
    final index = _index ??= [
      for (final a in quran.ayahs) normalizeArabic(a.text),
    ];
    final hits = <LibraryHit>[];
    for (var i = 0; i < index.length && hits.length < limit; i++) {
      if (!index[i].contains(q)) continue;
      final a = quran.ayahs[i];
      final surah = quran.surah(a.surah);
      hits.add(
        LibraryHit(
          sourceId: 'tanzil',
          excerpt: a.text,
          work: 'سورة ${surah.nameAr}',
          position: '${a.surah}:${a.number}',
          provenance: HitProvenance.transmitted,
          documentation: DocumentationLevel.verifiedText,
          material: MaterialType.ayah,
          uri: TanzilAssets.sourceUri,
          route: AppRoutes.quranSurah(a.surah, ayah: a.number),
        ),
      );
    }
    return ConnectorOutcome(
      'tanzil',
      hits.isEmpty ? SourceState.empty : SourceState.ok,
      hits: hits,
    );
  }
}
