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
      child: CustomPaint(painter: _AtharLogoPainter()),
    );
    return semanticLabel == null
        ? ExcludeSemantics(child: logo)
        : Semantics(label: semanticLabel, image: true, child: logo);
  }
}

class _AtharLogoPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final s = size.width;
    final rect = Offset.zero & size;
    final rrect = RRect.fromRectAndRadius(rect, Radius.circular(s * 0.28));
    canvas.drawRRect(
      rrect,
      Paint()
        ..shader = const LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [AppColors.emerald, AppColors.emeraldDeep, AppColors.navy],
        ).createShader(rect),
    );

    final gold = Paint()
      ..color = AppColors.matteGold
      ..style = PaintingStyle.stroke
      ..strokeWidth = s * 0.075
      ..strokeCap = StrokeCap.round;

    // المحراب: قوس مدبب بسيط.
    final left = s * 0.30, right = s * 0.70, bottom = s * 0.74, top = s * 0.20;
    final shoulder = s * 0.44;
    final path = Path()
      ..moveTo(left, bottom)
      ..lineTo(left, shoulder)
      ..quadraticBezierTo(left, top + s * 0.06, s * 0.5, top)
      ..quadraticBezierTo(right, top + s * 0.06, right, shoulder)
      ..lineTo(right, bottom);
    canvas.drawPath(path, gold);

    // ثلاث نقاط تصغر صعودًا داخل المحراب: «الأثر» الذي يبقى.
    final dot = Paint()..color = AppColors.ivory;
    for (var i = 0; i < 3; i++) {
      canvas.drawCircle(
        Offset(s * 0.5, s * (0.62 - i * 0.12)),
        s * (0.045 - i * 0.01),
        dot,
      );
    }
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}
