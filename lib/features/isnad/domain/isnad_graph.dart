import 'package:flutter/foundation.dart';

import 'isnad_chain.dart';

/// طريق واحد لحديث: معرّف الإسناد وحلقاته مرتبة (انظر [encodeChain]).
@immutable
class IsnadRoute {
  const IsnadRoute(this.isnadId, this.chain, {this.matn});

  final String isnadId;
  final List<ChainLink> chain;

  /// لفظ المتن في هذا الطريق إن سُجّل، لبيان اختلاف الرواة عن المدار.
  final String? matn;
}

/// عقدة في الشبكة. [key] معرّف الراوي المحرر، أو للاسم غير المربوط
/// `u:<isnadId>:<position>` فلا يلتقي اسمان غير مربوطين ولو تطابقا حرفًا.
@immutable
class NarratorNode {
  const NarratorNode({
    required this.key,
    required this.names,
    required this.routes,
    required this.depth,
  });

  final String key;

  /// الأسماء كما كُتبت في الطرق (قد تختلف ألفاظها لراوٍ واحد).
  final Set<String> names;
  final Set<String> routes;

  /// البعد عن آخر الإسناد: 1 للصحابي في المتصل. أصغر قيمة عبر الطرق.
  final int depth;

  bool get isLinked => !key.startsWith('u:');
}

/// مرشح للمدار من التحليل الآلي. اقتراح فقط: لا حالة اعتماد له، ولا يصير
/// مدارًا إلا بتحرير علمي موثق (جدول madars ومراجعته).
@immutable
class MadarCandidate {
  const MadarCandidate(this.node, this.routeCount, this.studentCount);

  final NarratorNode node;
  final int routeCount;
  final int studentCount;

  static const provenance = 'automated';
}

/// فرع عن المدار: تلميذ روى عنه، وطرقه.
@immutable
class MadarBranch {
  const MadarBranch(this.student, this.routes);

  final NarratorNode student;
  final List<IsnadRoute> routes;
}

/// شبكة طرق حديث. تحليل آلي يساعد المحرر؛ لا يحكم على صحة ولا ضعف.
class IsnadGraph {
  IsnadGraph(List<IsnadRoute> routes) : routes = List.unmodifiable(routes) {
    final names = <String, Set<String>>{};
    final inRoutes = <String, Set<String>>{};
    final depth = <String, int>{};
    for (final r in routes) {
      final keys = <String>[];
      for (var i = 0; i < r.chain.length; i++) {
        final l = r.chain[i];
        final k = l.narratorId ?? 'u:${r.isnadId}:${i + 1}';
        keys.add(k);
        (names[k] ??= {}).add(l.name);
        (inRoutes[k] ??= {}).add(r.isnadId);
        final d = r.chain.length - i;
        depth[k] = depth[k] == null || d < depth[k]! ? d : depth[k]!;
      }
      _keys[r.isnadId] = keys;
      for (var i = 0; i + 1 < keys.length; i++) {
        (_students[keys[i + 1]] ??= {}).add(keys[i]);
        (_shaykhs[keys[i]] ??= {}).add(keys[i + 1]);
      }
    }
    for (final k in names.keys) {
      nodes[k] = NarratorNode(
        key: k,
        names: names[k]!,
        routes: inRoutes[k]!,
        depth: depth[k]!,
      );
    }
  }

  final List<IsnadRoute> routes;
  final Map<String, NarratorNode> nodes = {};
  final Map<String, List<String>> _keys = {};
  final Map<String, Set<String>> _students = {};
  final Map<String, Set<String>> _shaykhs = {};

  /// مفاتيح عقد طريق بترتيبه.
  List<String> keysOf(String isnadId) => _keys[isnadId] ?? const [];

  Set<String> studentsOf(String key) => _students[key] ?? const {};
  Set<String> shaykhsOf(String key) => _shaykhs[key] ?? const {};

  /// رواة يشتركون في أكثر من طريق (بهوية محررة فقط).
  List<NarratorNode> get shared =>
      nodes.values.where((n) => n.isLinked && n.routes.length > 1).toList()
        ..sort(_byRoutesThenDepth);

  /// نقاط الالتقاء: راوٍ روى عنه أكثر من تلميذ في هذه الطرق.
  List<NarratorNode> get convergencePoints =>
      nodes.values.where((n) => studentsOf(n.key).length > 1).toList()
        ..sort(_byRoutesThenDepth);

  /// نقاط الافتراق (من جهة المصنفين): راوٍ روى عن أكثر من شيخ هنا.
  List<NarratorNode> get divergencePoints =>
      nodes.values.where((n) => shaykhsOf(n.key).length > 1).toList();

  /// طبقات العرض: العقد مجمعة بالبعد عن آخر الإسناد، تقريب بصري وليس طبقة
  /// رجالية (الطبقة الرجالية في سجل الراوي).
  Map<int, List<NarratorNode>> get layers {
    final m = <int, List<NarratorNode>>{};
    for (final n in nodes.values) {
      (m[n.depth] ??= []).add(n);
    }
    return Map.fromEntries(m.entries.toList()..sort((a, b) => a.key - b.key));
  }

  /// مرشحو المدار: رواة مشتركون بين طريقين فأكثر من تلاميذ مختلفين، الأكثر
  /// طرقًا ثم الأبعد عن الصحابي (حيث تجتمع الطرق). لا يُعتمد أي منهم آليًا.
  List<MadarCandidate> get madarCandidates =>
      [
        for (final n in shared)
          if (studentsOf(n.key).length > 1)
            MadarCandidate(n, n.routes.length, studentsOf(n.key).length),
      ]..sort((a, b) {
        final c = b.routeCount - a.routeCount;
        return c != 0 ? c : b.node.depth - a.node.depth;
      });

  /// الفروع عن مدار: كل تلميذ روى عنه، وطرقه (للمقارنة بين ألفاظهم).
  List<MadarBranch> branchesFrom(String madarKey) {
    final byStudent = <String, List<IsnadRoute>>{};
    for (final r in routes) {
      final keys = keysOf(r.isnadId);
      final i = keys.indexOf(madarKey);
      if (i > 0) (byStudent[keys[i - 1]] ??= []).add(r);
    }
    return [
      for (final e in byStudent.entries) MadarBranch(nodes[e.key]!, e.value),
    ]..sort((a, b) => b.routes.length - a.routes.length);
  }

  /// طرق فوق المدار (منه إلى آخر الإسناد) المختلفة، كل منها بمفاتيحه.
  Set<String> upperPathsOf(String madarKey) => {
    for (final r in routes)
      if (keysOf(r.isnadId).contains(madarKey))
        keysOf(r.isnadId)
            .sublist(keysOf(r.isnadId).indexOf(madarKey))
            .join('>'),
  };

  /// متابعات مقترحة لطريق: طرق أخرى تلتقي به في راوٍ محرر من غير طريق
  /// تلميذه فيه. تحليل آلي؛ نوع المتابعة (تامة أو قاصرة) تحرير علمي.
  List<(IsnadRoute, NarratorNode)> mutabaatOf(String isnadId) {
    final mine = keysOf(isnadId);
    final out = <(IsnadRoute, NarratorNode)>[];
    for (final r in routes) {
      if (r.isnadId == isnadId) continue;
      final other = keysOf(r.isnadId);
      for (var i = 0; i < mine.length; i++) {
        final j = other.indexOf(mine[i]);
        if (j < 0 || !nodes[mine[i]]!.isLinked) continue;
        final myStudent = i == 0 ? null : mine[i - 1];
        final theirStudent = j == 0 ? null : other[j - 1];
        if (myStudent != theirStudent) out.add((r, nodes[mine[i]]!));
        break;
      }
    }
    return out;
  }

  /// طرق تنتهي إلى صحابي محرر غير صحابي هذا الطريق: مرشحة شواهد، وتُعتمد
  /// شاهدًا بتحرير علمي (جدول hadith_relations).
  List<IsnadRoute> shahidCandidatesOf(String isnadId) {
    final last = keysOf(isnadId).lastOrNull;
    if (last == null || !nodes[last]!.isLinked) return const [];
    return [
      for (final r in routes)
        if (r.isnadId != isnadId &&
            nodes[keysOf(r.isnadId).last]!.isLinked &&
            keysOf(r.isnadId).last != last)
          r,
    ];
  }

  static int _byRoutesThenDepth(NarratorNode a, NarratorNode b) {
    final c = b.routes.length - a.routes.length;
    return c != 0 ? c : b.depth - a.depth;
  }
}
