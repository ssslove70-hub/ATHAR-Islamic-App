import 'dart:convert';
import 'dart:typed_data';

import 'package:crypto/crypto.dart';

import '../domain/quran_models.dart';

/// مسارات الأصول وبصماتها. أي تغيير في الملفين يُرفض حتى تُحدَّث هنا
/// بعد تنزيل جديد موثق من tanzil.net (انظر `assets/quran/README.md`).
abstract final class TanzilAssets {
  static const text = 'assets/quran/quran-uthmani.txt';
  static const metadata = 'assets/quran/quran-data.xml';
  static const textSha256 =
      '6933e133dd56db778c801bf738848454e43648105a151e8d84d86a7cae39ec5f';
  static const metadataSha256 =
      '8867c1d88191472adec9db694b3cd9f135b1a2ef580574d32cf888dcb22c5c7a';
  static const surahCount = 114;
  static const ayahCount = 6236;
  static final sourceUri = Uri.parse('https://tanzil.net');
}

/// الملف لا يطابق المصدر الموثق: لا يُعرض منه شيء.
class TanzilIntegrityError implements Exception {
  const TanzilIntegrityError(this.message);

  final String message;

  @override
  String toString() => 'TanzilIntegrityError: $message';
}

String sha256Hex(Uint8List bytes) => sha256.convert(bytes).toString();

/// يتحقق من بصمتي الملفين ثم يحللهما. يرمي [TanzilIntegrityError] عند أي
/// اختلاف، فلا يصل إلى الواجهة نص ناقص أو معدّل.
QuranText verifyAndParseTanzil({
  required Uint8List textBytes,
  required Uint8List metadataBytes,
  String expectedTextSha256 = TanzilAssets.textSha256,
  String expectedMetadataSha256 = TanzilAssets.metadataSha256,
}) {
  if (sha256Hex(textBytes) != expectedTextSha256) {
    throw const TanzilIntegrityError('quran text SHA-256 mismatch');
  }
  if (sha256Hex(metadataBytes) != expectedMetadataSha256) {
    throw const TanzilIntegrityError('metadata SHA-256 mismatch');
  }
  final surahs = parseTanzilMetadata(utf8.decode(metadataBytes));
  final ayahs = parseTanzilText(utf8.decode(textBytes), surahs);
  return QuranText(surahs: surahs, ayahs: ayahs);
}

final _suraTag = RegExp(r'<sura\s([^>]*)/>');
final _attr = RegExp(r'(\w+)="([^"]*)"');

/// يقرأ عناصر `<sura .../>` من `quran-data.xml`. الملف محقق البصمة، فيكفي
/// هذا القارئ المحدود بدل حزمة XML.
List<SurahInfo> parseTanzilMetadata(String xml) {
  final surahs = <SurahInfo>[];
  for (final m in _suraTag.allMatches(xml)) {
    final a = {for (final x in _attr.allMatches(m.group(1)!)) x[1]!: x[2]!};
    final index = int.parse(a['index']!);
    if (index != surahs.length + 1) {
      throw TanzilIntegrityError('surah $index out of order');
    }
    surahs.add(
      SurahInfo(
        number: index,
        nameAr: a['name']!,
        nameTranslit: a['tname']!,
        nameEn: a['ename']!,
        ayahCount: int.parse(a['ayas']!),
        place: switch (a['type']) {
          'Meccan' => RevelationPlace.meccan,
          'Medinan' => RevelationPlace.medinan,
          final t => throw TanzilIntegrityError('surah $index type $t'),
        },
      ),
    );
  }
  if (surahs.length != TanzilAssets.surahCount) {
    throw TanzilIntegrityError('${surahs.length} surahs');
  }
  return List.unmodifiable(surahs);
}

/// يحلل أسطر `سورة|آية|نص`. أسطر `#` (بيان الترخيص) والفارغة تُتجاهل.
/// النص يؤخذ كما هو بعد الفاصل الثاني، دون trim ولا تطبيع.
List<Ayah> parseTanzilText(String text, List<SurahInfo> surahs) {
  final ayahs = <Ayah>[];
  var surah = 1;
  var next = 1;
  for (final line in const LineSplitter().convert(text)) {
    if (line.isEmpty || line.startsWith('#')) continue;
    final first = line.indexOf('|');
    final second = first < 0 ? -1 : line.indexOf('|', first + 1);
    if (second < 0) throw TanzilIntegrityError('bad line: $line');
    final s = int.parse(line.substring(0, first));
    final n = int.parse(line.substring(first + 1, second));
    final body = line.substring(second + 1);
    if (s == surah + 1 && next == surahs[surah - 1].ayahCount + 1) {
      surah = s;
      next = 1;
    }
    if (s != surah || n != next || body.isEmpty) {
      throw TanzilIntegrityError('unexpected $s:$n, wanted $surah:$next');
    }
    ayahs.add(Ayah(surah: s, number: n, text: body));
    next++;
  }
  if (surah != surahs.length || next != surahs.last.ayahCount + 1) {
    throw const TanzilIntegrityError('text ends early');
  }
  if (ayahs.length != TanzilAssets.ayahCount) {
    throw TanzilIntegrityError('${ayahs.length} ayahs');
  }
  return List.unmodifiable(ayahs);
}
