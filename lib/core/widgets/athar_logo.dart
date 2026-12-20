import 'package:material_ui/material_ui.dart';

import '../theme/app_colors.dart';
import '../theme/app_tokens.dart';

/// شعار أثر: محراب ذهبي مبسط داخل مربع زمردي، تتبعه ثلاث نقاط
/// ترمز إلى «الأثر» الذي يبقى. شكل هندسي بلا زخرفة مزدحمة.
class AtharLogo extends StatelessWidget {
  const AtharLogo({super.key, this.size = AtharSizes.logo, this.semanticLabel});

  final double size;
  final String? semanticLabel;

  @override
  Widget build(BuildContext context) {
    final logo = SizedBox.square(
      dimension: size,
      child: const CustomPaint(painter: AtharLogoPainter()),
    );
    return semanticLabel == null
        ? ExcludeSemantics(child: logo)
        : Semantics(label: semanticLabel, image: true, child: logo);
  }
}

/// ثوابت هندسة الشعار (نسبة إلى ضلع المربع). تستخدمها أيقونة Android
/// المتجهة أيضًا (انظر assets/branding/README.md) فيبقى التصميم واحدًا.
abstract final class AtharLogoGeometry {
  static const cornerRadius = 0.28;
  static const strokeWidth = 0.075;
  static const archLeft = 0.30, archRight = 0.70;
  static const archTop = 0.20, archBottom = 0.74, archShoulder = 0.44;
  static const archControlDrop = 0.06;
  static const dotX = 0.5, dotBaseY = 0.62, dotStepY = 0.12;
  static const dotBaseRadius = 0.045, dotRadiusStep = 0.01;
}

/// رسام الشعار. [background]: المربع المتدرج خلف المحراب (يُلغى لطبقة
/// الواجهة في الأيقونة التكيفية). [monochrome]: لون واحد لكل العناصر.
class AtharLogoPainter extends CustomPainter {
  const AtharLogoPainter({this.background = true, this.monochrome});

  final bool background;
  final Color? monochrome;

  @override
  void paint(Canvas canvas, Size size) {
    final s = size.width;
    final rect = Offset.zero & size;
    if (background) {
      final rrect = RRect.fromRectAndRadius(rect, Radius.circular(s * _G.cornerRadius));
      canvas.drawRRect(
        rrect,
        Paint()
          ..shader = const LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [AppColors.emerald, AppColors.emeraldDeep, AppColors.navy],
          ).createShader(rect),
      );
    }

    final gold = Paint()
      ..color = monochrome ?? AppColors.matteGold
      ..style = PaintingStyle.stroke
      ..strokeWidth = s * _G.strokeWidth
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round;

    // المحراب: قوس مدبب بسيط.
    final left = s * _G.archLeft, right = s * _G.archRight;
    final bottom = s * _G.archBottom, top = s * _G.archTop;
    final shoulder = s * _G.archShoulder;
    final path = Path()
      ..moveTo(left, bottom)
      ..lineTo(left, shoulder)
      ..quadraticBezierTo(left, top + s * _G.archControlDrop, s * 0.5, top)
      ..quadraticBezierTo(right, top + s * _G.archControlDrop, right, shoulder)
      ..lineTo(right, bottom);
    canvas.drawPath(path, gold);

    // ثلاث نقاط تصغر صعودًا داخل المحراب: «الأثر» الذي يبقى.
    final dot = Paint()..color = monochrome ?? AppColors.ivory;
    for (var i = 0; i < 3; i++) {
      canvas.drawCircle(
        Offset(s * _G.dotX, s * (_G.dotBaseY - i * _G.dotStepY)),
        s * (_G.dotBaseRadius - i * _G.dotRadiusStep),
        dot,
      );
    }
  }

  @override
  bool shouldRepaint(covariant AtharLogoPainter old) =>
      old.background != background || old.monochrome != monochrome;
}

typedef _G = AtharLogoGeometry;
