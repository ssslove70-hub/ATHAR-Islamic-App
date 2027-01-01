/// سجل المكتبات المركزي: نموذج المصدر وحالات التكامل (docs/LIBRARY_INTEGRATIONS.md).
///
/// لا يوصف مصدر بأنه «متصل» إلا بموصل نجح فيه اختبار بحث حقيقي؛ يفرض ذلك
/// اختبار السجل. والروابط الرسمية كما تحققت منها، دون مسارات مخترعة.
library;

/// العلم الشرعي الذي يخدمه المصدر.
/// العلم الشرعي الذي يخدمه المصدر. general = المكتبات العامة.
enum LibraryCategory {
  hadith,
  quran,
  fiqh,
  aqidah,
  rijal,
  lugha,
  tarikh,
  manuscripts,
  general,
}

/// ما يمكن البحث عنه في المصدر (الوظائف المطلوبة لكل علم).
enum LibraryCapability {
  matn,
  variants,
  takhrij,
  isnad,
  narrators,
  jarhTadil,
  ilal,
  shuruh,
  mutabaat,
  criticStatements,
  mushaf,
  ayahSearch,
  tafsir,
  asbabNuzul,
  qiraat,
  gharib,
  irab,
  fiqhIssue,
  madhahib,
  evidence,
  aqidah,
  firaq,
  biography,
  lexicon,
  books,
  manuscripts,
  research,
  mustalah,
  sira,
}

/// نوع الجهة المزودة (provider_type).
enum ProviderType { bundled, local, api, website, catalog }

/// طريقة الوصول (integration_method).
enum IntegrationMethod {
  /// نص مضمّن في التطبيق بترخيص يسمح بذلك، مع فحص سلامته.
  bundledText,

  /// بيانات المستخدم الموثقة على الجهاز.
  localDatabase,

  /// واجهة برمجية عبر وسيط الخادم؛ المفتاح على الخادم وحده.
  serverRelay,

  /// رابط بحث الموقع الرسمي بعبارة المستخدم، بصيغة تحققت منها.
  searchLink,

  /// فتح الصفحة الرسمية ونسخ العبارة؛ لا صيغة بحث موثقة.
  officialPage,

  /// فهرس بيانات فقط: كتاب أو صنف كتب يُدل على مواضعه.
  catalog,
}

/// حالة الواجهة البرمجية (api_status).
enum ApiStatus {
  none,
  documentedNeedsKey,
  documentedNeedsApproval,
  notPublic,
  unverified,
}

/// ما يسمح به المصدر من حفظ (storage_permission).
enum StoragePermission {
  /// نقل حرفي مع النسبة والرابط، ولا تعديل (Tanzil).
  verbatimWithAttribution,

  /// بيانات المستخدم نفسه.
  userOwned,

  /// لا حفظ: يُفتح المصدر في المتصفح فقط.
  none,

  /// لم يثبت إذن؛ لا يُحفظ شيء حتى يثبت.
  unknown,
}

/// الحالات السبع (integration_status).
enum IntegrationStatus {
  connected,
  documentedApiNeedsKey,
  documentedMcp,
  externalSearchLink,
  catalogOnly,
  needsRightsApproval,
  underStudy,
}

/// مكتبة، أو كتاب وصنف كتب يُدل على المكتبات التي تحويه.
enum LibraryEntryKind { library, work, genre }

class LibrarySource {
  const LibrarySource({
    required this.id,
    required this.nameAr,
    required this.nameEn,
    required this.categories,
    required this.capabilities,
    required this.provider,
    required this.method,
    required this.status,
    required this.phase,
    this.kind = LibraryEntryKind.library,
    this.baseReference,
    this.searchTemplate,
    this.apiStatus = ApiStatus.none,
    this.authenticationRequired = false,
    this.license = '',
    this.attribution = '',
    this.storage = StoragePermission.none,
    this.lastVerifiedAt,
    this.heldBy = const [],
    this.note = '',
  });

  final String id;
  final String nameAr;
  final String nameEn;
  final Set<LibraryCategory> categories;

  /// subject: ما يُبحث عنه فيه.
  final Set<LibraryCapability> capabilities;
  final ProviderType provider;
  final IntegrationMethod method;
  final IntegrationStatus status;

  /// مرحلة التنفيذ (1–4) كما رتبها المالك.
  final int phase;
  final LibraryEntryKind kind;

  /// base_reference: الرابط الرسمي المتحقق منه، أو null إن لم يُتحقق منه بعد.
  final String? baseReference;

  /// صيغة رابط البحث بعبارة المستخدم، `{q}` موضعها؛ فقط بعد التحقق من نموذج
  /// البحث العام في الموقع نفسه.
  final String? searchTemplate;
  final ApiStatus apiStatus;
  final bool authenticationRequired;
  final String license;
  final String attribution;
  final StoragePermission storage;

  /// last_verified_at بصيغة YYYY-MM-DD.
  final String? lastVerifiedAt;

  /// للكتب والأصناف: معرّفات المكتبات التي تحويها.
  final List<String> heldBy;
  final String note;

  bool get searchEnabled =>
      status == IntegrationStatus.connected ||
      status == IntegrationStatus.documentedApiNeedsKey ||
      searchTemplate != null ||
      (baseReference != null && method == IntegrationMethod.officialPage);

  String name(String languageCode) => languageCode == 'ar' ? nameAr : nameEn;

  Uri? get baseUri => baseReference == null ? null : Uri.parse(baseReference!);

  /// رابط البحث بعبارة المستخدم إن ثبتت صيغته، وإلا الصفحة الرسمية.
  Uri? linkFor(String query) {
    final q = query.trim();
    if (searchTemplate != null && q.isNotEmpty) {
      return Uri.parse(
        searchTemplate!.replaceAll('{q}', Uri.encodeQueryComponent(q)),
      );
    }
    return baseUri;
  }
}
