import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:just_audio/just_audio.dart';

import '../domain/quran_models.dart';
import '../domain/recitation_plan.dart';

/// نمط القراءة كما تصفه بيانات مصدر التسجيل، لا كما يُفترض.
enum RecitationStyle { murattal, mujawwad, muallim }

/// قارئ وتسجيلاته من مصدر ثبت حق استخدامه داخل التطبيق.
///
/// كل تسجيل ملف لآية واحدة يُحدَّد بـ[urlFor]، فالآية التي تُسمع هي
/// [RecitationCursor.current] نفسها، والتزامن بمستوى الآية دقيق دون توقيتات.
@immutable
class Reciter {
  const Reciter({
    required this.id,
    required this.nameAr,
    required this.nameEn,
    required this.riwaya,
    required this.style,
    required this.sourceName,
    required this.sourceUri,
    required this.urlFor,
    this.surahs,
    this.offlineAllowed = false,
  });

  final String id;
  final String nameAr;
  final String nameEn;

  /// الرواية كما في المصدر، مثل «حفص عن عاصم».
  final String riwaya;
  final RecitationStyle style;
  final String sourceName;
  final Uri sourceUri;

  /// رابط تسجيل الآية عند المصدر.
  final Uri Function(AyahRef ayah) urlFor;

  /// السور المتاحة؛ `null` تعني المصحف كاملًا وفق بيانات المصدر.
  final Set<int>? surahs;

  /// هل يسمح المصدر صراحةً بالتنزيل للاستماع دون إنترنت؟
  final bool offlineAllowed;

  bool hasSurah(int surah) => surahs?.contains(surah) ?? true;
}

/// القراء الذين ثبت حق استخدام تسجيلاتهم داخل التطبيق.
///
/// فارغة عمدًا: لم يثبت بعد مصدر يسمح بذلك (MP3Quran وQuran Foundation
/// وغيرهما لم تُحسم شروطها). يُضاف القارئ هنا فقط مع ترخيص موثق.
const verifiedReciters = <Reciter>[];

final recitersProvider = Provider<List<Reciter>>((ref) => verifiedReciters);

/// ما يحتاجه المشغل من محرك الصوت. يفصل المنطق عن المنصة ليُختبر.
abstract interface class AudioBackend {
  /// يحمّل الملف ويعيد مدته إن عُرفت. يرمي عند فشل التحميل.
  Future<Duration?> load(Uri uri);
  Future<void> play();
  Future<void> pause();
  Future<void> stop();
  Future<void> seek(Duration position);
  Stream<Duration> get positions;

  /// انتهاء الملف الحالي.
  Stream<void> get completions;

  /// انقطاع أثناء التشغيل (شبكة أو ملف تالف).
  Stream<Object> get errors;
  Future<void> dispose();
}

/// المحرك الفعلي عبر just_audio.
class JustAudioBackend implements AudioBackend {
  final _player = AudioPlayer();

  @override
  Future<Duration?> load(Uri uri) => _player.setUrl(uri.toString());

  // play() في just_audio لا يكتمل إلا عند الإيقاف، فلا يُنتظر.
  @override
  Future<void> play() async => unawaited(_player.play());

  @override
  Future<void> pause() => _player.pause();

  @override
  Future<void> stop() => _player.stop();

  @override
  Future<void> seek(Duration position) => _player.seek(position);

  @override
  Stream<Duration> get positions => _player.positionStream;

  @override
  Stream<void> get completions => _player.processingStateStream
      .where((s) => s == ProcessingState.completed)
      .map((_) {});

  // just_audio يبلّغ أخطاء التشغيل أخطاءً في playbackEventStream.
  @override
  Stream<Object> get errors => _player.playbackEventStream.transform(
    StreamTransformer<PlaybackEvent, Object>.fromHandlers(
      handleData: (_, _) {},
      handleError: (e, _, sink) => sink.add(e),
    ),
  );

  @override
  Future<void> dispose() => _player.dispose();
}

final audioBackendProvider = Provider<AudioBackend>((ref) {
  final backend = JustAudioBackend();
  ref.onDispose(backend.dispose);
  return backend;
});

enum RecitationStatus { idle, loading, playing, paused, completed, error }

enum RecitationFailure { loadFailed, interrupted, surahUnavailable }

@immutable
class RecitationState {
  const RecitationState({
    this.status = RecitationStatus.idle,
    this.reciter,
    this.cursor,
    this.position = Duration.zero,
    this.duration,
    this.failure,
  });

  final RecitationStatus status;
  final Reciter? reciter;
  final RecitationCursor? cursor;
  final Duration position;
  final Duration? duration;
  final RecitationFailure? failure;

  /// الآية التي تُسمع الآن، ويتبعها إبراز الآية في شاشة السورة.
  AyahRef? get current => cursor?.current;

  RecitationState copyWith({
    RecitationStatus? status,
    Reciter? reciter,
    RecitationCursor? cursor,
    Duration? position,
    Duration? Function()? duration,
    RecitationFailure? Function()? failure,
  }) => RecitationState(
    status: status ?? this.status,
    reciter: reciter ?? this.reciter,
    cursor: cursor ?? this.cursor,
    position: position ?? this.position,
    duration: duration == null ? this.duration : duration(),
    failure: failure == null ? this.failure : failure(),
  );
}

/// المشغل: يتبع [RecitationPlan] آية بعد آية مع التكرار.
///
/// موضع الاستماع يبقى في الذاكرة طوال الجلسة، إذ لا تخزين دائم بعد.
final recitationPlayerProvider =
    NotifierProvider<RecitationPlayer, RecitationState>(RecitationPlayer.new);

class RecitationPlayer extends Notifier<RecitationState> {
  late AudioBackend _audio;

  /// يلغي نتائج تحميل قديمة وصلت بعد الانتقال إلى آية أخرى.
  int _token = 0;

  @override
  RecitationState build() {
    _audio = ref.watch(audioBackendProvider);
    final subs = <StreamSubscription<Object?>>[
      _audio.positions.listen((p) => state = state.copyWith(position: p)),
      _audio.completions.listen((_) => _onCompleted()),
      _audio.errors.listen((_) => _interrupted()),
    ];
    ref.onDispose(() {
      for (final s in subs) {
        s.cancel();
      }
    });
    return const RecitationState();
  }

  /// يبدأ خطة الاستماع بصوت [reciter].
  Future<void> start(Reciter reciter, QuranText quran, RecitationPlan plan) =>
      _playAt(reciter, RecitationCursor(plan.sequence(quran)));

  Future<void> _playAt(Reciter reciter, RecitationCursor cursor) async {
    final token = ++_token;
    state = RecitationState(
      status: RecitationStatus.loading,
      reciter: reciter,
      cursor: cursor,
    );
    if (!reciter.hasSurah(cursor.current.surah)) {
      _fail(RecitationFailure.surahUnavailable);
      return;
    }
    try {
      final duration = await _audio.load(reciter.urlFor(cursor.current));
      if (token != _token) return;
      state = state.copyWith(
        status: RecitationStatus.playing,
        duration: () => duration,
      );
      await _audio.play();
    } on Object {
      if (token != _token) return;
      _fail(RecitationFailure.loadFailed);
    }
  }

  /// الانقطاع أثناء التحميل يتولاه [_playAt]؛ هنا أثناء التشغيل فقط.
  void _interrupted() {
    if (state.status == RecitationStatus.playing ||
        state.status == RecitationStatus.paused) {
      _token++;
      _fail(RecitationFailure.interrupted);
    }
  }

  void _fail(RecitationFailure failure) {
    if (state.status == RecitationStatus.idle) return;
    state = state.copyWith(
      status: RecitationStatus.error,
      failure: () => failure,
    );
  }

  void _onCompleted() {
    final cursor = state.cursor;
    final reciter = state.reciter;
    if (cursor == null ||
        reciter == null ||
        state.status != RecitationStatus.playing) {
      return;
    }
    final next = cursor.advance();
    if (next == null) {
      state = state.copyWith(status: RecitationStatus.completed);
      return;
    }
    _playAt(reciter, next);
  }

  Future<void> pause() async {
    if (state.status != RecitationStatus.playing) return;
    await _audio.pause();
    state = state.copyWith(status: RecitationStatus.paused);
  }

  Future<void> resume() async {
    if (state.status != RecitationStatus.paused) return;
    state = state.copyWith(status: RecitationStatus.playing);
    await _audio.play();
  }

  Future<void> seek(Duration position) => _audio.seek(position);

  /// الآية التالية المختلفة (لا التكرار التالي).
  Future<void> nextAyah() async {
    final next = state.cursor?.nextAyah();
    if (next != null) await _playAt(state.reciter!, next);
  }

  Future<void> previousAyah() async {
    final prev = state.cursor?.previousAyah();
    if (prev != null) await _playAt(state.reciter!, prev);
  }

  /// إعادة المحاولة من الآية نفسها بعد فشل أو انقطاع.
  Future<void> retry() async {
    final cursor = state.cursor;
    if (cursor != null && state.reciter != null) {
      await _playAt(state.reciter!, cursor);
    }
  }

  Future<void> stop() async {
    _token++;
    await _audio.stop();
    state = const RecitationState();
  }
}
