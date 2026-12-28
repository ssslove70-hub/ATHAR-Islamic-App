import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';

/// قرص بوصلة ثابت (الشمال للأعلى). لا يقرأ أي مستشعر ولا يدور مع الهاتف.
/// مع [qiblaBearing] يرسم خط الاتجاه المحسوب من الشمال الحقيقي.
class CompassDial extends StatelessWidget {
  const CompassDial({
    super.key,
    required this.labels,
    this.size = 260,
    this.qiblaBearing,
    this.semanticLabel,
  });

  /// تسميات الاتجاهات الأصلية بالترتيب: شمال، شرق، جنوب، غرب.
  final List<String> labels;
  final double size;

  /// الاتجاه المحسوب بالدرجات من الشمال الحقيقي، أو null بلا خط.
  final double? qiblaBearing;

  /// وصف القرص لقارئ الشاشة.
  final String? semanticLabel;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final dial = SizedBox.square(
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
          if (qiblaBearing != null)
            CustomPaint(
              key: const Key('qibla-line'),
              size: Size.square(size),
              painter: _QiblaLinePainter(
                bearing: qiblaBearing!,
                color: scheme.primary,
                marker: scheme.onPrimary,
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
    if (semanticLabel == null) return dial;
    return Semantics(
      container: true,
      image: true,
      label: semanticLabel,
      child: ExcludeSemantics(child: dial),
    );
  }
}

/// خط من المركز إلى قرب الحافة عند [bearing]، وفي طرفه مربع صغير يرمز للكعبة.
class _QiblaLinePainter extends CustomPainter {
  _QiblaLinePainter({
    required this.bearing,
    required this.color,
    required this.marker,
  });

  final double bearing;
  final Color color, marker;

  @override
  void paint(Canvas canvas, Size size) {
    final c = size.center(Offset.zero);
    final r = size.shortestSide / 2;
    final a = bearing * math.pi / 180;
    final dir = Offset(math.sin(a), -math.cos(a));
    final tip = c + dir * (r - 34);
    canvas.drawLine(
      c,
      tip,
      Paint()
        ..color = color
        ..strokeWidth = 4
        ..strokeCap = StrokeCap.round,
    );
    canvas.save();
    canvas.translate(tip.dx, tip.dy);
    canvas.rotate(a);
    final square = Rect.fromCenter(center: Offset.zero, width: 14, height: 14);
    canvas.drawRect(square, Paint()..color = color);
    canvas.drawRect(
      square.deflate(4),
      Paint()
        ..color = marker
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1.5,
    );
    canvas.restore();
    canvas.drawCircle(c, 6, Paint()..color = color);
  }

  @override
  bool shouldRepaint(covariant _QiblaLinePainter old) =>
      old.bearing != bearing || old.color != color || old.marker != marker;
}

class _DialPainter extends CustomPainter {
  _DialPainter({
    required this.face,
    required this.ring,
    required this.ticks,
    required this.north,
  });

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
          ..color = (deg == 0 ? north : ticks).withValues(
            alpha: major ? 0.9 : 0.35,
          )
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
      old.face != face ||
      old.ring != ring ||
      old.ticks != ticks ||
      old.north != north;
}
