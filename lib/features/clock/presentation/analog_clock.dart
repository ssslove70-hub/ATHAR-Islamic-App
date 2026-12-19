import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';

/// ساعة تناظرية ترسم الوقت المعطى (لا مؤقتات داخلية؛ تتحدث مع نبضة الساعة).
class AnalogClock extends StatelessWidget {
  const AnalogClock({super.key, required this.time, this.showSeconds = true, this.size = 220});

  final DateTime time;
  final bool showSeconds;
  final double size;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return SizedBox.square(
      dimension: size,
      child: CustomPaint(
        painter: AnalogClockPainter(
          hour: time.hour,
          minute: time.minute,
          second: time.second,
          showSeconds: showSeconds,
          face: scheme.surfaceContainerLowest,
          ring: scheme.tertiary,
          ticks: scheme.onSurfaceVariant,
          hands: scheme.onSurface,
          accent: scheme.primary,
        ),
      ),
    );
  }
}

class AnalogClockPainter extends CustomPainter {
  AnalogClockPainter({
    required this.hour,
    required this.minute,
    required this.second,
    required this.showSeconds,
    required this.face,
    required this.ring,
    required this.ticks,
    required this.hands,
    required this.accent,
  });

  final int hour, minute, second;
  final bool showSeconds;
  final Color face, ring, ticks, hands, accent;

  /// زاوية العقرب بالراديان (0 = الأعلى، باتجاه عقارب الساعة).
  static double hourAngle(int h, int m) => ((h % 12) + m / 60) / 12 * 2 * math.pi;
  static double minuteAngle(int m, int s) => (m + s / 60) / 60 * 2 * math.pi;
  static double secondAngle(int s) => s / 60 * 2 * math.pi;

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
    for (var i = 0; i < 60; i++) {
      final major = i % 5 == 0;
      final a = i / 60 * 2 * math.pi;
      final dir = Offset(math.sin(a), -math.cos(a));
      canvas.drawLine(
        c + dir * (r - (major ? 18 : 12)),
        c + dir * (r - 8),
        Paint()
          ..color = ticks.withValues(alpha: major ? 0.9 : 0.4)
          ..strokeWidth = major ? 3 : 1.2
          ..strokeCap = StrokeCap.round,
      );
    }
    void hand(double angle, double length, double width, Color color) {
      final dir = Offset(math.sin(angle), -math.cos(angle));
      canvas.drawLine(
        c - dir * (length * 0.12),
        c + dir * length,
        Paint()
          ..color = color
          ..strokeWidth = width
          ..strokeCap = StrokeCap.round,
      );
    }

    hand(hourAngle(hour, minute), r * 0.5, 6, hands);
    hand(minuteAngle(minute, second), r * 0.72, 4, hands);
    if (showSeconds) hand(secondAngle(second), r * 0.8, 2, accent);
    canvas.drawCircle(c, 6, Paint()..color = accent);
  }

  @override
  bool shouldRepaint(covariant AnalogClockPainter old) =>
      old.hour != hour ||
      old.minute != minute ||
      old.second != second ||
      old.showSeconds != showSeconds ||
      old.face != face ||
      old.hands != hands;
}
