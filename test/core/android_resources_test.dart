import 'dart:io';
import 'dart:typed_data';

import 'package:athar/core/theme/app_colors.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

const _res = 'android/app/src/main/res';

String _read(String path) => File(path).readAsStringSync();

/// أبعاد صورة PNG من ترويستها (IHDR).
(int, int) _pngSize(String path) {
  final b = ByteData.sublistView(File(path).readAsBytesSync());
  expect(b.getUint32(0), 0x89504E47, reason: '$path ليس PNG');
  return (b.getUint32(16), b.getUint32(20));
}

String _hex(Color c) =>
    '#${(c.toARGB32() & 0xFFFFFF).toRadixString(16).padLeft(6, '0').toUpperCase()}';

String? _colorRes(String xml, String name) =>
    RegExp('<color name="$name">(#[0-9A-Fa-f]{6})</color>').firstMatch(xml)?.group(1)?.toUpperCase();

void main() {
  test('الـ manifest يشير إلى الأيقونة العادية والدائرية، والاسم أَثَر', () {
    final manifest = _read('android/app/src/main/AndroidManifest.xml');
    expect(manifest, contains('android:icon="@mipmap/ic_launcher"'));
    expect(manifest, contains('android:roundIcon="@mipmap/ic_launcher_round"'));
    expect(manifest, contains('android:label="أَثَر"'));
  });

  test('أيقونة تكيفية بثلاث طبقات (خلفية، واجهة، أحادية اللون)', () {
    for (final name in ['ic_launcher', 'ic_launcher_round']) {
      final xml = _read('$_res/mipmap-anydpi-v26/$name.xml');
      expect(xml, contains('@drawable/ic_launcher_background'));
      expect(xml, contains('@drawable/ic_launcher_foreground'));
      expect(xml, contains('<monochrome android:drawable="@drawable/ic_launcher_monochrome"'));
    }
    for (final layer in ['background', 'foreground', 'monochrome']) {
      final xml = _read('$_res/drawable/ic_launcher_$layer.xml');
      expect(xml, contains('android:viewportWidth="108"'), reason: layer);
    }
  });

  test('طبقة الواجهة بألوان الهوية', () {
    final fg = _read('$_res/drawable/ic_launcher_foreground.xml');
    expect(fg, contains(_hex(AppColors.matteGold)));
    expect(fg, contains(_hex(AppColors.ivory)));
    final bg = _read('$_res/drawable/ic_launcher_background.xml');
    for (final c in [AppColors.emerald, AppColors.emeraldDeep, AppColors.navy]) {
      expect(bg, contains(_hex(c)));
    }
  });

  test('أيقونات PNG بالأحجام الصحيحة لكل كثافة', () {
    const sizes = {'mdpi': 48, 'hdpi': 72, 'xhdpi': 96, 'xxhdpi': 144, 'xxxhdpi': 192};
    for (final MapEntry(key: d, value: px) in sizes.entries) {
      for (final name in ['ic_launcher', 'ic_launcher_round']) {
        expect(_pngSize('$_res/mipmap-$d/$name.png'), (px, px), reason: '$d/$name');
      }
    }
    expect(_pngSize('assets/branding/athar-icon-512.png'), (512, 512));
  });

  test('ألوان colors.xml تطابق AppColors (فاتح وداكن)', () {
    final light = _read('$_res/values/colors.xml');
    final dark = _read('$_res/values-night/colors.xml');
    for (final xml in [light, dark]) {
      expect(_colorRes(xml, 'athar_emerald'), _hex(AppColors.emerald));
      expect(_colorRes(xml, 'athar_navy'), _hex(AppColors.navy));
      expect(_colorRes(xml, 'athar_ivory'), _hex(AppColors.ivory));
    }
    expect(_colorRes(light, 'athar_background'), _hex(AppColors.ivory));
    expect(_colorRes(dark, 'athar_background'), _hex(AppColors.navy));
  });

  test('الشاشة الافتتاحية لـ Android 12+ (فاتح وداكن)', () {
    for (final dir in ['values-v31', 'values-night-v31']) {
      final xml = _read('$_res/$dir/styles.xml');
      expect(xml, contains('<style name="LaunchTheme"'), reason: dir);
      expect(xml, contains('<style name="NormalTheme"'), reason: dir);
      expect(xml, contains('android:windowSplashScreenBackground">@color/athar_background'));
      expect(xml, contains('android:windowSplashScreenAnimatedIcon">@drawable/ic_launcher_foreground'));
      expect(xml, contains('android:windowSplashScreenIconBackgroundColor">@color/athar_emerald'));
    }
  });

  test('الشاشة الافتتاحية قبل Android 12 تعرض الشعار على خلفية الهوية', () {
    for (final dir in ['drawable', 'drawable-v21']) {
      final xml = _read('$_res/$dir/launch_background.xml');
      expect(xml, contains('@color/athar_background'));
      expect(xml, contains('@drawable/splash_logo'));
    }
    expect(File('$_res/drawable/splash_logo.xml').existsSync(), isTrue);
  });
}
