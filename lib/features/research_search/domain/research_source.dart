/// مجموعات مصادر البحث، تُعرض منفصلة ولا تُدمج في ترتيب موحّد.
enum ResearchSourceGroup { shariaHadith, booksManuscripts, academic }

/// حالة التكامل البرمجي لكل مصدر. في هذه المرحلة كل المصادر تُفتح في
/// المتصفح فقط (بحث خارجي)، ولا يجلب أثر أي نتيجة.
enum ResearchIntegrationStatus {
  /// بحث خارجي عبر الموقع الرسمي، دون تكامل مخطط حاليًا.
  externalSearch,

  /// أي تكامل برمجي يحتاج إلى تصريح من الجهة المالكة (لم تثبت واجهة عامة موثقة).
  needsPermission,

  /// للمصدر واجهة برمجية رسمية موثقة، لم تُدمج بعد (وقد تكون لها شروط).
  apiNotIntegrated,
}

/// مصدر بحث خارجي: معرّف ومجموعة ورابط رسمي وحالة التكامل.
/// الاسم والوصف في ملفات الترجمة، لا هنا.
class ResearchSource {
  const ResearchSource({
    required this.id,
    required this.group,
    required this.url,
    required this.status,
  });

  final String id;
  final ResearchSourceGroup group;

  /// الرابط الرسمي كما اعتمده المالك، دون أي معاملات لتمرير عبارة البحث.
  final String url;
  final ResearchIntegrationStatus status;

  Uri get uri => Uri.parse(url);

  /// اسم النطاق كما يظهر للمستخدم ليعرف إلى أين يذهب.
  String get host => uri.host;
}
