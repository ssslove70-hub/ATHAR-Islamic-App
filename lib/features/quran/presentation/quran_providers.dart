import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../data/tanzil_quran.dart';
import '../domain/quran_models.dart';

/// نص المصحف من الأصول المضمّنة بعد التحقق من البصمة. عند أي اختلاف
/// يكون في حالة خطأ ولا يُعرض شيء.
///
/// لا إعادة محاولة تلقائية: الملف المضمّن لا يصلح نفسه، وتكرار الفشل يخفي
/// رسالة الخطأ خلف مؤشر التحميل.
final quranTextProvider = FutureProvider<QuranText>(retry: (_, _) => null, (
  ref,
) async {
  final text = await rootBundle.load(TanzilAssets.text);
  final metadata = await rootBundle.load(TanzilAssets.metadata);
  return verifyAndParseTanzil(
    textBytes: text.buffer.asUint8List(text.offsetInBytes, text.lengthInBytes),
    metadataBytes: metadata.buffer.asUint8List(
      metadata.offsetInBytes,
      metadata.lengthInBytes,
    ),
  );
});

/// آخر آية فُتحت في هذه الجلسة.
///
/// لا توجد بعد وسيلة تخزين دائمة في هذا الفرع (قاعدة البيانات في PR #6)،
/// فيبقى الموضع في الذاكرة ويُذكر ذلك للمستخدم صراحةً.
final quranSessionPositionProvider =
    NotifierProvider<QuranSessionPosition, AyahRef?>(QuranSessionPosition.new);

class QuranSessionPosition extends Notifier<AyahRef?> {
  @override
  AyahRef? build() => null;

  void set(AyahRef ref) => state = ref;
}
