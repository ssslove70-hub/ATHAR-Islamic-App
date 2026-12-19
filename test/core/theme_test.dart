import 'package:athar/core/theme/app_colors.dart';
import 'package:athar/core/theme/app_theme.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

double _contrast(Color a, Color b) {
  final la = a.computeLuminance();
  final lb = b.computeLuminance();
  final hi = la > lb ? la : lb;
  final lo = la > lb ? lb : la;
  return (hi + 0.05) / (lo + 0.05);
}

void main() {
  test('الثيم النهاري يستخدم ألوان الهوية وMaterial 3', () {
    final t = AppTheme.light();
    expect(t.useMaterial3, isTrue);
    expect(t.brightness, Brightness.light);
    expect(t.colorScheme.primary, AppColors.emerald);
    expect(t.colorScheme.tertiary, AppColors.matteGold);
    expect(t.colorScheme.surface, AppColors.ivory);
  });

  test('الثيم الليلي يستخدم الكحلي سطحًا', () {
    final t = AppTheme.dark();
    expect(t.brightness, Brightness.dark);
    expect(t.colorScheme.surface, AppColors.navy);
  });

  test('تباين النص الأساسي يحقق WCAG AA (≥ 4.5)', () {
    for (final t in [AppTheme.light(), AppTheme.dark()]) {
      final s = t.colorScheme;
      expect(_contrast(s.onSurface, s.surface), greaterThanOrEqualTo(4.5));
      expect(_contrast(s.onPrimary, s.primary), greaterThanOrEqualTo(4.5));
    }
  });
}
