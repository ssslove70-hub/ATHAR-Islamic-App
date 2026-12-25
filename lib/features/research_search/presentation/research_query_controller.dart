import 'package:flutter_riverpod/flutter_riverpod.dart';

/// عبارة البحث في الذاكرة فقط: لا تُحفظ ولا تُرسل إلى أي جهة،
/// وتُمحى بمغادرة الشاشة.
class ResearchQueryController extends Notifier<String> {
  @override
  String build() => '';

  void set(String value) => state = value;

  void clear() => state = '';
}

final researchQueryProvider =
    NotifierProvider.autoDispose<ResearchQueryController, String>(ResearchQueryController.new);
