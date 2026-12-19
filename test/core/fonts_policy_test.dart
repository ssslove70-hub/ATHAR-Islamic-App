// سياسة الخطوط (docs/FONTS-POLICY.md): الخط الصحيح لكل نوع محتوى،
// وسلامة ملفات الخطوط وتراخيصها، ومنع أي خط غير متخصص للمصحف.
import 'dart:io';
import 'dart:typed_data';

import 'package:athar/core/theme/app_typography.dart';
import 'package:athar/core/widgets/athar_scholarly_text.dart';
import 'package:athar/features/settings/presentation/settings_controller.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

/// العائلات المعرّفة في pubspec.yaml مع ملفاتها.
Map<String, List<String>> _pubspecFamilies() {
  final lines = File('pubspec.yaml').readAsLinesSync();
  final result = <String, List<String>>{};
  String? current;
  for (final l in lines) {
    final family = RegExp(r'^\s+- family:\s*(\S+)').firstMatch(l);
    final asset = RegExp(r'^\s+- asset:\s*(\S+)').firstMatch(l);
    if (family != null) {
      current = family.group(1);
      result[current!] = [];
    } else if (asset != null && current != null) {
      result[current]!.add(asset.group(1)!);
    }
  }
  return result;
}

/// المحارف التي يربطها جدول cmap في ملف الخط (الصيغتان 4 و12).
Set<int> _cmap(String path) {
  final d = ByteData.sublistView(File(path).readAsBytesSync());
  final numTables = d.getUint16(4);
  var cmap = -1;
  for (var i = 0; i < numTables; i++) {
    final rec = 12 + 16 * i;
    final tag = String.fromCharCodes([for (var k = 0; k < 4; k++) d.getUint8(rec + k)]);
    if (tag == 'cmap') cmap = d.getUint32(rec + 8);
  }
  expect(cmap, isNonNegative, reason: 'لا يوجد جدول cmap في $path');
  final codes = <int>{};
  final n = d.getUint16(cmap + 2);
  for (var i = 0; i < n; i++) {
    final sub = cmap + d.getUint32(cmap + 4 + 8 * i + 4);
    switch (d.getUint16(sub)) {
      case 4:
        final segX2 = d.getUint16(sub + 6);
        final ends = sub + 14, starts = ends + segX2 + 2;
        for (var s = 0; s < segX2; s += 2) {
          final end = d.getUint16(ends + s), start = d.getUint16(starts + s);
          if (start != 0xFFFF) codes.addAll([for (var c = start; c <= end; c++) c]);
        }
      case 12:
        final groups = d.getUint32(sub + 12);
        for (var g = 0; g < groups; g++) {
          final p = sub + 16 + 12 * g;
          codes.addAll([for (var c = d.getUint32(p); c <= d.getUint32(p + 4); c++) c]);
        }
    }
  }
  return codes;
}

Iterable<int> _range(int from, int to) sync* {
  for (var c = from; c <= to; c++) {
    yield c;
  }
}

void main() {
  group('تعيين الخط لكل نوع محتوى', () {
    test('الواجهة Noto Sans Arabic، والعناوين التراثية Noto Naskh Arabic', () {
      expect(AtharFonts.familyFor(ContentKind.ui), AtharFonts.sans);
      expect(AtharFonts.familyFor(ContentKind.heritageTitle), AtharFonts.naskh);
    });

    test('الأحاديث والنصوص العلمية Amiri افتراضيًا، وNoto Naskh عند اختياره', () {
      for (final kind in [ContentKind.hadith, ContentKind.scholarly]) {
        expect(AtharFonts.familyFor(kind), AtharFonts.amiri);
        expect(
          AtharFonts.familyFor(kind, scholarly: ScholarlyFont.naskh),
          AtharFonts.naskh,
        );
      }
    });

    test('تفضيل المستخدم لا يغيّر خط الواجهة ولا العناوين', () {
      for (final f in ScholarlyFont.values) {
        expect(AtharFonts.familyFor(ContentKind.ui, scholarly: f), AtharFonts.sans);
        expect(
          AtharFonts.familyFor(ContentKind.heritageTitle, scholarly: f),
          AtharFonts.naskh,
        );
      }
    });

    test('المصحف لا يُعرض بأي خط غير متخصص، مهما كان تفضيل المستخدم', () {
      for (final f in ScholarlyFont.values) {
        expect(
          () => AtharFonts.familyFor(ContentKind.quran, scholarly: f),
          throwsUnsupportedError,
        );
      }
    });

    test('الثيم: الواجهة بـ Noto Sans والعناوين الكبيرة بـ Noto Naskh', () {
      final t = AtharFonts.textTheme(ThemeData().textTheme, Colors.black);
      expect(t.bodyLarge?.fontFamily, AtharFonts.sans);
      expect(t.labelLarge?.fontFamily, AtharFonts.sans);
      expect(t.headlineSmall?.fontFamily, AtharFonts.naskh);
      expect(t.displayLarge?.fontFamily, AtharFonts.naskh);
    });
  });

  group('ملفات الخطوط وتراخيصها', () {
    test('العائلات في pubspec هي الخطوط المعتمدة فقط، وكل ملف موجود', () {
      final families = _pubspecFamilies();
      expect(families.keys.toSet(), AtharFonts.bundled);
      for (final files in families.values) {
        expect(files, isNotEmpty);
        for (final f in files) {
          expect(File(f).existsSync(), isTrue, reason: f);
        }
      }
      expect(families[AtharFonts.amiri], [
        'assets/fonts/Amiri-Regular.ttf',
        'assets/fonts/Amiri-Bold.ttf',
      ]);
    });

    test('لكل خط ترخيص OFL مضمّن ومسجل في صفحة التراخيص', () {
      final pubspec = File('pubspec.yaml').readAsStringSync();
      final registry = File('lib/core/font_licenses.dart').readAsStringSync();
      for (final name in ['NotoSansArabic', 'NotoNaskhArabic', 'Amiri']) {
        final path = 'assets/fonts/OFL-$name.txt';
        expect(File(path).readAsStringSync(), contains('SIL Open Font License, Version 1.1'));
        expect(pubspec, contains('- $path'));
        expect(registry, contains("'$path'"));
      }
    });

    test('لا خط قرآني ولا Amiri Quran بين الخطوط المضمّنة', () {
      final files = Directory('assets/fonts').listSync().map((e) => e.path.toLowerCase());
      for (final f in files) {
        expect(f, isNot(contains('quran')));
        expect(f, isNot(contains('uthman')));
      }
    });

    test('قارئ cmap يقرأ الجداول فعلًا (فحص للأداة نفسها)', () {
      final naskh = _cmap('assets/fonts/NotoNaskhArabic-Regular.ttf');
      expect(naskh, containsAll([0x0628, 0x064E, 0x08D3, 0x08FF]));
      expect(naskh, isNot(contains(0x4E00)));
    });

    test('Amiri يغطي الحروف والتشكيل والعلامات والترقيم والأرقام', () {
      for (final w in ['Regular', 'Bold']) {
        final codes = _cmap('assets/fonts/Amiri-$w.ttf');
        final required = <String, Iterable<int>>{
          'الحروف': _range(0x0621, 0x064A),
          'الحركات والتنوين والشدة والسكون': _range(0x064B, 0x0652),
          'المدة والهمزة فوق وتحت': _range(0x0653, 0x0655),
          'الألف الخنجرية وألف الوصل': [0x0670, 0x0671],
          'الترقيم: ، ؛ ؟ « »': [0x060C, 0x061B, 0x061F, 0x00AB, 0x00BB],
          'الأرقام العربية-الهندية': _range(0x0660, 0x0669),
          'الأقواس المزخرفة': [0xFD3E, 0xFD3F],
        };
        required.forEach((name, cps) {
          final missing = cps.where((c) => !codes.contains(c)).map((c) => c.toRadixString(16));
          expect(missing, isEmpty, reason: 'Amiri-$w: $name');
        });
      }
    });
  });

  test('لا يُكتب اسم خط نصًّا صريحًا في الكود: الأسماء من AtharFonts فقط', () {
    final offenders = <String>[];
    for (final f in Directory('lib').listSync(recursive: true).whereType<File>()) {
      if (!f.path.endsWith('.dart') || f.path.contains('/generated/')) continue;
      if (RegExp(r"fontFamily:\s*'").hasMatch(f.readAsStringSync())) offenders.add(f.path);
    }
    expect(offenders, isEmpty);
  });

  group('إعداد خط النصوص العلمية', () {
    test('Amiri افتراضيًا، ويتغير بالإعداد', () {
      final c = ProviderContainer();
      addTearDown(c.dispose);
      expect(c.read(settingsProvider).scholarlyFont, ScholarlyFont.amiri);
      c.read(settingsProvider.notifier).setScholarlyFont(ScholarlyFont.naskh);
      expect(c.read(settingsProvider).scholarlyFont, ScholarlyFont.naskh);
    });

    testWidgets('AtharScholarlyText يتبع الإعداد ويعرض النص كما هو حرفًا بحرف',
        (tester) async {
      // نص محايد مشكول (ليس آية ولا حديثًا).
      const text = 'تَقَعُ الْمَكْتَبَةُ فِي وَسَطِ الْمَدِينَةِ.';
      final c = ProviderContainer();
      addTearDown(c.dispose);
      Future<Text> pump() async {
        await tester.pumpWidget(UncontrolledProviderScope(
          container: c,
          child: const MaterialApp(home: Scaffold(body: AtharScholarlyText(text))),
        ));
        return tester.widget<Text>(find.byType(Text));
      }

      var t = await pump();
      expect(t.data, text);
      expect(t.style?.fontFamily, AtharFonts.amiri);
      expect(t.style?.height, AtharFonts.scholarlyLineHeight);
      // Amiri يُكبَّر ×1.2 عن حجم bodyLarge ليعادل Noto Naskh بصريًا.
      final body =
          Theme.of(tester.element(find.byType(Text))).textTheme.bodyLarge!.fontSize!;
      expect(t.style?.fontSize, closeTo(body * 1.2, 0.001));
      expect(t.textAlign, TextAlign.start);

      c.read(settingsProvider.notifier).setScholarlyFont(ScholarlyFont.naskh);
      t = await pump();
      expect(t.data, text);
      expect(t.style?.fontFamily, AtharFonts.naskh);
      expect(t.style?.fontSize, closeTo(body, 0.001));
    });

    test('AtharScholarlyText يرفض النص القرآني ونصوص الواجهة', () {
      expect(() => AtharScholarlyText('', kind: ContentKind.quran), throwsAssertionError);
      expect(() => AtharScholarlyText('', kind: ContentKind.ui), throwsAssertionError);
    });
  });
}
