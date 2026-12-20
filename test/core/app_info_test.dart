import 'dart:io';

import 'package:athar/core/app_info.dart';
import 'package:athar/core/theme/app_colors.dart';
import 'package:athar/features/settings/domain/app_settings.dart';
import 'package:athar/features/settings/presentation/settings_controller.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

double _contrast(Color a, Color b) {
  final la = a.computeLuminance(), lb = b.computeLuminance();
  final (hi, lo) = la > lb ? (la, lb) : (lb, la);
  return (hi + 0.05) / (lo + 0.05);
}

void main() {
  test('AppInfo.version يطابق pubspec.yaml', () {
    final pubspec = File('pubspec.yaml').readAsStringSync();
    final match = RegExp(r'^version:\s*(\S+)', multiLine: true).firstMatch(pubspec);
    expect(match?.group(1), AppInfo.version);
  });

  test('الخطوط مضمّنة محليًا مع تراخيصها', () {
    for (final f in [
      'NotoSansArabic-Regular.ttf',
      'NotoSansArabic-Medium.ttf',
      'NotoSansArabic-Bold.ttf',
      'NotoNaskhArabic-Regular.ttf',
      'NotoNaskhArabic-Medium.ttf',
      'NotoNaskhArabic-Bold.ttf',
      'OFL-NotoSansArabic.txt',
      'OFL-NotoNaskhArabic.txt',
    ]) {
      expect(File('assets/fonts/$f').existsSync(), isTrue, reason: f);
    }
    expect(File('assets/fonts/OFL-NotoSansArabic.txt').readAsStringSync(),
        contains('SIL OPEN FONT LICENSE'));
  });

  group('تباين الألوان (WCAG AA)', () {
    test('نص ذهبي داكن على العاجي ≥ 4.5', () {
      expect(_contrast(AppColors.goldText, AppColors.ivory), greaterThanOrEqualTo(4.5));
    });
    test('ذهبي فاتح على أغمق وأفتح نقاط تدرج البطاقة البطلة ≥ 4.5', () {
      expect(_contrast(AppColors.goldLight, AppColors.emerald), greaterThanOrEqualTo(4.5));
      expect(_contrast(AppColors.goldLight, AppColors.navy), greaterThanOrEqualTo(4.5));
    });
    test('الرمادي النصي على العاجي ≥ 4.5', () {
      expect(_contrast(AppColors.calmGrayText, AppColors.ivory), greaterThanOrEqualTo(4.5));
    });
    test('العاجي على الكحلي والزمردي ≥ 4.5', () {
      expect(_contrast(AppColors.ivory, AppColors.navy), greaterThanOrEqualTo(4.5));
      expect(_contrast(AppColors.ivory, AppColors.emerald), greaterThanOrEqualTo(4.5));
    });
  });

  test('شكل الساعة: رقمية افتراضيًا ويمكن تغييره', () {
    final c = ProviderContainer();
    addTearDown(c.dispose);
    expect(c.read(settingsProvider).clockFace, ClockFace.digital);
    c.read(settingsProvider.notifier).setClockFace(ClockFace.analog);
    expect(c.read(settingsProvider).clockFace, ClockFace.analog);
    expect(c.read(settingsProvider).copyWith(themeMode: ThemeMode.dark).clockFace,
        ClockFace.analog);
  });
}
