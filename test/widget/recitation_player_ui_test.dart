import 'package:athar/core/router/app_router.dart';
import 'package:athar/features/quran/audio/recitation_player.dart';
import 'package:athar/features/quran/domain/quran_models.dart';
import 'package:athar/features/quran/presentation/quran_providers.dart';
import 'package:athar/features/settings/presentation/settings_controller.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import '../helpers/fake_audio.dart';
import '../helpers/test_app.dart';

final _vertical = find
    .byWidgetPredicate(
      (w) =>
          w is Scrollable &&
          axisDirectionToAxis(w.axisDirection) == Axis.vertical,
    )
    .last;

Future<void> _show(WidgetTester tester, Finder f) async {
  for (var i = 0; i < 40 && f.evaluate().isEmpty; i++) {
    await tester.drag(_vertical, const Offset(0, -300));
    await tester.pumpAndSettle();
  }
  await tester.ensureVisible(f);
  await tester.pumpAndSettle();
}

Future<void> _tap(WidgetTester tester, String key) async {
  await _show(tester, find.byKey(Key(key)));
  await tester.tap(find.byKey(Key(key)));
  await tester.pumpAndSettle();
}

Future<(ProviderContainer, FakeAudioBackend)> _open(
  WidgetTester tester,
  String location, {
  List<Reciter>? reciters,
}) async {
  usePhoneSize(tester);
  final audio = FakeAudioBackend();
  final c = makeContainer(
    audio: audio,
    overrides: [
      recitersProvider.overrideWithValue(
        reciters ??
            [
              testReciter(),
              testReciter(id: 't2', surahs: {1}),
            ],
      ),
    ],
  );
  c.read(settingsProvider.notifier).setLanguage('ar');
  await tester.pumpWidget(appFor(c));
  await tester.pumpAndSettle();
  c.read(appRouterProvider).go(location);
  await tester.pumpAndSettle();
  return (c, audio);
}

String _key(WidgetTester tester) =>
    tester.widget<Text>(find.byKey(const Key('ayah-key'))).data!;

void main() {
  surahModeTests();
  testWidgets('بلا قراء موثقين: لا مشغل ولا أزرار تشغيل', (tester) async {
    await _open(tester, AppRoutes.quranSurah(1), reciters: const []);
    expect(find.byKey(const Key('recitation-player')), findsNothing);
    expect(find.byKey(const Key('play-ayah')), findsNothing);
  });

  testWidgets('تشغيل الآية المختارة بصوت القارئ، والتقدم والمدة', (
    tester,
  ) async {
    final (_, audio) = await _open(tester, AppRoutes.quranSurah(2, ayah: 255));
    await _tap(tester, 'play-ayah');
    expect(audio.loaded.single.path, '/t1/2/255.mp3');
    expect(find.text('تُتلى الآن: الآية 2:255'), findsOneWidget);
    audio.emitPosition(const Duration(seconds: 3));
    await tester.pumpAndSettle();
    expect(tester.widget<Text>(find.byKey(const Key('time-pos'))).data, '0:03');
    expect(tester.widget<Text>(find.byKey(const Key('time-dur'))).data, '0:07');
    await _tap(tester, 'recitation-pause');
    expect(find.byKey(const Key('recitation-resume')), findsOneWidget);
  });

  testWidgets('الاستماع من آية إلى آخر السورة يحرّك الآية المختارة', (
    tester,
  ) async {
    final (c, audio) = await _open(tester, AppRoutes.quranSurah(1, ayah: 6));
    await _tap(tester, 'play-from-here');
    expect(c.read(quranSessionPositionProvider)?.key, '1:6');
    audio.finish();
    await tester.pumpAndSettle();
    expect(c.read(quranSessionPositionProvider)?.key, '1:7');
    // الآية المختارة في رأس الشاشة تتبع الآية المتلوة.
    await tester.drag(_vertical, const Offset(0, 3000));
    await tester.pumpAndSettle();
    expect(_key(tester), '1:7');
    expect(audio.loaded.last.path, '/t1/1/7.mp3');
  });

  testWidgets('اختيار القارئ، وسورة غير متاحة عنده', (tester) async {
    final (_, audio) = await _open(tester, AppRoutes.quranSurah(2));
    await _tap(tester, 'reciter-select');
    await tester.tap(find.textContaining('قارئ الاختبار t2').last);
    await tester.pumpAndSettle();
    expect(
      find.byKey(const Key('recitation-surah-unavailable')),
      findsOneWidget,
    );
    expect(
      tester.widget<FilledButton>(find.byKey(const Key('play-ayah'))).onPressed,
      isNull,
    );
    expect(audio.loaded, isEmpty);
  });

  testWidgets('فشل التحميل يظهر مع إعادة المحاولة', (tester) async {
    final (_, audio) = await _open(tester, AppRoutes.quranSurah(1));
    audio.failing.add(testReciter().urlFor!(const AyahRef(1, 1)));
    await _tap(tester, 'play-ayah');
    expect(find.byKey(const Key('recitation-error')), findsOneWidget);
    audio.failing.clear();
    await _tap(tester, 'recitation-retry');
    expect(find.byKey(const Key('recitation-error')), findsNothing);
    expect(find.byKey(const Key('recitation-pause')), findsOneWidget);
  });
}

void surahModeTests() {
  testWidgets('ملف السورة: الاستماع من آية، والتقدم داخل الآية، والتزامن', (
    tester,
  ) async {
    final (c, audio) = await _open(
      tester,
      AppRoutes.quranSurah(1, ayah: 3),
      reciters: [
        testSurahReciter({1: evenTimings(7)}),
      ],
    );
    audio.duration = const Duration(minutes: 2);
    await _tap(tester, 'play-from-here');
    expect(audio.loaded.single.path, '/s1/1.mp3');
    expect(audio.seeks.single, const Duration(seconds: 24));
    expect(find.text('تُتلى الآن: الآية 1:3'), findsOneWidget);
    audio.emitPosition(const Duration(seconds: 27));
    await tester.pumpAndSettle();
    expect(tester.widget<Text>(find.byKey(const Key('time-pos'))).data, '0:03');
    expect(tester.widget<Text>(find.byKey(const Key('time-dur'))).data, '0:10');
    audio.emitPosition(const Duration(seconds: 34));
    await tester.pumpAndSettle();
    expect(c.read(quranSessionPositionProvider)?.key, '1:4');
    expect(find.text('تُتلى الآن: الآية 1:4'), findsOneWidget);
    expect(audio.loaded.length, 1);
  });

  testWidgets('بلا توقيتات: رسالة واضحة، والسورة كاملة تعمل', (tester) async {
    final (_, audio) = await _open(
      tester,
      AppRoutes.quranSurah(1, ayah: 2),
      reciters: [testSurahReciter(null)],
    );
    await _tap(tester, 'play-ayah');
    expect(find.byKey(const Key('recitation-error')), findsOneWidget);
    expect(audio.loaded, isEmpty);
    await _tap(tester, 'play-surah');
    expect(audio.loaded.single.path, '/s1/1.mp3');
    expect(find.textContaining('السورة 1 كاملة'), findsOneWidget);
  });
}
