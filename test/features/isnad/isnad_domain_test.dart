import 'package:athar/features/isnad/domain/arabic_normalize.dart';
import 'package:athar/features/isnad/domain/isnad_chain.dart';
import 'package:athar/features/isnad/domain/isnad_graph.dart';
import 'package:flutter_test/flutter_test.dart';

// أسماء اختبار محايدة (لا أسانيد ولا رواة حقيقيون): «راو-س» للصحابي،
// «راو-م» للمدار، وغيرها للطبقات الأدنى.
ChainLink l(String name, [String? id]) =>
    ChainLink(name: name, form: 'عن', narratorId: id);

void main() {
  group('التطبيع', () {
    test('يحذف التشكيل والتطويل ويوحد الألف والياء والتاء', () {
      expect(normalizeArabic('أَبُـو  إِسْحَاقَ'), 'ابو اسحاق');
      expect(normalizeArabic('مُوسَى'), normalizeArabic('موسي'));
      expect(normalizeArabic('طلحة'), 'طلحه');
    });
  });

  group('السلسلة', () {
    test('الترميز يحفظ الترتيب والربط', () {
      final c = [l('أ', 'n1'), l('ب'), l('ج', 'n3')];
      expect(decodeChain(encodeChain(c)), c);
    });

    test('يرفض سلسلة فارغة أو حلقة بلا اسم', () {
      expect(() => encodeChain(const []), throwsArgumentError);
      expect(() => decodeChain('[]'), throwsFormatException);
      expect(() => decodeChain('[{"name":" "}]'), throwsFormatException);
    });

    test('الاقتراح يقسم على صيغ الأداء بالترتيب ولا يربط بالرواة', () {
      final s = suggestChain(
        'وبه قال حدثنا راو أول قال حدثنا راو ثان، عن راو ثالث، أنه سمع راوٍ رابع رضي الله عنه',
      );
      expect(s.map((e) => e.name), [
        'راو أول',
        'راو ثان',
        'راو ثالث',
        'راوٍ رابع',
      ]);
      expect(s.map((e) => e.form), ['حدثنا', 'حدثنا', 'عن', 'سمع']);
      expect(s.every((e) => e.narratorId == null), isTrue);
    });

    test('لا يعد الإشارة إلى النبي ﷺ حلقة رواة', () {
      final s = suggestChain(
        'حدثنا راو أول عن راو ثان عن النبي صلى الله عليه وسلم',
      );
      expect(s.map((e) => e.name), ['راو أول', 'راو ثان']);
    });

    test('واو العطف قبل الصيغة لا تدخل في الاسم', () {
      final s = suggestChain('حدثنا راو أول وحدثنا راو ثان');
      expect(s.map((e) => e.name), ['راو أول', 'راو ثان']);
      expect(s[1].form, 'حدثنا');
    });
  });

  group('الشبكة', () {
    // ثلاثة طرق تلتقي في المدار m عن الصحابي s، من ثلاثة تلاميذ مختلفين.
    final routes = [
      IsnadRoute('i1', [
        l('أ', 'a'),
        l('ت1', 't1'),
        l('م', 'm'),
        l('س', 's'),
      ], matn: 'لفظ1'),
      IsnadRoute('i2', [
        l('ب', 'b'),
        l('ت2', 't2'),
        l('م', 'm'),
        l('س', 's'),
      ], matn: 'لفظ2'),
      IsnadRoute('i3', [l('ج', 'c'), l('ت1', 't1'), l('م', 'm'), l('س', 's')]),
    ];
    final g = IsnadGraph(routes);

    test('ترتيب الرواة محفوظ في كل طريق', () {
      expect(g.keysOf('i1'), ['a', 't1', 'm', 's']);
      expect(g.shaykhsOf('t1'), {'m'});
      expect(g.studentsOf('m'), {'t1', 't2'});
    });

    test('الطبقات بالبعد عن آخر الإسناد', () {
      expect(g.nodes['s']!.depth, 1);
      expect(g.nodes['m']!.depth, 2);
      expect(g.layers.keys.toList(), [1, 2, 3, 4]);
    });

    test('الالتقاء والافتراق والمشتركون', () {
      expect(g.shared.map((n) => n.key), containsAll(['m', 's', 't1']));
      expect(g.convergencePoints.map((n) => n.key), containsAll(['m', 't1']));
      expect(g.divergencePoints, isEmpty);
    });

    test('مرشح المدار اقتراح آلي: الأكثر طرقًا ثم الأبعد عن الصحابي', () {
      final c = g.madarCandidates;
      expect(c.first.node.key, 'm');
      expect(c.first.routeCount, 3);
      expect(c.first.studentCount, 2);
      expect(MadarCandidate.provenance, 'automated');
      // الصحابي روى عنه تلميذ واحد هنا (m)، فليس مرشحًا.
      expect(c.map((e) => e.node.key), isNot(contains('s')));
    });

    test('الفروع عن المدار مع ألفاظ طرقها', () {
      final b = g.branchesFrom('m');
      expect(b.map((e) => e.student.key), ['t1', 't2']);
      expect(b.first.routes.map((r) => r.isnadId), ['i1', 'i3']);
      expect(b.last.routes.single.matn, 'لفظ2');
      expect(g.upperPathsOf('m'), {'m>s'});
    });

    test('المتابعات: طريق يلتقي في راوٍ محرر من غير التلميذ نفسه', () {
      final m = g.mutabaatOf('i1');
      expect(m.map((e) => (e.$1.isnadId, e.$2.key)), [
        ('i2', 'm'),
        ('i3', 't1'),
      ]);
    });

    test('تشابه الاسم لا يدمج راويين غير مربوطين', () {
      final g2 = IsnadGraph([
        IsnadRoute('x', [l('فلان'), l('س', 's')]),
        IsnadRoute('y', [l('فلان'), l('س', 's')]),
      ]);
      expect(g2.nodes.keys, containsAll(['u:x:1', 'u:y:1', 's']));
      expect(g2.shared.map((n) => n.key), ['s']);
      expect(g2.nodes['u:x:1']!.isLinked, isFalse);
    });

    test('هوية محررة واحدة بأسماء مكتوبة مختلفة عقدة واحدة', () {
      final g3 = IsnadGraph([
        IsnadRoute('x', [l('ابو فلان', 'n'), l('س', 's')]),
        IsnadRoute('y', [l('فلان بن فلان', 'n'), l('س', 's')]),
      ]);
      expect(g3.nodes['n']!.names, {'ابو فلان', 'فلان بن فلان'});
    });

    test('مرشحو الشواهد: طرق تنتهي إلى صحابي محرر آخر', () {
      final g4 = IsnadGraph([
        IsnadRoute('x', [l('أ', 'a'), l('س', 's')]),
        IsnadRoute('y', [l('ب', 'b'), l('ص', 's2')]),
        IsnadRoute('z', [l('ج', 'c'), l('غير مربوط')]),
      ]);
      expect(g4.shahidCandidatesOf('x').map((r) => r.isnadId), ['y']);
      expect(g4.shahidCandidatesOf('z'), isEmpty);
    });
  });
}
