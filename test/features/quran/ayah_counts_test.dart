import 'dart:io';

import 'package:athar/features/quran/domain/ayah_counts.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('the ayah counts equal the bundled Tanzil metadata', () {
    final xml = File('assets/quran/quran-data.xml').readAsStringSync();
    final fromFile = [
      for (final m in RegExp(
        r'<sura index="(\d+)" ayas="(\d+)"',
      ).allMatches(xml))
        int.parse(m[2]!),
    ];
    expect(fromFile, hasLength(114));
    expect(surahAyahCounts, fromFile);
    expect(surahAyahCounts.fold<int>(0, (a, b) => a + b), 6236);
  });

  test('only real surah:ayah positions are valid', () {
    for (final k in ['1:1', '1:7', '2:255', '2:286', '114:6']) {
      expect(isValidAyahKey(k), isTrue, reason: k);
    }
    for (final k in [
      '1:8',
      '2:287',
      '115:1',
      '0:1',
      '1:0',
      '02:255',
      '2:0255',
      '2-255',
      '2:255:1',
      ' 2:255',
      'a:1',
      '',
    ]) {
      expect(isValidAyahKey(k), isFalse, reason: k);
    }
  });
}
