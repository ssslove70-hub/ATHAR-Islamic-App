import 'package:flutter/foundation.dart';

/// آية بنصها كما ورد في المصدر، دون أي تعديل.
@immutable
class Ayah {
  const Ayah({required this.surah, required this.number, required this.text});

  final int surah;
  final int number;

  /// النص العثماني حرفيًا من Tanzil. يُعرض كما هو، ولا يُطبَّع.
  final String text;

  /// المعرّف الثابت `سورة:آية`، لا يعتمد على ترتيب الصفوف.
  String get key => '$surah:$number';

  AyahRef get ref => AyahRef(surah, number);
}

enum RevelationPlace { meccan, medinan }

/// بيانات سورة من `quran-data.xml`.
@immutable
class SurahInfo {
  const SurahInfo({
    required this.number,
    required this.nameAr,
    required this.nameTranslit,
    required this.nameEn,
    required this.ayahCount,
    required this.place,
  });

  final int number;
  final String nameAr;

  /// الاسم بحروف لاتينية كما في Tanzil (`tname`).
  final String nameTranslit;

  /// معنى الاسم بالإنجليزية كما في Tanzil (`ename`).
  final String nameEn;
  final int ayahCount;
  final RevelationPlace place;
}

/// نص المصحف وفهرس سوره بعد التحقق من البصمة والبنية.
@immutable
class QuranText {
  const QuranText({required this.surahs, required this.ayahs});

  /// 114 سورة بالترتيب.
  final List<SurahInfo> surahs;

  /// 6236 آية بترتيب المصحف.
  final List<Ayah> ayahs;

  SurahInfo surah(int number) => surahs[number - 1];

  /// هل يشير [ref] إلى آية موجودة في المصحف؟
  bool contains(AyahRef ref) =>
      ref.surah >= 1 &&
      ref.surah <= surahs.length &&
      ref.ayah >= 1 &&
      ref.ayah <= surah(ref.surah).ayahCount;

  /// الآية بهويتها؛ يرمي [RangeError] إن لم تكن موجودة.
  Ayah ayah(AyahRef ref) {
    if (!contains(ref)) throw RangeError('لا توجد آية ${ref.key}');
    var index = ref.ayah - 1;
    for (var s = 1; s < ref.surah; s++) {
      index += surah(s).ayahCount;
    }
    return ayahs[index];
  }

  /// الآية التالية بترتيب المصحف، وتعبر إلى أول السورة التالية.
  /// `null` بعد آخر آية في المصحف.
  AyahRef? next(AyahRef ref) {
    if (ref.ayah < surah(ref.surah).ayahCount) {
      return AyahRef(ref.surah, ref.ayah + 1);
    }
    return ref.surah < surahs.length ? AyahRef(ref.surah + 1, 1) : null;
  }

  /// الآية السابقة، وتعبر إلى آخر السورة السابقة. `null` قبل 1:1.
  AyahRef? previous(AyahRef ref) {
    if (ref.ayah > 1) return AyahRef(ref.surah, ref.ayah - 1);
    return ref.surah > 1
        ? AyahRef(ref.surah - 1, surah(ref.surah - 1).ayahCount)
        : null;
  }
}

/// هوية آية ثابتة (رقم السورة ورقم الآية)، يربط بها النص والتفسير
/// والتلاوة وموضع القراءة.
@immutable
class AyahRef {
  const AyahRef(this.surah, this.ayah);

  /// يقرأ `سورة:آية`، ويعيد `null` لأي صيغة أخرى.
  static AyahRef? tryParse(String key) {
    final m = RegExp(r'^(\d{1,3}):(\d{1,3})$').firstMatch(key);
    if (m == null) return null;
    return AyahRef(int.parse(m[1]!), int.parse(m[2]!));
  }

  final int surah;
  final int ayah;

  String get key => '$surah:$ayah';

  @override
  bool operator ==(Object other) =>
      other is AyahRef && other.surah == surah && other.ayah == ayah;

  @override
  int get hashCode => Object.hash(surah, ayah);

  @override
  String toString() => key;
}
