import 'package:athar/features/quran/domain/quran_models.dart';
import 'package:athar/features/quran/domain/recitation_plan.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../helpers/test_app.dart';

void main() {
  final quran = tanzilFromFiles();

  group('هوية الآية', () {
    test('tryParse يقبل سورة:آية فقط', () {
      expect(AyahRef.tryParse('2:255'), const AyahRef(2, 255));
      for (final bad in [
        '',
        '2',
        '2:',
        ':5',
        '2:5:1',
        'a:1',
        '1234:1',
        ' 2:5',
      ]) {
        expect(AyahRef.tryParse(bad), isNull, reason: bad);
      }
    });

    test('contains يطابق حدود كل سورة', () {
      expect(quran.contains(const AyahRef(1, 7)), isTrue);
      expect(quran.contains(const AyahRef(1, 8)), isFalse);
      expect(quran.contains(const AyahRef(0, 1)), isFalse);
      expect(quran.contains(const AyahRef(115, 1)), isFalse);
      expect(quran.contains(const AyahRef(2, 0)), isFalse);
      expect(quran.contains(const AyahRef(114, 6)), isTrue);
    });

    test('ayah(ref) يعيد الآية نفسها لكل الآيات الـ6236', () {
      for (final a in quran.ayahs) {
        final got = quran.ayah(a.ref);
        expect(identical(got, a), isTrue, reason: a.key);
      }
      expect(() => quran.ayah(const AyahRef(1, 8)), throwsRangeError);
    });
  });

  group('التنقل', () {
    test('التالي يمر على المصحف كله بالترتيب', () {
      AyahRef? r = const AyahRef(1, 1);
      var i = 0;
      while (r != null) {
        expect(r, quran.ayahs[i].ref);
        r = quran.next(r);
        i++;
      }
      expect(i, 6236);
    });

    test('السابق عكس التالي، ويعبر حدود السور', () {
      expect(quran.previous(const AyahRef(1, 1)), isNull);
      expect(quran.previous(const AyahRef(2, 1)), const AyahRef(1, 7));
      expect(quran.next(const AyahRef(1, 7)), const AyahRef(2, 1));
      expect(quran.next(const AyahRef(114, 6)), isNull);
      for (final a in quran.ayahs.skip(1)) {
        expect(quran.next(quran.previous(a.ref)!), a.ref, reason: a.key);
      }
    });
  });

  group('خطة الاستماع', () {
    test('السورة كاملة: كل آياتها مرة واحدة بالترتيب', () {
      final seq = RecitationPlan.wholeSurah(quran, 2).sequence(quran);
      expect(seq.length, 286);
      expect(seq.first, const AyahRef(2, 1));
      expect(seq.last, const AyahRef(2, 286));
    });

    test('تكرار الآية وتكرار المقطع', () {
      const plan = RecitationPlan(
        surah: 1,
        from: 2,
        to: 3,
        ayahRepeat: 2,
        rangeRepeat: 2,
      );
      expect(plan.sequence(quran).map((r) => r.key), [
        '1:2', '1:2', '1:3', '1:3', //
        '1:2', '1:2', '1:3', '1:3',
      ]);
      expect(
        RecitationPlan.singleAyah(
          const AyahRef(2, 255),
          repeat: 3,
        ).sequence(quran).map((r) => r.key),
        ['2:255', '2:255', '2:255'],
      );
    });

    test('خطط غير صالحة تُرفض', () {
      final bad = {
        'surah': const RecitationPlan(surah: 115, from: 1, to: 1),
        'range': const RecitationPlan(surah: 1, from: 5, to: 8),
        'range ': const RecitationPlan(surah: 1, from: 4, to: 3),
        'ayahRepeat': const RecitationPlan(
          surah: 1,
          from: 1,
          to: 1,
          ayahRepeat: 0,
        ),
        'rangeRepeat': const RecitationPlan(
          surah: 1,
          from: 1,
          to: 1,
          rangeRepeat: RecitationPlan.maxRepeat + 1,
        ),
      };
      bad.forEach((reason, plan) {
        expect(plan.validate(quran), reason.trim(), reason: '$plan');
        expect(() => plan.sequence(quran), throwsArgumentError);
      });
    });

    test('المؤشر: التالي والسابق يقفزان بين الآيات لا التكرارات', () {
      const plan = RecitationPlan(surah: 1, from: 1, to: 3, ayahRepeat: 3);
      var c = RecitationCursor(plan.sequence(quran));
      expect(c.advance()!.current, const AyahRef(1, 1));
      c = c.advance()!; // التكرار الثاني للآية 1
      final next = c.nextAyah()!;
      expect(next.current, const AyahRef(1, 2));
      expect(next.index, 3);
      final last = next.nextAyah()!.advance()!; // الآية 3، تكرارها الثاني
      expect(last.current, const AyahRef(1, 3));
      expect(last.nextAyah(), isNull);
      final back = last.previousAyah()!;
      expect(back.current, const AyahRef(1, 2));
      expect(back.index, 3, reason: 'يبدأ من أول تكرار للآية السابقة');
      expect(RecitationCursor(plan.sequence(quran), 1).previousAyah(), isNull);
      final end = RecitationCursor(plan.sequence(quran), 8);
      expect(end.advance(), isNull);
    });
  });
}
