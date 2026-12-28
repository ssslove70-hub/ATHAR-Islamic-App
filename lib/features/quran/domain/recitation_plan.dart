import 'package:flutter/foundation.dart';

import 'quran_models.dart';

/// ترتيب الاستماع لمقطع من سورة مع التكرار، مستقل عن أي مشغل صوت.
///
/// يحدد أي آية تُشغَّل وبأي ترتيب: كل آية تتكرر [ayahRepeat] مرة، ثم
/// يتكرر المقطع كله [rangeRepeat] مرة. المشغل لاحقًا يتبع [sequence] فقط.
@immutable
class RecitationPlan {
  const RecitationPlan({
    required this.surah,
    required this.from,
    required this.to,
    this.ayahRepeat = 1,
    this.rangeRepeat = 1,
  });

  /// تشغيل سورة كاملة مرة واحدة.
  factory RecitationPlan.wholeSurah(QuranText quran, int surah) =>
      RecitationPlan(surah: surah, from: 1, to: quran.surah(surah).ayahCount);

  /// تشغيل آية واحدة، مع تكرارها إن طُلب.
  factory RecitationPlan.singleAyah(AyahRef ref, {int repeat = 1}) =>
      RecitationPlan(
        surah: ref.surah,
        from: ref.ayah,
        to: ref.ayah,
        ayahRepeat: repeat,
      );

  /// أقصى تكرار مسموح، حتى لا تنشأ قائمة لا نهائية بالخطأ.
  static const maxRepeat = 99;

  final int surah;
  final int from;
  final int to;
  final int ayahRepeat;
  final int rangeRepeat;

  /// سبب عدم صلاحية الخطة لهذا المصحف، أو `null` إن كانت صالحة.
  String? validate(QuranText quran) {
    if (surah < 1 || surah > quran.surahs.length) return 'surah';
    final count = quran.surah(surah).ayahCount;
    if (from < 1 || to > count || from > to) return 'range';
    if (ayahRepeat < 1 || ayahRepeat > maxRepeat) return 'ayahRepeat';
    if (rangeRepeat < 1 || rangeRepeat > maxRepeat) return 'rangeRepeat';
    return null;
  }

  /// الآيات بالترتيب الذي تُشغَّل به. يرمي [ArgumentError] لخطة غير صالحة.
  List<AyahRef> sequence(QuranText quran) {
    final problem = validate(quran);
    if (problem != null) throw ArgumentError.value(this, 'plan', problem);
    return [
      for (var r = 0; r < rangeRepeat; r++)
        for (var a = from; a <= to; a++)
          for (var i = 0; i < ayahRepeat; i++) AyahRef(surah, a),
    ];
  }

  @override
  String toString() =>
      'RecitationPlan($surah:$from-$to ×$ayahRepeat, range ×$rangeRepeat)';
}

/// الموضع داخل [RecitationPlan.sequence]، مع التالي والسابق.
///
/// التالي والسابق ينتقلان بين الآيات المختلفة لا بين التكرارات، كما يتوقع
/// المستمع عند الضغط على «التالي».
@immutable
class RecitationCursor {
  const RecitationCursor(this.sequence, [this.index = 0])
    : assert(index >= 0 && index < sequence.length);

  final List<AyahRef> sequence;
  final int index;

  AyahRef get current => sequence[index];

  /// انتهاء التكرار الحالي (عند انتهاء ملف الآية).
  RecitationCursor? advance() => index + 1 < sequence.length
      ? RecitationCursor(sequence, index + 1)
      : null;

  /// أول موضع بعد الآية الحالية تختلف فيه الآية.
  RecitationCursor? nextAyah() {
    for (var i = index + 1; i < sequence.length; i++) {
      if (sequence[i] != current) return RecitationCursor(sequence, i);
    }
    return null;
  }

  /// بداية الآية السابقة (أول تكرار لها في هذه الدورة).
  RecitationCursor? previousAyah() {
    var i = index;
    while (i > 0 && sequence[i - 1] == current) {
      i--;
    }
    if (i == 0) return null;
    final prev = sequence[i - 1];
    i--;
    while (i > 0 && sequence[i - 1] == prev) {
      i--;
    }
    return RecitationCursor(sequence, i);
  }
}
