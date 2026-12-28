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

  test('لا قراء مضمّنون قبل ثبوت حق الاستخدام', () {
    expect(verifiedReciters, isEmpty);
  });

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
    audio.failing.add(r.urlFor(const AyahRef(1, 1)));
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
