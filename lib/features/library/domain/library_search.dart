import 'library_source.dart';

/// عبارة البحث وفلاتره. الفلاتر تُطبق على بيانات النتيجة نفسها، ولا تُخمَّن.
class LibraryQuery {
  const LibraryQuery(this.text, {this.categories = const {}});

  final String text;

  /// فارغة = كل العلوم.
  final Set<LibraryCategory> categories;

  bool get isEmpty => text.trim().isEmpty;
}

/// مصدر النص: منقول حرفيًا من مصدره، أو مدخل موثق من المستخدم، أو تحليل آلي.
enum HitProvenance { transmitted, userDocumented, automated }

/// مستوى التوثيق (فلتر «مستوى التوثيق»).
enum DocumentationLevel {
  /// نص مضمّن مفحوص السلامة (Tanzil).
  verifiedText,

  /// اعتمده مراجع شرعي على الخادم.
  approved,

  /// مسودة موثقة بمصدرها لم تُراجع بعد.
  draft,

  /// نص من واجهة مزود، كما أرسله.
  providerText,
}

/// نوع المادة (فلتر «نوع المادة»).
enum HitMaterial { ayah, hadith, narrator, criticStatement, fiqh, book, other }

/// فقرة من مصدر واحد. لا تُدمج فقرات المصادر المختلفة أبدًا.
class LibraryHit {
  const LibraryHit({
    required this.sourceId,
    required this.excerpt,
    required this.work,
    required this.provenance,
    required this.documentation,
    required this.material,
    this.author,
    this.edition,
    this.position,
    this.volume,
    this.page,
    this.deathAh,
    this.uri,
    this.route,
  });

  final String sourceId;

  /// النص كما هو في مصدره، دون تعديل.
  final String excerpt;
  final String work;
  final String? author;
  final String? edition;

  /// الجزء والصفحة والرقم، أو رقم السورة والآية.
  final String? position;

  /// الجزء والصفحة منفصلين، لعرض المقارنة.
  final String? volume;
  final String? page;

  /// سنة وفاة المؤلف أو الراوي إن وُثقت (فلتر التاريخ).
  final int? deathAh;
  final HitProvenance provenance;
  final DocumentationLevel documentation;
  final HitMaterial material;

  /// رابط الموضع في المصدر الأصلي، إن وُجد.
  final Uri? uri;

  /// مسار داخل التطبيق (شجرة الأسانيد، المصحف).
  final String? route;
}

/// حالة كل مصدر في البحث، منفصلة عن غيره.
enum SourceState {
  ok,
  empty,
  offline,
  failed,
  timedOut,
  needsKey,
  needsAccount,
  externalOnly,

  /// يحتاج موافقة حقوقية؛ تُفتح صفحته الرسمية فقط.
  needsRights,

  /// لم يُتحقق من عنوانه الرسمي بعد؛ لا رابط.
  notLinked,
}

class ConnectorOutcome {
  const ConnectorOutcome(
    this.sourceId,
    this.state, {
    this.hits = const [],
    this.link,
    this.error,
  });

  final String sourceId;
  final SourceState state;
  final List<LibraryHit> hits;

  /// رابط فتح البحث أو الصفحة الرسمية في المتصفح.
  final Uri? link;
  final String? error;
}
