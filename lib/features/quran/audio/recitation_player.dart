import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:just_audio/just_audio.dart';

import '../domain/quran_models.dart';
import '../domain/recitation_plan.dart';
import 'mp3quran_source.dart';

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
    this.urlFor,
    this.surahUrlFor,
    this.timingsFor,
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
  final Uri Function(AyahRef ayah)? urlFor;

  /// ملف السورة كاملة، حين يقدّم المصدر ملفًا لكل سورة.
  final Uri Function(int surah)? surahUrlFor;

  /// توقيتات آيات السورة من المصدر نفسه. لا تُخمَّن المواضع أبدًا: بلا
  /// توقيتات صالحة لا يُسمح إلا بالسورة كاملة.
  /// [ayahCount] من المصحف المحقق، فيُتحقق من التوقيتات مقابله.
  final Future<SurahTimings> Function(int surah, int ayahCount)? timingsFor;

  bool get surahFiles => urlFor == null && surahUrlFor != null;

  /// السور المتاحة؛ `null` تعني المصحف كاملًا وفق بيانات المصدر.
  final Set<int>? surahs;

  /// هل يسمح المصدر صراحةً بالتنزيل للاستماع دون إنترنت؟
  final bool offlineAllowed;

  bool hasSurah(int surah) => surahs?.contains(surah) ?? true;
}

/// موضع آية في ملف السورة، بالمللي ثانية من بدايته، كما في المصدر.
@immutable
class AyahTiming {
  const AyahTiming(this.ayah, this.start, this.end);

  final int ayah;
  final Duration start;
  final Duration end;
}

/// توقيتات سورة كاملة بعد التحقق منها مقابل نص المصحف.
class SurahTimings {
  SurahTimings._(this.surah, this._byAyah, this.preludeStart);

  /// يتحقق أن لكل آية من 1 إلى [ayahCount] توقيتًا واحدًا، بداية قبل
  /// نهاية، وبدايات متزايدة. الإدخالات 0 (البسملة) و-1 (الاستعاذة) مقدمة
  /// تُضم إلى الآية الأولى. يرمي [FormatException] عند أي خلل.
  factory SurahTimings.validated(
    int surah,
    int ayahCount,
    List<AyahTiming> entries,
  ) {
    final byAyah = <int, AyahTiming>{};
    Duration? prelude;
    for (final e in entries) {
      if (e.end <= e.start) {
        throw FormatException('توقيت غير صالح للآية $surah:${e.ayah}');
      }
      if (e.ayah <= 0) {
        if (prelude == null || e.start < prelude) prelude = e.start;
        continue;
      }
      if (e.ayah > ayahCount || byAyah.containsKey(e.ayah)) {
        throw FormatException('آية خارج السورة أو مكررة: $surah:${e.ayah}');
      }
      byAyah[e.ayah] = e;
    }
    if (byAyah.length != ayahCount) {
      throw FormatException('توقيتات ناقصة للسورة $surah');
    }
    for (var a = 2; a <= ayahCount; a++) {
      if (byAyah[a]!.start < byAyah[a - 1]!.start) {
        throw FormatException('توقيتات غير مرتبة في السورة $surah');
      }
    }
    if (prelude != null && prelude > byAyah[1]!.start) prelude = null;
    return SurahTimings._(surah, byAyah, prelude);
  }

  final int surah;
  final Map<int, AyahTiming> _byAyah;

  /// بداية الاستعاذة أو البسملة قبل الآية الأولى، إن وُجدت.
  final Duration? preludeStart;

  /// بداية الآية؛ الأولى تبدأ من مقدمتها كي لا تُقطع البسملة.
  Duration startOf(int ayah) =>
      ayah == 1 ? (preludeStart ?? _byAyah[1]!.start) : _byAyah[ayah]!.start;

  Duration endOf(int ayah) => _byAyah[ayah]!.end;
}

/// القراء الذين ثبت حق استخدام تسجيلاتهم داخل التطبيق، بترتيب العرض.
///
/// الحصري برواية حفص عن عاصم فقط (مصحف التطبيق حفص): المجوّد ثم المرتّل ثم
/// المعلّم، والنمط كما يصفه كتالوج MP3Quran (`style`). روايات ورش وقالون
/// والدوري المتاحة للحصري في المصدر لا تُضاف هنا، كي لا تُخلط بمصحف حفص.
final verifiedReciters = <Reciter>[
  for (final (code, folder, style) in const [
    ('mahmoud-husary/r2', 'Almusshaf-Al-Mojawwad/', RecitationStyle.mujawwad),
    ('mahmoud-husary/r1', '', RecitationStyle.murattal),
    ('mahmoud-husary/r6', 'Almusshaf-Al-Mo-lim/', RecitationStyle.muallim),
  ])
    Mp3Quran.recitation(
      code: code,
      folder: folder,
      style: style,
      nameAr: 'محمود خليل الحصري',
      nameEn: 'Mahmoud Khalil Al-Hussary',
      riwaya: 'حفص عن عاصم',
    ),
];

final recitersProvider = Provider<List<Reciter>>((ref) => verifiedReciters);

/// ما يحتاجه المشغل من محرك الصوت. يفصل المنطق عن المنصة ليُختبر.
abstract interface class AudioBackend {
  /// يحمّل الملف ويعيد مدته إن عُرفت. يرمي عند فشل التحميل.
  Future<Duration?> load(Uri uri);
  Future<void> play();
  Future<void> pause();
  Future<void> stop();
  Future<void> seek(Duration position);

  /// مستوى الصوت من 0 إلى 1.
  Future<void> setVolume(double volume);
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
  Future<void> setVolume(double volume) => _player.setVolume(volume);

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

enum RecitationFailure {
  loadFailed,
  interrupted,
  surahUnavailable,
  timingsUnavailable,
}

@immutable
class RecitationState {
  const RecitationState({
    this.status = RecitationStatus.idle,
    this.reciter,
    this.cursor,
    this.position = Duration.zero,
    this.duration,
    this.failure,
    this.plainSurah,
    this.segment,
  });

  final RecitationStatus status;
  final Reciter? reciter;
  final RecitationCursor? cursor;
  final Duration position;
  final Duration? duration;
  final RecitationFailure? failure;

  /// سورة تُشغَّل كاملة دون توقيتات، فلا تُنسب إلى آية بعينها.
  final int? plainSurah;

  /// حدود الآية الحالية داخل ملف السورة؛ التقدم يُعرض ضمنها.
  final (Duration, Duration)? segment;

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
    plainSurah: plainSurah,
    segment: segment,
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

  /// السورة المحمّلة حاليًا في وضع ملف السورة، فالتكرار والانتقال داخلها
  /// قفز إلى موضع لا تحميل جديد.
  int? _loadedSurah;
  final _timings = <String, SurahTimings>{};

  /// آخر موضع في الطابور انتهى، كي لا يُحتسب انتهاء الآية مرتين (من
  /// التوقيت ومن نهاية الملف معًا).
  int? _finishedIndex;

  /// آخر خطة بدأت، لإعادة المحاولة بعد فشل جلب التوقيتات.
  (QuranText, RecitationPlan)? _last;

  @override
  RecitationState build() {
    _audio = ref.watch(audioBackendProvider);
    final subs = <StreamSubscription<Object?>>[
      _audio.positions.listen(_onPosition),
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
  ///
  /// في وضع ملف السورة تُجلب توقيتات المصدر أولًا ويُتحقق منها. إن غابت
  /// أو فشلت لا يُسمح إلا بالسورة كاملة مرة واحدة، دون نسبة الصوت إلى آية.
  Future<void> start(
    Reciter reciter,
    QuranText quran,
    RecitationPlan plan,
  ) async {
    final cursor = RecitationCursor(plan.sequence(quran));
    _last = (quran, plan);
    if (!reciter.surahFiles) return _playAt(reciter, cursor);
    final token = ++_token;
    state = RecitationState(
      status: RecitationStatus.loading,
      reciter: reciter,
      cursor: cursor,
    );
    if (!reciter.hasSurah(plan.surah)) {
      _fail(RecitationFailure.surahUnavailable);
      return;
    }
    final timings = await _timingsFor(reciter, quran, plan.surah);
    if (token != _token) return;
    if (timings != null) return _playAt(reciter, cursor);
    final whole =
        plan.from == 1 &&
        plan.to == quran.surah(plan.surah).ayahCount &&
        plan.ayahRepeat == 1 &&
        plan.rangeRepeat == 1;
    if (!whole) {
      _fail(RecitationFailure.timingsUnavailable);
      return;
    }
    await _playPlain(reciter, plan.surah, token);
  }

  /// يجلب توقيتات السورة ويتحقق منها مرة واحدة لكل قارئ وسورة.
  Future<SurahTimings?> _timingsFor(
    Reciter reciter,
    QuranText quran,
    int surah,
  ) async {
    final key = '${reciter.id}/$surah';
    final cached = _timings[key];
    if (cached != null) return cached;
    final fetch = reciter.timingsFor;
    if (fetch == null) return null;
    try {
      // التحقق مقابل عدد آيات المصحف المحقق، لا مقابل المصدر وحده.
      final t = await fetch(surah, quran.surah(surah).ayahCount);
      if (t.surah != surah) return null;
      return _timings[key] = t;
    } on Object {
      return null;
    }
  }

  Future<void> _playPlain(Reciter reciter, int surah, int token) async {
    state = RecitationState(
      status: RecitationStatus.loading,
      reciter: reciter,
      plainSurah: surah,
    );
    try {
      final duration = await _audio.load(reciter.surahUrlFor!(surah));
      if (token != _token) return;
      _loadedSurah = surah;
      state = state.copyWith(
        status: RecitationStatus.playing,
        duration: () => duration,
      );
      await _audio.play();
    } on Object {
      if (token != _token) return;
      _loadedSurah = null;
      _fail(RecitationFailure.loadFailed);
    }
  }

  void _onPosition(Duration p) {
    state = state.copyWith(position: p);
    final reciter = state.reciter;
    final cursor = state.cursor;
    if (reciter == null ||
        cursor == null ||
        !reciter.surahFiles ||
        state.status != RecitationStatus.playing) {
      return;
    }
    final t = _timings['${reciter.id}/${cursor.current.surah}'];
    if (t != null && p >= t.endOf(cursor.current.ayah)) _onCompleted();
  }

  Future<void> _playAt(Reciter reciter, RecitationCursor cursor) async {
    final token = ++_token;
    state = RecitationState(
      status: RecitationStatus.loading,
      reciter: reciter,
      cursor: cursor,
    );
    _finishedIndex = null;
    if (!reciter.hasSurah(cursor.current.surah)) {
      _fail(RecitationFailure.surahUnavailable);
      return;
    }
    if (reciter.surahFiles) return _seekTo(reciter, cursor, token);
    try {
      final duration = await _audio.load(reciter.urlFor!(cursor.current));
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

  /// وضع ملف السورة: تحميل الملف إن لم يكن محمّلًا، ثم القفز إلى بداية
  /// الآية بتوقيت المصدر.
  Future<void> _seekTo(
    Reciter reciter,
    RecitationCursor cursor,
    int token,
  ) async {
    final surah = cursor.current.surah;
    final timings = _timings['${reciter.id}/$surah'];
    if (timings == null) {
      _fail(RecitationFailure.timingsUnavailable);
      return;
    }
    try {
      Duration? duration = state.duration;
      if (_loadedSurah != surah) {
        _loadedSurah = null;
        duration = await _audio.load(reciter.surahUrlFor!(surah));
        if (token != _token) return;
        _loadedSurah = surah;
      }
      final start = timings.startOf(cursor.current.ayah);
      await _audio.seek(start);
      if (token != _token) return;
      state = RecitationState(
        status: RecitationStatus.playing,
        reciter: reciter,
        cursor: cursor,
        duration: duration,
        position: start,
        segment: (start, timings.endOf(cursor.current.ayah)),
      );
      await _audio.play();
    } on Object {
      if (token != _token) return;
      _loadedSurah = null;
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
    if (state.plainSurah != null && state.status == RecitationStatus.playing) {
      state = state.copyWith(status: RecitationStatus.completed);
      return;
    }
    if (cursor == null ||
        reciter == null ||
        state.status != RecitationStatus.playing ||
        _finishedIndex == cursor.index) {
      return;
    }
    _finishedIndex = cursor.index;
    final next = cursor.advance();
    if (next == null) {
      if (reciter.surahFiles) _audio.pause();
      state = state.copyWith(status: RecitationStatus.completed);
      return;
    }
    // الخطة داخل سورة واحدة، فتوقيتاتها جُلبت عند البدء.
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

  double _volume = 1;
  double get volume => _volume;

  Future<void> setVolume(double v) {
    _volume = v.clamp(0, 1).toDouble();
    return _audio.setVolume(_volume);
  }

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
    final reciter = state.reciter;
    final last = _last;
    if (reciter == null) return;
    // التوقيتات أو السورة الكاملة: تُعاد الخطة من أولها بجلب جديد.
    if (last != null &&
        (state.plainSurah != null ||
            state.failure == RecitationFailure.timingsUnavailable)) {
      _loadedSurah = null;
      await start(reciter, last.$1, last.$2);
      return;
    }
    final cursor = state.cursor;
    if (cursor != null) {
      _loadedSurah = null;
      await _playAt(reciter, cursor);
    }
  }

  Future<void> stop() async {
    _token++;
    _loadedSurah = null;
    await _audio.stop();
    state = const RecitationState();
  }
}
