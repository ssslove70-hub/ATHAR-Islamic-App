// إعداد اختبارات Golden (يسري على test/goldens/ فقط).
//
// 1. يحمّل الخطوط الحقيقية المضمّنة (Noto Sans/Naskh Arabic وAmiri) وخط أيقونات
//    Material، بدل خط الاختبار الافتراضي الذي يرسم مربعات.
// 2. المقارنة دقيقة بكسلًا ببكسل (المقارن الافتراضي): جُرِّبت سماحية 0.5%
//    فأخفت تغيير تسمية في الشريط السفلي، فأُلغيت.
//
// الصور المرجعية مولّدة على Linux. على macOS/Windows قد يختلف رسم النص:
//   flutter test --exclude-tags golden
// ولتحديث الصور بعد تغيير مقصود في الواجهة:
//   flutter test --update-goldens test/goldens
import 'dart:async';
import 'dart:io';

import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';

Future<void> testExecutable(FutureOr<void> Function() testMain) async {
  TestWidgetsFlutterBinding.ensureInitialized();
  await _loadFonts();
  await testMain();
}

Future<void> _loadFonts() async {
  Future<void> family(String name, List<String> files) async {
    final loader = FontLoader(name);
    for (final f in files) {
      final bytes = File(f).readAsBytesSync();
      loader.addFont(Future.value(ByteData.sublistView(bytes)));
    }
    await loader.load();
  }

  await family('NotoSansArabic', [
    for (final w in ['Regular', 'Medium', 'Bold']) 'assets/fonts/NotoSansArabic-$w.ttf',
  ]);
  await family('NotoNaskhArabic', [
    for (final w in ['Regular', 'Medium', 'Bold']) 'assets/fonts/NotoNaskhArabic-$w.ttf',
  ]);
  await family('Amiri', [
    for (final w in ['Regular', 'Bold']) 'assets/fonts/Amiri-$w.ttf',
  ]);

  // خط أيقونات Material من نسخة Flutter نفسها:
  // .../bin/cache/artifacts/engine/<platform>/flutter_tester → .../artifacts/material_fonts
  final artifacts = File(Platform.resolvedExecutable).parent.parent.parent;
  final icons = File('${artifacts.path}/material_fonts/MaterialIcons-Regular.otf');
  if (!icons.existsSync()) {
    throw StateError('لم يُعثر على خط أيقونات Material في ${icons.path}');
  }
  await family('MaterialIcons', [icons.path]);
}
