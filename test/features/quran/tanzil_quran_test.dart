import 'dart:io';
import 'dart:typed_data';

import 'package:athar/core/content_licenses.dart';
import 'package:athar/features/quran/data/tanzil_quran.dart';
import 'package:athar/features/quran/domain/quran_models.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../helpers/test_app.dart';

/// عدد آيات السور بالعد الكوفي (رواية حفص)، مكتوب هنا مرجعًا مستقلًا عن
/// `quran-data.xml` حتى لا يتحقق الملف من نفسه.
const _kufanCounts = [
  7, 286, 200, 176, 120, 165, 206, 75, 129, 109, 123, 111, 43, 52, 99, 128, //
  111, 110, 98, 135, 112, 78, 118, 64, 77, 227, 93, 88, 69, 60, 34, 30, 73, //
  54, 45, 83, 182, 88, 75, 85, 54, 53, 89, 59, 37, 35, 38, 29, 18, 45, 60, //
  49, 62, 55, 78, 96, 29, 22, 24, 13, 14, 11, 11, 18, 12, 12, 30, 52, 52, //
  44, 28, 28, 20, 56, 40, 31, 50, 40, 46, 42, 29, 19, 36, 25, 22, 17, 19, //
  26, 30, 20, 15, 21, 11, 8, 8, 19, 5, 8, 8, 11, 11, 8, 3, 9, 5, 4, 7, 3, //
  6, 3, 5, 4, 5, 6,
];

// الثوابت بترميز \u صريح: ترتيب الشدة قبل الحركة كما في ملف Tanzil، ولا
// تغيّره لوحة المفاتيح أو المحرر. نُقلت من الملف المنزّل في 2026-12-28.
const _bismillah =
    '\u0628\u0650\u0633\u0652\u0645\u0650 \u0671\u0644\u0644\u0651\u064E\u0647\u0650 \u0671\u0644\u0631\u0651\u064E\u062D\u0652\u0645\u064E\u0640\u0670\u0646\u0650 \u0671\u0644\u0631\u0651\u064E\u062D\u0650\u064A\u0645\u0650';
const _fatiha2 =
    '\u0671\u0644\u0652\u062D\u064E\u0645\u0652\u062F\u064F \u0644\u0650\u0644\u0651\u064E\u0647\u0650 \u0631\u064E\u0628\u0651\u0650 \u0671\u0644\u0652\u0639\u064E\u0640\u0670\u0644\u064E\u0645\u0650\u064A\u0646\u064E';
const _kursiStart =
    '\u0671\u0644\u0644\u0651\u064E\u0647\u064F \u0644\u064E\u0627\u0653 \u0625\u0650\u0644\u064E\u0640\u0670\u0647\u064E \u0625\u0650\u0644\u0651\u064E\u0627';

Uint8List _bytes(String path) => File(path).readAsBytesSync();

void main() {
  final textBytes = _bytes(TanzilAssets.text);
  final metaBytes = _bytes(TanzilAssets.metadata);
  final quran = tanzilFromFiles();

  group('سلامة المصدر', () {
    test('بصمتا الملفين تطابقان الثوابت والوثيقة', () {
      expect(sha256Hex(textBytes), TanzilAssets.textSha256);
      expect(sha256Hex(metaBytes), TanzilAssets.metadataSha256);
      final readme = File('assets/quran/README.md').readAsStringSync();
      expect(readme, contains(TanzilAssets.textSha256));
      expect(readme, contains(TanzilAssets.metadataSha256));
    });

    test('الملفان مسجلان أصولًا في pubspec', () {
      final pubspec = File('pubspec.yaml').readAsStringSync();
      expect(pubspec, contains('- ${TanzilAssets.text}'));
      expect(pubspec, contains('- ${TanzilAssets.metadata}'));
    });

    test('بيان الترخيص في الملف ويُسجَّل كما هو', () {
      final notice = tanzilNotice(File(TanzilAssets.text).readAsStringSync());
      expect(notice, contains('Tanzil Quran Text (Uthmani, Version 1.1)'));
      expect(notice, contains('Creative Commons Attribution 3.0'));
      expect(notice, contains('CHANGING IT IS NOT ALLOWED'));
      expect(notice, contains('tanzil.net'));
    });
  });

  group('البنية والعدد', () {
    test('114 سورة و6236 آية', () {
      expect(quran.surahs, hasLength(114));
      expect(quran.ayahs, hasLength(6236));
    });

    test('عدد آيات كل سورة يطابق البيانات والعد الكوفي المستقل', () {
      expect(_kufanCounts, hasLength(114));
      expect(_kufanCounts.reduce((a, b) => a + b), 6236);
      for (final s in quran.surahs) {
        final n = quran.ayahs.where((a) => a.surah == s.number).length;
        expect(n, s.ayahCount, reason: 'surah ${s.number} vs metadata');
        expect(
          n,
          _kufanCounts[s.number - 1],
          reason: 'surah ${s.number} vs Kufan',
        );
      }
    });

    test('المعرّفات فريدة ومتتالية', () {
      expect(quran.ayahs.map((a) => a.key).toSet(), hasLength(6236));
      expect(quran.ayahs.first.key, '1:1');
      expect(quran.ayahs.last.key, '114:6');
    });
  });

  group('النص لم يتغير', () {
    test('إعادة تركيب الأسطر تطابق الملف حرفًا بحرف', () {
      final lines = String.fromCharCodes(textBytes).isEmpty
          ? <String>[]
          : File(TanzilAssets.text)
                .readAsLinesSync()
                .where((l) => l.isNotEmpty && !l.startsWith('#'))
                .toList();
      expect(lines, hasLength(6236));
      for (var i = 0; i < lines.length; i++) {
        final a = quran.ayahs[i];
        expect('${a.surah}|${a.number}|${a.text}', lines[i]);
      }
    });

    test('آيات معروفة في مواضعها', () {
      Ayah at(int s, int n) =>
          quran.ayahs.firstWhere((a) => a.surah == s && a.number == n);
      expect(at(1, 1).text, _bismillah);
      expect(at(1, 2).text, _fatiha2);
      // في هذا الإصدار البسملة جزء من سطر الآية الأولى لغير الفاتحة والتوبة.
      expect(at(2, 1).text, startsWith('$_bismillah '));
      expect(at(2, 1).text.length, greaterThan(_bismillah.length + 1));
      expect(at(9, 1).text.startsWith('بِسْمِ'), isFalse);
      expect(at(114, 1).text, startsWith(_bismillah));
      expect(at(2, 255).text, startsWith(_kursiStart));
    });

    test('أسماء السور وتصنيفها من البيانات', () {
      expect(quran.surah(1).nameAr, 'الفاتحة');
      expect(quran.surah(1).nameTranslit, 'Al-Faatiha');
      expect(quran.surah(1).place, RevelationPlace.meccan);
      expect(quran.surah(2).place, RevelationPlace.medinan);
      expect(quran.surah(114).nameAr, 'الناس');
    });
  });

  group('رفض الملف التالف', () {
    test('تغيير بايت واحد يُرفض بالبصمة', () {
      final bad = Uint8List.fromList(textBytes)..[10] ^= 1;
      expect(
        () => verifyAndParseTanzil(textBytes: bad, metadataBytes: metaBytes),
        throwsA(isA<TanzilIntegrityError>()),
      );
    });

    final text = File(TanzilAssets.text).readAsStringSync();
    final lines = text.split('\n');

    test('سطر محذوف', () {
      final cut = [...lines]..removeAt(100);
      expect(
        () => parseTanzilText(cut.join('\n'), quran.surahs),
        throwsA(isA<TanzilIntegrityError>()),
      );
    });

    test('سطر مكرر', () {
      final dup = [...lines]..insert(100, lines[100]);
      expect(
        () => parseTanzilText(dup.join('\n'), quran.surahs),
        throwsA(isA<TanzilIntegrityError>()),
      );
    });

    test('آخر سورة ناقصة', () {
      final short = lines.where((l) => !l.startsWith('114|6|')).join('\n');
      expect(
        () => parseTanzilText(short, quran.surahs),
        throwsA(isA<TanzilIntegrityError>()),
      );
    });

    test('سورة ناقصة في البيانات', () {
      final xml = File(TanzilAssets.metadata).readAsStringSync();
      final cut = xml.replaceFirst(RegExp(r'<sura index="50"[^>]*/>'), '');
      expect(
        () => parseTanzilMetadata(cut),
        throwsA(isA<TanzilIntegrityError>()),
      );
    });
  });
}
