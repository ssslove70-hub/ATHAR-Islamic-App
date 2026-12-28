import 'dart:convert';
import 'dart:io';

import 'recitation_player.dart';

/// تلاوات من MP3Quran (https://www.mp3quran.net).
///
/// الحقوق: صفحة سياسة الخصوصية في الموقع (https://www.mp3quran.net/ar/privacy،
/// قُرئت 2026-12-28) تنص: «الحقوق: جميع الحقوق متاحة للجميع و يحق لأي زائر أو
/// مطور استخدام اي مادة أو رابط من الموقع». يُعتمد عليها للبث من خوادم الموقع
/// فقط: لا تُضمَّن التسجيلات في التطبيق، ولا تُنزَّل للاستماع دون إنترنت.
///
/// الملفات ملف لكل سورة (`{surah:03d}.mp3`، الجودة الأصلية وحدها)، وتوقيتات
/// الآيات من واجهة المصدر نفسه بالمللي ثانية؛ لا يُخمَّن أي موضع.
abstract final class Mp3Quran {
  static final site = Uri.parse('https://www.mp3quran.net/ar/husr');
  static final terms = Uri.parse('https://www.mp3quran.net/ar/privacy');
  static const api = 'https://api.mp3quran.net/v4';

  /// يحوّل استجابة ayah-timings إلى توقيتات متحقق منها.
  ///
  /// الشكل: `{"data":{"surah":n,"complete":true,"ayahs":[[ayah,start,end]…]}}`.
  static SurahTimings parseAyahTimings(String body, int surah, int ayahCount) {
    final data = (jsonDecode(body) as Map<String, dynamic>)['data'];
    if (data is! Map<String, dynamic> ||
        data['surah'] != surah ||
        data['complete'] != true) {
      throw FormatException('توقيتات غير مكتملة للسورة $surah');
    }
    final entries = [
      for (final row in data['ayahs'] as List<dynamic>)
        if (row case [final int a, final int start, final int end])
          AyahTiming(
            a,
            Duration(milliseconds: start),
            Duration(milliseconds: end),
          )
        else
          throw const FormatException('صف توقيت بصيغة غير متوقعة'),
    ];
    return SurahTimings.validated(surah, ayahCount, entries);
  }

  static Future<String> _get(Uri uri) async {
    final client = HttpClient()
      ..connectionTimeout = const Duration(seconds: 15);
    try {
      final req = await client.getUrl(uri);
      final res = await req.close().timeout(const Duration(seconds: 20));
      if (res.statusCode != 200) {
        throw HttpException('HTTP ${res.statusCode}', uri: uri);
      }
      return await res.transform(utf8.decoder).join();
    } finally {
      client.close();
    }
  }

  /// تسجيل من الكتالوج برمزه الثابت، مثل `mahmoud-husary/r2`.
  static Reciter recitation({
    required String code,
    required String folder,
    required RecitationStyle style,
    required String nameAr,
    required String nameEn,
    required String riwaya,
  }) => Reciter(
    id: code,
    nameAr: nameAr,
    nameEn: nameEn,
    riwaya: riwaya,
    style: style,
    sourceName: 'MP3Quran',
    sourceUri: site,
    surahUrlFor: (surah) => Uri.parse(
      'https://server13.mp3quran.net/husr/$folder'
      '${surah.toString().padLeft(3, '0')}.mp3',
    ),
    timingsFor: (surah, ayahCount) async => parseAyahTimings(
      await _get(
        Uri.parse('$api/recitations/$code/surahs/$surah/ayah-timings'),
      ),
      surah,
      ayahCount,
    ),
  );
}
