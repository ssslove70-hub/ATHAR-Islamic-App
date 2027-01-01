// صيغة استيراد المحتوى العلمي وفحصها (docs/IMPORT.md).
//
// Dart خالص بلا Flutter، فتعمل في التطبيق وفي أداة سطر الأوامر
// (tool/isnad_import.dart). لا تكتب شيئًا: تقرأ الملف وتعيد تقريرًا.
//
// الضوابط:
// - كل سجل علمي بمصدره وموضعه؛ ما لا مصدر له خطأ يمنع الاستيراد.
// - الراوي في السلسلة يُربط بهوية فقط بمرجع صريح (narrator). تطابق الأسماء
//   لا يربط ولا يدمج؛ يُذكر في التقرير تنبيهًا للمراجع فقط.
// - نص الإسناد (rawText) يُستورد كما هو حرفًا بحرف.
// - كل ما يُستورد مسودة، ولا يُعتمد إلا بالمراجعة على الخادم.

import 'dart:convert';

import '../../quran/domain/ayah_counts.dart';

const importFormat = 'athar.isnad.import';
const importVersion = 1;

/// مرجع إلى سجل موجود مسبقًا (على الجهاز أو معتمد من الخادم).
const existingPrefix = 'id:';

final _uuid = RegExp(
  r'^[0-9a-f]{8}-[0-9a-f]{4}-4[0-9a-f]{3}-[89ab][0-9a-f]{3}-[0-9a-f]{12}$',
);

class ImportIssue {
  const ImportIssue(this.path, this.message);

  /// موضع الحقل في الملف، مثل `isnads[2].chain[0].narrator`.
  final String path;
  final String message;

  @override
  String toString() => '$path: $message';
}

class ImportCitation {
  const ImportCitation(this.source, {this.volume, this.page, this.number});
  final String source;
  final String? volume;
  final String? page;
  final String? number;
}

class ImportLink {
  const ImportLink(this.name, {this.form, this.narrator});
  final String name;
  final String? form;
  final String? narrator;
}

/// الملف بعد الفحص. القوائم بترتيب الملف.
class ImportBundle {
  final sources = <Map<String, Object?>>[];
  final narrators = <Map<String, Object?>>[];
  final hadiths = <Map<String, Object?>>[];
  final isnads = <Map<String, Object?>>[];
  final madars = <Map<String, Object?>>[];
  final relations = <Map<String, Object?>>[];
  final criticStatements = <Map<String, Object?>>[];
  final narratorLinks = <Map<String, Object?>>[];
  final ayahHadithLinks = <Map<String, Object?>>[];
  final fiqhIssues = <Map<String, Object?>>[];
  final fiqhPositions = <Map<String, Object?>>[];
  final fiqhEvidences = <Map<String, Object?>>[];

  int get total =>
      sources.length +
      narrators.length +
      hadiths.length +
      isnads.length +
      madars.length +
      relations.length +
      criticStatements.length +
      narratorLinks.length +
      ayahHadithLinks.length +
      fiqhIssues.length +
      fiqhPositions.length +
      fiqhEvidences.length;
}

class ImportReport {
  ImportReport(this.bundle, this.errors, this.warnings);

  final ImportBundle bundle;

  /// يمنع أي منها الاستيراد كله.
  final List<ImportIssue> errors;

  /// للمراجع: لا تمنع، ولا يُتصرف فيها آليًا.
  final List<ImportIssue> warnings;

  bool get ok => errors.isEmpty;

  Map<String, int> get counts => {
    'sources': bundle.sources.length,
    'narrators': bundle.narrators.length,
    'hadiths': bundle.hadiths.length,
    'isnads': bundle.isnads.length,
    'madars': bundle.madars.length,
    'relations': bundle.relations.length,
    'criticStatements': bundle.criticStatements.length,
    'narratorLinks': bundle.narratorLinks.length,
    'ayahHadithLinks': bundle.ayahHadithLinks.length,
    'fiqhIssues': bundle.fiqhIssues.length,
    'fiqhPositions': bundle.fiqhPositions.length,
    'fiqhEvidences': bundle.fiqhEvidences.length,
  };

  String describe() {
    final b = StringBuffer()
      ..writeln(
        ok
            ? 'OK: ready to import as drafts'
            : 'ERRORS: nothing will be imported',
      )
      ..writeln(counts.entries.map((e) => '${e.key}=${e.value}').join(' '));
    for (final e in errors) {
      b.writeln('error   $e');
    }
    for (final w in warnings) {
      b.writeln('warning $w');
    }
    return b.toString();
  }
}

/// يفحص نص ملف الاستيراد كاملًا. لا يرمي: كل خلل يعود في التقرير.
ImportReport checkImport(String text) {
  final errors = <ImportIssue>[];
  final warnings = <ImportIssue>[];
  final bundle = ImportBundle();
  Object? root;
  try {
    root = jsonDecode(text);
  } on FormatException catch (e) {
    errors.add(ImportIssue(r'$', 'not valid JSON: ${e.message}'));
    return ImportReport(bundle, errors, warnings);
  }
  if (root is! Map<String, Object?>) {
    errors.add(const ImportIssue(r'$', 'the file must be a JSON object'));
    return ImportReport(bundle, errors, warnings);
  }
  if (root['format'] != importFormat) {
    errors.add(const ImportIssue('format', 'must be "$importFormat"'));
  }
  if (root['version'] != importVersion) {
    errors.add(const ImportIssue('version', 'must be $importVersion'));
  }
  const known = {
    'format',
    'version',
    'label',
    'sources',
    'narrators',
    'hadiths',
    'isnads',
    'madars',
    'relations',
    'criticStatements',
    'narratorLinks',
    'ayahHadithLinks',
    'fiqhIssues',
    'fiqhPositions',
    'fiqhEvidences',
  };
  for (final k in root.keys) {
    if (!known.contains(k)) errors.add(ImportIssue(k, 'unknown section'));
  }

  final refs = <String, Set<String>>{
    'source': {},
    'narrator': {},
    'hadith': {},
    'isnad': {},
    'fiqhIssue': {},
    'fiqhPosition': {},
  };

  List<Map<String, Object?>> section(String name) {
    final v = root! as Map<String, Object?>;
    final s = v[name];
    if (s == null) return const [];
    if (s is! List) {
      errors.add(ImportIssue(name, 'must be a list'));
      return const [];
    }
    final out = <Map<String, Object?>>[];
    for (var i = 0; i < s.length; i++) {
      final e = s[i];
      if (e is Map<String, Object?>) {
        out.add(e);
      } else {
        errors.add(ImportIssue('$name[$i]', 'must be an object'));
        out.add(const {});
      }
    }
    return out;
  }

  String? str(
    Map<String, Object?> m,
    String key,
    String at, {
    bool required = false,
    int max = 20000,
  }) {
    final v = m[key];
    if (v == null) {
      if (required) errors.add(ImportIssue('$at.$key', 'required'));
      return null;
    }
    if (v is! String) {
      errors.add(ImportIssue('$at.$key', 'must be text'));
      return null;
    }
    if (v.trim().isEmpty) {
      if (required) errors.add(ImportIssue('$at.$key', 'must not be empty'));
      return null;
    }
    if (v.length > max) {
      errors.add(ImportIssue('$at.$key', 'longer than $max characters'));
    }
    return v;
  }

  int? integer(
    Map<String, Object?> m,
    String key,
    String at,
    int min,
    int max,
  ) {
    final v = m[key];
    if (v == null) return null;
    if (v is! int || v < min || v > max) {
      errors.add(
        ImportIssue('$at.$key', 'must be a whole number from $min to $max'),
      );
      return null;
    }
    return v;
  }

  void defineRef(String kind, Map<String, Object?> m, String at) {
    final r = str(m, 'ref', at, required: true, max: 100);
    if (r == null) return;
    if (r.startsWith(existingPrefix)) {
      errors.add(
        ImportIssue(
          '$at.ref',
          'a new record\'s ref cannot start with "$existingPrefix"',
        ),
      );
    } else if (!refs[kind]!.add(r)) {
      errors.add(ImportIssue('$at.ref', 'duplicate $kind ref "$r"'));
    }
  }

  // يتحقق من المراجع بعد قراءة كل الأقسام، فلا يهم ترتيبها في الملف.
  final pending = <(String kind, String ref, String path)>[];
  String? useRef(
    String kind,
    Map<String, Object?> m,
    String key,
    String at, {
    bool required = true,
  }) {
    final r = str(m, key, at, required: required, max: 100);
    if (r != null) pending.add((kind, r, '$at.$key'));
    return r;
  }

  ImportCitation? citation(
    Map<String, Object?> m,
    String key,
    String at, {
    bool required = true,
  }) {
    final c = m[key];
    if (c == null) {
      if (required) {
        errors.add(
          ImportIssue(
            '$at.$key',
            'required: every scholarly record cites its source',
          ),
        );
      }
      return null;
    }
    if (c is! Map<String, Object?>) {
      errors.add(ImportIssue('$at.$key', 'must be an object'));
      return null;
    }
    final p = '$at.$key';
    final source = useRef('source', c, 'source', p);
    final volume = str(c, 'volume', p, max: 50);
    final page = str(c, 'page', p, max: 50);
    final number = str(c, 'number', p, max: 50);
    if (page == null && number == null) {
      warnings.add(
        ImportIssue(p, 'no page or number: the position cannot be checked'),
      );
    }
    return source == null
        ? null
        : ImportCitation(source, volume: volume, page: page, number: number);
  }

  final sources = section('sources');
  for (var i = 0; i < sources.length; i++) {
    final at = 'sources[$i]';
    final m = sources[i];
    defineRef('source', m, at);
    str(m, 'title', at, required: true, max: 300);
    str(m, 'author', at, max: 300);
    str(m, 'edition', at, max: 300);
    str(m, 'publisher', at, max: 300);
    bundle.sources.add(m);
  }

  final byName = <String, List<String>>{};
  final narrators = section('narrators');
  for (var i = 0; i < narrators.length; i++) {
    final at = 'narrators[$i]';
    final m = narrators[i];
    defineRef('narrator', m, at);
    final name = str(m, 'name', at, required: true, max: 200);
    str(m, 'kunya', at, max: 200);
    str(m, 'nisba', at, max: 200);
    integer(m, 'tabaqa', at, 1, 20);
    integer(m, 'deathAh', at, 1, 1500);
    final bio = str(m, 'bio', at, max: 20000);
    if (bio != null) {
      citation(m, 'bioCitation', at);
    } else if (m['bioCitation'] != null) {
      warnings.add(
        ImportIssue('$at.bioCitation', 'a citation without a biography'),
      );
    }
    if (name != null) byName.putIfAbsent(_key(name), () => []).add(at);
    bundle.narrators.add(m);
  }
  for (final same in byName.values.where((v) => v.length > 1)) {
    warnings.add(
      ImportIssue(
        same.join(', '),
        'same name: kept as separate narrators; merging needs a reviewer and a source',
      ),
    );
  }

  final hadiths = section('hadiths');
  for (var i = 0; i < hadiths.length; i++) {
    final at = 'hadiths[$i]';
    final m = hadiths[i];
    defineRef('hadith', m, at);
    str(m, 'title', at, required: true, max: 200);
    str(m, 'matn', at, required: true, max: 20000);
    bundle.hadiths.add(m);
  }

  final linkedInHadith = <String, Set<String>>{};
  final seenRoutes = <String, String>{};
  final isnads = section('isnads');
  for (var i = 0; i < isnads.length; i++) {
    final at = 'isnads[$i]';
    final m = isnads[i];
    defineRef('isnad', m, at);
    final hadith = useRef('hadith', m, 'hadith', at);
    final cite = citation(m, 'citation', at);
    final raw = str(m, 'rawText', at, required: true, max: 20000);
    str(m, 'matnText', at, max: 20000);
    final chain = m['chain'];
    if (chain is! List || chain.isEmpty) {
      errors.add(
        ImportIssue('$at.chain', 'a non-empty list of narrators is required'),
      );
    } else {
      for (var j = 0; j < chain.length; j++) {
        final l = chain[j];
        final p = '$at.chain[$j]';
        if (l is! Map<String, Object?>) {
          errors.add(ImportIssue(p, 'must be an object'));
          continue;
        }
        str(l, 'name', p, required: true, max: 200);
        str(l, 'form', p, max: 40);
        final n = useRef('narrator', l, 'narrator', p, required: false);
        if (n == null) {
          warnings.add(
            ImportIssue(p, 'not linked to a narrator: kept as written'),
          );
        } else if (hadith != null) {
          linkedInHadith.putIfAbsent(hadith, () => {}).add(n);
        }
      }
    }
    if (hadith != null && cite != null && raw != null) {
      final key =
          '$hadith|${cite.source}|${cite.volume}|${cite.page}|${cite.number}|${_key(raw)}';
      final first = seenRoutes[key];
      if (first != null) {
        warnings.add(ImportIssue(at, 'looks like a duplicate of $first'));
      } else {
        seenRoutes[key] = at;
      }
    }
    bundle.isnads.add(m);
  }

  final madars = section('madars');
  for (var i = 0; i < madars.length; i++) {
    final at = 'madars[$i]';
    final m = madars[i];
    final hadith = useRef('hadith', m, 'hadith', at);
    final narrator = useRef('narrator', m, 'narrator', at);
    str(m, 'rationale', at, required: true, max: 5000);
    str(m, 'criticQuote', at, max: 5000);
    citation(m, 'citation', at);
    if (hadith != null &&
        narrator != null &&
        !hadith.startsWith(existingPrefix) &&
        !(linkedInHadith[hadith]?.contains(narrator) ?? false)) {
      errors.add(
        ImportIssue(
          '$at.narrator',
          'the madar must be a linked narrator in this hadith\'s routes',
        ),
      );
    }
    bundle.madars.add(m);
  }

  final relations = section('relations');
  for (var i = 0; i < relations.length; i++) {
    final at = 'relations[$i]';
    final m = relations[i];
    final a = useRef('hadith', m, 'hadith', at);
    final b = useRef('hadith', m, 'related', at);
    final kind = str(m, 'kind', at, required: true, max: 20);
    if (kind != null && kind != 'mutabaa' && kind != 'shahid') {
      errors.add(ImportIssue('$at.kind', 'must be "mutabaa" or "shahid"'));
    }
    if (a != null && a == b) {
      errors.add(
        ImportIssue('$at.related', 'a hadith is not related to itself'),
      );
    }
    str(m, 'note', at, max: 5000);
    citation(m, 'citation', at);
    bundle.relations.add(m);
  }

  final critics = section('criticStatements');
  for (var i = 0; i < critics.length; i++) {
    final at = 'criticStatements[$i]';
    final m = critics[i];
    final hasNarrator = m['narrator'] != null;
    final hasIsnad = m['isnad'] != null;
    if (hasNarrator == hasIsnad) {
      errors.add(ImportIssue(at, 'give exactly one of "narrator" or "isnad"'));
    }
    if (hasNarrator) useRef('narrator', m, 'narrator', at);
    if (hasIsnad) useRef('isnad', m, 'isnad', at);
    str(m, 'critic', at, required: true, max: 200);
    str(m, 'statement', at, required: true, max: 5000);
    citation(m, 'citation', at);
    bundle.criticStatements.add(m);
  }

  final links = section('narratorLinks');
  for (var i = 0; i < links.length; i++) {
    final at = 'narratorLinks[$i]';
    final m = links[i];
    final s = useRef('narrator', m, 'shaykh', at);
    final t = useRef('narrator', m, 'student', at);
    if (s != null && s == t) {
      errors.add(
        ImportIssue('$at.student', 'a narrator is not their own shaykh'),
      );
    }
    str(m, 'note', at, max: 5000);
    citation(m, 'citation', at);
    bundle.narratorLinks.add(m);
  }

  final ayahLinks = section('ayahHadithLinks');
  for (var i = 0; i < ayahLinks.length; i++) {
    final at = 'ayahHadithLinks[$i]';
    final m = ayahLinks[i];
    final key = m['ayah'];
    if (key is! String || !RegExp(r'^\d{1,3}:\d{1,3}$').hasMatch(key)) {
      errors.add(ImportIssue('$at.ayah', 'an ayah is given as "surah:ayah"'));
    } else if (!isValidAyahKey(key)) {
      errors.add(ImportIssue('$at.ayah', 'no such ayah "$key"'));
    }
    useRef('hadith', m, 'hadith', at);
    str(m, 'note', at, max: 5000);
    citation(m, 'citation', at);
    bundle.ayahHadithLinks.add(m);
  }

  // موسوعة المسائل الفقهية: كل قول ودليل بمصدره، ولا حكم ولا ترجيح في الملف.
  final issues = section('fiqhIssues');
  for (var i = 0; i < issues.length; i++) {
    final at = 'fiqhIssues[$i]';
    final m = issues[i];
    defineRef('fiqhIssue', m, at);
    str(m, 'title', at, required: true, max: 300);
    str(m, 'chapter', at, required: true, max: 60);
    for (final k in ['description', 'topic', 'classification', 'keywords']) {
      str(m, k, at);
    }
    bundle.fiqhIssues.add(m);
  }

  final positions = section('fiqhPositions');
  for (var i = 0; i < positions.length; i++) {
    final at = 'fiqhPositions[$i]';
    final m = positions[i];
    defineRef('fiqhPosition', m, at);
    useRef('fiqhIssue', m, 'issue', at);
    final school = str(m, 'school', at, max: 40);
    final scholar = str(m, 'scholar', at, max: 300);
    if (school == null && scholar == null) {
      errors.add(ImportIssue(at, 'give the "school" or the "scholar"'));
    }
    if (school != null && !RegExp(r'^[a-z_]{2,40}$').hasMatch(school)) {
      errors.add(ImportIssue('$at.school', 'a lowercase key such as "hanafi"'));
    }
    str(m, 'position', at, required: true, max: 2000);
    str(m, 'quotedText', at, required: true);
    str(m, 'internalNote', at, max: 5000);
    citation(m, 'citation', at);
    bundle.fiqhPositions.add(m);
  }

  const evidenceKinds = {'quran', 'hadith', 'ijma', 'qiyas', 'other'};
  final evidences = section('fiqhEvidences');
  for (var i = 0; i < evidences.length; i++) {
    final at = 'fiqhEvidences[$i]';
    final m = evidences[i];
    useRef('fiqhIssue', m, 'issue', at);
    useRef('fiqhPosition', m, 'position', at, required: false);
    final kind = str(m, 'kind', at, required: true, max: 20);
    if (kind != null && !evidenceKinds.contains(kind)) {
      errors.add(ImportIssue('$at.kind', 'one of ${evidenceKinds.join(', ')}'));
    }
    final key = m['ayah'];
    if (key != null) {
      if (key is! String || !isValidAyahKey(key)) {
        errors.add(ImportIssue('$at.ayah', 'no such ayah "$key"'));
      }
    } else if (kind == 'quran') {
      errors.add(ImportIssue('$at.ayah', 'quran evidence names its ayah'));
    }
    if (m['hadith'] != null) {
      useRef('hadith', m, 'hadith', at);
    } else if (kind == 'hadith') {
      errors.add(ImportIssue('$at.hadith', 'hadith evidence names its hadith'));
    }
    str(m, 'text', at, required: true);
    str(m, 'istidlal', at);
    str(m, 'notes', at, max: 5000);
    citation(m, 'citation', at);
    if (m['takhrij'] != null) citation(m, 'takhrij', at);
    bundle.fiqhEvidences.add(m);
  }

  for (final (kind, ref, path) in pending) {
    if (ref.startsWith(existingPrefix)) {
      if (!_uuid.hasMatch(ref.substring(existingPrefix.length))) {
        errors.add(
          ImportIssue(path, 'an existing $kind is referenced as "id:<uuid>"'),
        );
      }
    } else if (!refs[kind]!.contains(ref)) {
      errors.add(ImportIssue(path, 'unknown $kind ref "$ref"'));
    }
  }
  if (bundle.total == 0 && errors.isEmpty) {
    errors.add(const ImportIssue(r'$', 'the file has no records'));
  }
  return ImportReport(bundle, errors, warnings);
}

// مفتاح مقارنة للتنبيه فقط: دون تشكيل ولا تطويل ولا فراغات زائدة.
String _key(String s) => s
    .replaceAll(RegExp('[\u064B-\u0652\u0670\u0640]'), '')
    .replaceAll(RegExp(r'\s+'), ' ')
    .trim();
