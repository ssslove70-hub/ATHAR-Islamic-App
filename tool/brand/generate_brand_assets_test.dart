// يولّد أيقونات PNG لأثر من رسام الشعار نفسه (AtharLogoPainter).
// يُشغَّل يدويًا عند تغيير الشعار — ليس ضمن `flutter test` العادي:
//   flutter test tool/brand/generate_brand_assets_test.dart
// الموارد المتجهة تُولَّد بـ tool/brand/generate_android_vectors.py.
import 'dart:io';
import 'dart:ui' as ui;

import 'package:athar/core/theme/app_colors.dart';
import 'package:athar/core/widgets/athar_logo.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

const _res = 'android/app/src/main/res';

/// كثافات Android: الاسم ← حجم أيقونة 48dp بالبكسل.
const _densities = {
  'mdpi': 48,
  'hdpi': 72,
  'xhdpi': 96,
  'xxhdpi': 144,
  'xxxhdpi': 192,
};

/// نسبة مربع الشعار إلى لوحة الأيقونة التكيفية (76 من 108)، ومركز العلامة.
const _markScale = 76 / 108;

enum _Shape { square, round, fullBleed }

void _paintIcon(Canvas canvas, double px, _Shape shape) {
  final rect = Offset.zero & Size.square(px);
  final gradient = Paint()
    ..shader = const LinearGradient(
      begin: Alignment.topLeft,
      end: Alignment.bottomRight,
      colors: [AppColors.emerald, AppColors.emeraldDeep, AppColors.navy],
    ).createShader(rect);

  switch (shape) {
    case _Shape.square:
      // الأيقونة القديمة (قبل Android 8): الشعار كاملًا بهامش 1/24.
      final pad = px / 24;
      canvas.translate(pad, pad);
      const AtharLogoPainter().paint(canvas, Size.square(px - 2 * pad));
      return;
    case _Shape.round:
      canvas.drawCircle(rect.center, px / 2, gradient);
    case _Shape.fullBleed:
      // صورة Google Play: مربع كامل، والمتجر يطبّق القناع بنفسه.
      canvas.drawRect(rect, gradient);
  }
  final s = px * _markScale;
  canvas.translate(px / 2 - 0.5 * s, px / 2 - 0.47 * s);
  const AtharLogoPainter(background: false).paint(canvas, Size.square(s));
}

Future<void> _write(String path, int px, _Shape shape) async {
  final recorder = ui.PictureRecorder();
  _paintIcon(Canvas(recorder), px.toDouble(), shape);
  final image = await recorder.endRecording().toImage(px, px);
  final bytes = await image.toByteData(format: ui.ImageByteFormat.png);
  File(path)
    ..createSync(recursive: true)
    ..writeAsBytesSync(bytes!.buffer.asUint8List());
  // ignore: avoid_print
  print('wrote $path ($px×$px)');
}

void main() {
  testWidgets('توليد أيقونات أثر', (tester) async {
    await tester.runAsync(() async {
      for (final MapEntry(key: d, value: px) in _densities.entries) {
        await _write('$_res/mipmap-$d/ic_launcher.png', px, _Shape.square);
        await _write('$_res/mipmap-$d/ic_launcher_round.png', px, _Shape.round);
      }
      await _write('assets/branding/athar-icon-512.png', 512, _Shape.fullBleed);
      await _write('assets/branding/athar-logo-1024.png', 1024, _Shape.square);
    });
  });
}
