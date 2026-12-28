import 'package:athar/features/quran/audio/mp3quran_source.dart';
import 'package:athar/features/quran/audio/recitation_player.dart';
import 'package:athar/features/quran/domain/quran_models.dart';
import 'package:athar/features/quran/domain/recitation_plan.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../helpers/fake_audio.dart';
import '../../helpers/test_app.dart';

void main() {
  final quran = tanzilFromFiles();
  late FakeAudioBackend audio;
  late ProviderContainer c;
  RecitationState s() => c.read(recitationPlayerProvider);
  RecitationPlayer p() => c.read(recitationPlayerProvider.notifier);
  Future<void> settle() => Future<void>.delayed(Duration.zero);

  setUp(() {
    audio = FakeAudioBackend();
    c = ProviderContainer(
      overrides: [audioBackendProvider.overrideWithValue(audio)],
    );
    c.read(recitationPlayerProvider);
  });
  tearDown(() => c.dispose());

  timingTests();

  test('تشغيل الآية مع تكرارها ثم الاكتمال', () async {
    await p().start(
      testReciter(),
      quran,
      RecitationPlan.singleAyah(const AyahRef(2, 255), repeat: 2),
    );
    expect(s().status, RecitationStatus.playing);
    expect(s().current, const AyahRef(2, 255));
    expect(s().duration, const Duration(seconds: 7));
    expect(audio.loaded.single.path, '/t1/2/255.mp3');
    audio.finish();
    await settle();
    expect(audio.loaded.length, 2, reason: 'التكرار الثاني');
    audio.finish();
    await settle();
    expect(s().status, RecitationStatus.completed);
  });

  test('السورة كاملة تنتقل آية بعد آية، والتقدم يتحدث', () async {
    await p().start(testReciter(), quran, RecitationPlan.wholeSurah(quran, 1));
    for (var i = 1; i <= 6; i++) {
      audio.finish();
      await settle();
    }
    expect(s().current, const AyahRef(1, 7));
    expect(audio.loaded.map((u) => u.pathSegments.last), [
      for (var i = 1; i <= 7; i++) '$i.mp3',
    ]);
    audio.emitPosition(const Duration(seconds: 3));
    await settle();
    expect(s().position, const Duration(seconds: 3));
  });

  test('تكرار المقطع، والتالي والسابق بين الآيات', () async {
    await p().start(
      testReciter(),
      quran,
      const RecitationPlan(
        surah: 1,
        from: 2,
        to: 3,
        ayahRepeat: 2,
        rangeRepeat: 2,
      ),
    );
    await p().nextAyah();
    expect(s().current, const AyahRef(1, 3));
    await p().previousAyah();
    expect(s().current, const AyahRef(1, 2));
    expect(s().cursor!.index, 0);
    for (var i = 0; i < 4; i++) {
      audio.finish();
      await settle();
    }
    expect(s().current, const AyahRef(1, 2), reason: 'بداية الدورة الثانية');
    expect(s().cursor!.index, 4);
  });

  test('إيقاف مؤقت ومتابعة وانتقال إلى موضع', () async {
    await p().start(
      testReciter(),
      quran,
      RecitationPlan.singleAyah(const AyahRef(1, 1)),
    );
    await p().pause();
    expect(s().status, RecitationStatus.paused);
    expect(audio.playing, isFalse);
    audio.finish();
    await settle();
    expect(
      s().status,
      RecitationStatus.paused,
      reason: 'لا تقدم أثناء الإيقاف',
    );
    await p().resume();
    expect(s().status, RecitationStatus.playing);
    await p().seek(const Duration(seconds: 2));
    expect(audio.sought, const Duration(seconds: 2));
    await p().stop();
    expect(s().status, RecitationStatus.idle);
  });

  test('فشل التحميل ثم إعادة المحاولة', () async {
    final r = testReciter();
    audio.failing.add(r.urlFor!(const AyahRef(1, 1)));
    await p().start(r, quran, RecitationPlan.singleAyah(const AyahRef(1, 1)));
    expect(s().status, RecitationStatus.error);
    expect(s().failure, RecitationFailure.loadFailed);
    audio.failing.clear();
    await p().retry();
    expect(s().status, RecitationStatus.playing);
    expect(s().failure, isNull);
  });

  test('انقطاع أثناء التشغيل', () async {
    await p().start(
      testReciter(),
      quran,
      RecitationPlan.singleAyah(const AyahRef(1, 1)),
    );
    audio.interrupt();
    await settle();
    expect(s().status, RecitationStatus.error);
    expect(s().failure, RecitationFailure.interrupted);
  });

  test('سورة غير متاحة عند القارئ لا تُحمَّل', () async {
    await p().start(
      testReciter(surahs: {1}),
      quran,
      RecitationPlan.singleAyah(const AyahRef(2, 1)),
    );
    expect(s().failure, RecitationFailure.surahUnavailable);
    expect(audio.loaded, isEmpty);
  });
}

/// استجابة المصدر الفعلية للفاتحة، الحصري المجوّد (mahmoud-husary/r2)،
/// كما قُرئت من api.mp3quran.net في 2026-12-28.
const _fatihaR2 =
    '{"data":{"surah":1,"complete":true,"ayahs":[[1,10940,18980],'
    '[2,19945,29462],[3,30950,36347],[4,39280,47158],[5,48340,57590],'
    '[6,61080,69654],[7,71270,90860]]},'
    '"meta":{"catalogue_version":112,"locale":"ar"}}';

void timingTests() {
  final quran = tanzilFromFiles();

  group('توقيتات المصدر', () {
    test('تحويل استجابة الفاتحة الفعلية', () {
      final t = Mp3Quran.parseAyahTimings(_fatihaR2, 1, 7);
      expect(t.startOf(1), const Duration(milliseconds: 10940));
      expect(t.endOf(7), const Duration(milliseconds: 90860));
      expect(t.startOf(4), const Duration(milliseconds: 39280));
    });

    test('البسملة والاستعاذة مقدمة تُضم إلى الآية الأولى', () {
      final t = SurahTimings.validated(2, 3, const [
        AyahTiming(-1, Duration(seconds: 1), Duration(seconds: 3)),
        AyahTiming(0, Duration(seconds: 3), Duration(seconds: 9)),
        AyahTiming(1, Duration(seconds: 15), Duration(seconds: 23)),
        AyahTiming(2, Duration(seconds: 28), Duration(seconds: 48)),
        AyahTiming(3, Duration(seconds: 53), Duration(seconds: 72)),
      ]);
      expect(t.startOf(1), const Duration(seconds: 1));
      expect(t.startOf(2), const Duration(seconds: 28));
    });

    test('ترفض التوقيتات الناقصة أو المكررة أو المقلوبة أو غير المرتبة', () {
      List<AyahTiming> base() => evenTimings(3, prelude: false);
      final bad = <String, List<AyahTiming>>{
        'ناقصة': base()..removeLast(),
        'مكررة': [...base(), base().first],
        'مقلوبة': [
          ...base().take(2),
          const AyahTiming(3, Duration(seconds: 40), Duration(seconds: 30)),
        ],
        'غير مرتبة': [
          base()[1],
          const AyahTiming(2, Duration.zero, Duration(seconds: 1)),
          base()[2],
        ],
        'خارج السورة': [
          ...base(),
          const AyahTiming(4, Duration(seconds: 50), Duration(seconds: 60)),
        ],
      };
      bad.forEach((why, list) {
        expect(
          () => SurahTimings.validated(1, 3, list),
          throwsFormatException,
          reason: why,
        );
      });
      expect(
        () => Mp3Quran.parseAyahTimings(
          _fatihaR2.replaceFirst('"complete":true', '"complete":false'),
          1,
          7,
        ),
        throwsFormatException,
      );
      expect(
        () => Mp3Quran.parseAyahTimings(_fatihaR2, 2, 286),
        throwsFormatException,
        reason: 'سورة غير المطلوبة',
      );
    });

    test('عدد آيات المصحف المحقق هو المرجع', () {
      expect(
        () => Mp3Quran.parseAyahTimings(_fatihaR2, 1, quran.surah(1).ayahCount),
        returnsNormally,
      );
      expect(
        () => Mp3Quran.parseAyahTimings(_fatihaR2, 1, 8),
        throwsFormatException,
      );
    });
  });

  group('قراء المصدر المعتمدون', () {
    test('الحصري بحفص فقط: المجوّد ثم المرتّل ثم المعلّم', () {
      expect(verifiedReciters.map((r) => r.id), [
        'mahmoud-husary/r2',
        'mahmoud-husary/r1',
        'mahmoud-husary/r6',
      ]);
      expect(verifiedReciters.map((r) => r.style), [
        RecitationStyle.mujawwad,
        RecitationStyle.murattal,
        RecitationStyle.muallim,
      ]);
      for (final r in verifiedReciters) {
        expect(r.riwaya, 'حفص عن عاصم');
        expect(r.surahFiles, isTrue);
        expect(r.offlineAllowed, isFalse, reason: 'بث فقط');
        expect(r.timingsFor, isNotNull);
      }
      expect(
        verifiedReciters[0].surahUrlFor!(1).toString(),
        'https://server13.mp3quran.net/husr/Almusshaf-Al-Mojawwad/001.mp3',
      );
      expect(
        verifiedReciters[1].surahUrlFor!(114).toString(),
        'https://server13.mp3quran.net/husr/114.mp3',
      );
      expect(
        verifiedReciters[2].surahUrlFor!(36).toString(),
        'https://server13.mp3quran.net/husr/Almusshaf-Al-Mo-lim/036.mp3',
      );
    });
  });

  group('وضع ملف السورة', () {
    late FakeAudioBackend audio;
    late ProviderContainer c;
    RecitationState s() => c.read(recitationPlayerProvider);
    RecitationPlayer p() => c.read(recitationPlayerProvider.notifier);
    Future<void> settle() => Future<void>.delayed(Duration.zero);
    final reciter = testSurahReciter({1: evenTimings(7), 2: evenTimings(286)});

    setUp(() {
      audio = FakeAudioBackend()..duration = const Duration(minutes: 2);
      c = ProviderContainer(
        overrides: [audioBackendProvider.overrideWithValue(audio)],
      );
      c.read(recitationPlayerProvider);
    });
    tearDown(() => c.dispose());

    test('الاستماع من آية: تحميل واحد ثم القفز إلى بدايتها', () async {
      await p().start(
        reciter,
        quran,
        const RecitationPlan(surah: 1, from: 3, to: 4),
      );
      expect(audio.loaded.single.path, '/s1/1.mp3');
      expect(audio.seeks, [const Duration(seconds: 24)]);
      expect(s().current, const AyahRef(1, 3));
      expect(s().segment, (
        const Duration(seconds: 24),
        const Duration(seconds: 34),
      ));
      audio.emitPosition(const Duration(seconds: 30));
      await settle();
      expect(s().current, const AyahRef(1, 3), reason: 'قبل نهاية الآية');
      audio.emitPosition(const Duration(seconds: 34));
      await settle();
      expect(s().current, const AyahRef(1, 4));
      expect(audio.seeks.last, const Duration(seconds: 35));
      expect(audio.loaded.length, 1, reason: 'لا تحميل جديد داخل السورة');
      audio.emitPosition(const Duration(seconds: 45));
      await settle();
      audio.finish();
      await settle();
      expect(s().status, RecitationStatus.completed);
      expect(audio.playing, isFalse, reason: 'يتوقف عند نهاية المقطع');
    });

    test('الآية الأولى تبدأ من البسملة', () async {
      await p().start(reciter, quran, RecitationPlan.wholeSurah(quran, 2));
      expect(audio.seeks.first, Duration.zero);
    });

    test('تكرار الآية والمقطع بالقفز دون إعادة تحميل', () async {
      await p().start(
        reciter,
        quran,
        const RecitationPlan(
          surah: 1,
          from: 6,
          to: 7,
          ayahRepeat: 2,
          rangeRepeat: 2,
        ),
      );
      final visited = <String>[s().current!.key];
      for (var i = 0; i < 7; i++) {
        audio.emitPosition(s().segment!.$2);
        await settle();
        visited.add(s().current!.key);
      }
      expect(visited, [
        '1:6', '1:6', '1:7', '1:7', //
        '1:6', '1:6', '1:7', '1:7',
      ]);
      expect(audio.loaded.length, 1);
      // نهاية الملف بعد انتهاء الآية بالتوقيت لا تُحتسب مرة ثانية.
      audio.emitPosition(s().segment!.$2);
      await settle();
      audio.finish();
      await settle();
      expect(s().status, RecitationStatus.completed);
    });

    test('التالي والسابق قفز إلى بداية الآية', () async {
      await p().start(reciter, quran, RecitationPlan.wholeSurah(quran, 1));
      await p().nextAyah();
      expect(s().current, const AyahRef(1, 2));
      expect(audio.seeks.last, const Duration(seconds: 13));
      await p().previousAyah();
      expect(s().current, const AyahRef(1, 1));
      expect(audio.seeks.last, Duration.zero);
      expect(audio.loaded.length, 1);
    });

    test('بلا توقيتات: السورة كاملة فقط، ولا بدء من آية', () async {
      final none = testSurahReciter(null, id: 'n');
      await p().start(
        none,
        quran,
        RecitationPlan.singleAyah(const AyahRef(1, 2)),
      );
      expect(s().status, RecitationStatus.error);
      expect(s().failure, RecitationFailure.timingsUnavailable);
      expect(audio.loaded, isEmpty);
      await p().start(none, quran, RecitationPlan.wholeSurah(quran, 1));
      expect(s().status, RecitationStatus.playing);
      expect(s().plainSurah, 1);
      expect(s().current, isNull, reason: 'لا نسبة إلى آية دون توقيت');
      expect(audio.seeks, isEmpty);
      audio.emitPosition(const Duration(seconds: 50));
      await settle();
      expect(s().status, RecitationStatus.playing);
      audio.finish();
      await settle();
      expect(s().status, RecitationStatus.completed);
    });

    test('توقيتات لا تطابق المصحف تُرفض ولا تُستعمل', () async {
      final wrong = testSurahReciter({1: evenTimings(6)}, id: 'w');
      await p().start(
        wrong,
        quran,
        RecitationPlan.singleAyah(const AyahRef(1, 1)),
      );
      expect(s().failure, RecitationFailure.timingsUnavailable);
    });

    test('انقطاع ثم إعادة المحاولة تعيد التحميل والقفز', () async {
      await p().start(
        reciter,
        quran,
        RecitationPlan.singleAyah(const AyahRef(1, 5)),
      );
      audio.interrupt();
      await settle();
      expect(s().failure, RecitationFailure.interrupted);
      await p().retry();
      expect(s().status, RecitationStatus.playing);
      expect(audio.loaded.length, 2);
      expect(audio.seeks.last, const Duration(seconds: 46));
    });

    test('مستوى الصوت', () async {
      await p().setVolume(0.4);
      expect(audio.volume, 0.4);
      await p().setVolume(3);
      expect(audio.volume, 1);
    });
  });
}
