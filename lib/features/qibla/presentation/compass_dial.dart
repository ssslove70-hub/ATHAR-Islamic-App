import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';

/// قرص بوصلة ثابت (الشمال للأعلى). معاينة تصميم فقط: لا يقرأ أي مستشعر
/// ولا يرسم سهم قبلة.
class CompassDial extends StatelessWidget {
  const CompassDial({super.key, required this.labels, this.size = 260});

  /// تسميات الاتجاهات الأصلية بالترتيب: شمال، شرق، جنوب، غرب.
  final List<String> labels;
  final double size;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    return SizedBox.square(
      dimension: size,
      child: Stack(
        alignment: Alignment.center,
        children: [
          CustomPaint(
            size: Size.square(size),
            painter: _DialPainter(
              face: scheme.surfaceContainerLowest,
              ring: scheme.tertiary,
              ticks: scheme.onSurfaceVariant,
              north: scheme.error,
            ),
          ),
          for (var i = 0; i < 4; i++)
            Align(
              alignment: [
                const Alignment(0, -0.62),
                const Alignment(0.62, 0),
                const Alignment(0, 0.62),
                const Alignment(-0.62, 0),
              ][i],
              child: Text(
                labels[i],
                style: theme.textTheme.titleMedium?.copyWith(
                  fontWeight: FontWeight.w700,
                  color: i == 0 ? scheme.error : scheme.onSurface,
                ),
              ),
            ),
        ],
      ),
    );
  }
}

class _DialPainter extends CustomPainter {
  _DialPainter({required this.face, required this.ring, required this.ticks, required this.north});

  final Color face, ring, ticks, north;

  @override
  void paint(Canvas canvas, Size size) {
    final c = size.center(Offset.zero);
    final r = size.shortestSide / 2;
    canvas.drawCircle(c, r, Paint()..color = face);
    canvas.drawCircle(
      c,
      r - 2,
      Paint()
        ..color = ring
        ..style = PaintingStyle.stroke
        ..strokeWidth = 3,
    );
    for (var deg = 0; deg < 360; deg += 5) {
      final major = deg % 30 == 0;
      final a = deg * math.pi / 180;
      final dir = Offset(math.sin(a), -math.cos(a));
      canvas.drawLine(
        c + dir * (r - (major ? 20 : 12)),
        c + dir * (r - 8),
        Paint()
          ..color = (deg == 0 ? north : ticks).withValues(alpha: major ? 0.9 : 0.35)
          ..strokeWidth = major ? 2.5 : 1,
      );
    }
    // مؤشر الشمال (مثلث صغير أعلى القرص).
    final tri = Path()
      ..moveTo(c.dx, c.dy - r + 24)
      ..lineTo(c.dx - 8, c.dy - r + 40)
      ..lineTo(c.dx + 8, c.dy - r + 40)
      ..close();
    canvas.drawPath(tri, Paint()..color = north);
    canvas.drawCircle(c, 5, Paint()..color = ticks);
  }

  @override
  bool shouldRepaint(covariant _DialPainter old) =>
      old.face != face || old.ring != ring || old.ticks != ticks || old.north != north;
}
