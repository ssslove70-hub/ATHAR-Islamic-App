import 'dart:convert';

import 'package:flutter/foundation.dart';

import 'arabic_normalize.dart';

/// حلقة في الإسناد: الاسم كما كُتب في المصدر، وصيغة الأداء، وربط اختياري
/// بهوية راوٍ محررة. حلقة بلا [narratorId] لا تُطابَق بغيرها أبدًا.
@immutable
class ChainLink {
  const ChainLink({required this.name, this.form, this.narratorId});

  final String name;
  final String? form;
  final String? narratorId;

  ChainLink linkedTo(String? id) =>
      ChainLink(name: name, form: form, narratorId: id);

  Map<String, Object?> toJson() => {
    'name': name,
    'form': form,
    'narratorId': narratorId,
  };

  factory ChainLink.fromJson(Map<String, Object?> j) {
    final name = j['name'];
    if (name is! String || name.trim().isEmpty) {
      throw const FormatException('chain link needs a name');
    }
    return ChainLink(
      name: name,
      form: j['form'] as String?,
      narratorId: j['narratorId'] as String?,
    );
  }

  @override
  bool operator ==(Object other) =>
      other is ChainLink &&
      other.name == name &&
      other.form == form &&
      other.narratorId == narratorId;

  @override
  int get hashCode => Object.hash(name, form, narratorId);

  @override
  String toString() => '${form ?? ''} $name${narratorId == null ? '' : '#'}';
}

/// ترتيب الإسناد: الموضع 1 شيخ المصنف، والأخير أقرب الرواة إلى النبي ﷺ
/// (الصحابي في المتصل). فشيخ الحلقة `i` هو الحلقة `i + 1`.
String encodeChain(List<ChainLink> chain) {
  if (chain.isEmpty) throw ArgumentError.value(chain, 'chain', 'empty');
  return jsonEncode([for (final l in chain) l.toJson()]);
}

List<ChainLink> decodeChain(String json) {
  final v = jsonDecode(json);
  if (v is! List || v.isEmpty) throw const FormatException('chain not a list');
  return [for (final e in v) ChainLink.fromJson((e as Map).cast())];
}

// صيغ الأداء الشائعة (بعد التطبيع). القائمة للاقتراح فقط.
const _forms = {
  'حدثنا',
  'حدثني',
  'اخبرنا',
  'اخبرني',
  'انبانا',
  'انباني',
  'نبانا',
  'ثنا',
  'نا',
  'انا',
  'سمعت',
  'سمع',
  'سمعنا',
  'عن',
  'ان',
};
const _filler = {
  'قال',
  'انه',
  'انها',
  'قالت',
  'قالا',
  'قالوا',
  'يقول',
  'تقول',
  'يحدث',
  'كلاهما',
  'جميعا',
};
const _endPhrases = [
  'رضي الله عنهما',
  'رضي الله عنها',
  'رضي الله عنه',
  'رضي الله عنهم',
];
const _prophet = {
  'النبي',
  'رسول الله',
  'النبي صلي الله عليه وسلم',
  'رسول الله صلي الله عليه وسلم',
};

/// يقترح تقسيم نص إسناد إلى حلقات على صيغ الأداء. اقتراح آلي يراجعه
/// المحرر: لا يربط الأسماء بالرواة، ولا يُعد النص الأصلي، الذي يُحفظ كما هو.
/// ما يقع قبل أول صيغة يُهمل (مثل «وبه قال»)، وتُحذف الإشارة إلى النبي ﷺ في
/// آخره لأنه ليس حلقة رواة.
List<ChainLink> suggestChain(String rawText) {
  final tokens = rawText
      .replaceAll(RegExp(r'[،,:؛.«»"()\[\]]'), ' ')
      .split(RegExp(r'\s+'))
      .where((t) => t.isNotEmpty);
  final links = <ChainLink>[];
  String? form;
  var name = <String>[];

  void flush() {
    if (form == null || name.isEmpty) return;
    var n = name.join(' ');
    var norm = normalizeArabic(n);
    for (final p in _endPhrases) {
      final np = normalizeArabic(p);
      if (norm.endsWith(' $np')) {
        n = n
            .split(' ')
            .sublist(0, n.split(' ').length - np.split(' ').length)
            .join(' ');
        norm = normalizeArabic(n);
      }
    }
    if (n.isNotEmpty && !_prophet.contains(norm)) {
      links.add(ChainLink(name: n, form: form));
    }
    name = [];
  }

  for (final raw in tokens) {
    var t = normalizeArabic(raw);
    // «وحدثنا» و«وعن»: واو العطف ليست جزءًا من الصيغة.
    if (t.length > 2 && t.startsWith('و') && _forms.contains(t.substring(1))) {
      t = t.substring(1);
    }
    if (_forms.contains(t)) {
      flush();
      form = raw.startsWith('و') && raw.length > 2 ? raw.substring(1) : raw;
    } else if (_filler.contains(t)) {
      flush();
    } else if (form != null) {
      name.add(raw);
    }
  }
  flush();
  return links;
}
