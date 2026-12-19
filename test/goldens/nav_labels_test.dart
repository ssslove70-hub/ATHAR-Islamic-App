@Tags(['golden'])
library;

// يحتاج الخطوط الحقيقية (يحمّلها flutter_test_config.dart في هذا المجلد):
// خط الاختبار الافتراضي يرسم كل حرف مربعًا كاملًا فلا يصلح لقياس السطور.
import 'package:athar/features/clock/data/time_zone_service.dart';
import 'package:athar/features/settings/presentation/settings_controller.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../helpers/test_app.dart';

/// تسميات الشريط السفلي سطر واحد، والأيقونات على خط واحد، على هاتف 360dp.
void main() {
  setUpAll(TimeZoneService.ensureInitialized);

  for (final (lang, labels) in const [
    ('ar', ['الرئيسية', 'القرآن', 'التحفيظ', 'العلوم', 'رفيق أثر']),
    ('en', ['Home', 'Quran', 'Hifz', 'Sciences', 'Assistant']),
  ]) {
    for (final selected in [0, 4]) {
      testWidgets('تسميات الشريط السفلي سطر واحد ($lang، المحدد $selected)', (tester) async {
        usePhoneSize(tester);
        final c = makeContainer();
        c.read(settingsProvider.notifier).setLanguage(lang);
        await tester.pumpWidget(appFor(c));
        await tester.pumpAndSettle();
        final shell = tester.state<StatefulNavigationShellState>(
          find.byType(StatefulNavigationShell),
        );
        shell.widget.goBranch(selected);
        await tester.pumpAndSettle();
        final nav = find.byKey(const Key('bottom-nav'));
        final iconTops = <double>{};
        for (final label in labels) {
          final text = find.descendant(of: nav, matching: find.text(label));
          expect(text, findsOneWidget, reason: label);
          final p = tester.renderObject<RenderParagraph>(text);
          expect(p.didExceedMaxLines, isFalse, reason: label);
          // عدد الأسطر الفعلي من صناديق النص المرسوم.
          final boxes = p.getBoxesForSelection(
            TextSelection(baseOffset: 0, extentOffset: label.length),
          );
          final lines = boxes.map((b) => b.top.round()).toSet();
          expect(lines.length, 1, reason: '$label: ${lines.length} أسطر');
          iconTops.add(tester.getTopLeft(find.descendant(
            of: find.ancestor(of: text, matching: find.byType(NavigationDestination)),
            matching: find.byType(Icon),
          ).first).dy);
        }
        // كل الأيقونات على خط واحد.
        expect(iconTops.length, 1, reason: '$iconTops');
      });
    }
  }
}
