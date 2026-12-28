import 'dart:async';

import 'package:athar/features/quran/audio/recitation_player.dart';
import 'package:athar/features/quran/domain/quran_models.dart';

/// محرك صوت للاختبار: يسجل ما حُمّل، ويُنهي الملف أو يفشله عند الطلب.
class FakeAudioBackend implements AudioBackend {
  final loaded = <Uri>[];
  final failing = <Uri>{};
  bool playing = false;
  Duration duration = const Duration(seconds: 7);
  final _pos = StreamController<Duration>.broadcast();
  final _done = StreamController<void>.broadcast();
  final _err = StreamController<Object>.broadcast();

  @override
  Future<Duration?> load(Uri uri) async {
    loaded.add(uri);
    if (failing.contains(uri)) throw Exception('load failed');
    return duration;
  }

  @override
  Future<void> play() async => playing = true;
  @override
  Future<void> pause() async => playing = false;
  @override
  Future<void> stop() async => playing = false;
  Duration? sought;
  @override
  Future<void> seek(Duration position) async => sought = position;
  @override
  Stream<Duration> get positions => _pos.stream;
  @override
  Stream<void> get completions => _done.stream;
  @override
  Stream<Object> get errors => _err.stream;
  @override
  Future<void> dispose() async {}

  void emitPosition(Duration d) => _pos.add(d);
  void finish() => _done.add(null);
  void interrupt() => _err.add(Exception('network'));
}

/// قارئ للاختبار فقط، بمصدر وهمي لا يُنشر في التطبيق.
Reciter testReciter({Set<int>? surahs, String id = 't1'}) => Reciter(
  id: id,
  nameAr: 'قارئ الاختبار $id',
  nameEn: 'Test reciter $id',
  riwaya: 'حفص عن عاصم',
  style: RecitationStyle.murattal,
  sourceName: 'test.invalid',
  sourceUri: Uri.parse('https://test.invalid'),
  urlFor: (AyahRef a) =>
      Uri.parse('https://test.invalid/$id/${a.surah}/${a.ayah}.mp3'),
  surahs: surahs,
);
