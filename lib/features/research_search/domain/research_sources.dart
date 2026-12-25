import 'research_source.dart';

/// كتالوج المصادر (المرحلة الأولى: فتح الصفحات الرسمية فقط).
///
/// الروابط كما حدّدها المالك، دون معاملات استعلام أو مسارات داخلية مخترعة.
/// أي تكامل برمجي مؤجل حتى التحقق من التصاريح وشروط الاستخدام.
const researchSources = <ResearchSource>[
  // مصادر شرعية وحديثية.
  ResearchSource(
    id: 'dorar',
    group: ResearchSourceGroup.shariaHadith,
    url: 'https://dorar.net',
    status: ResearchIntegrationStatus.apiNotIntegrated,
  ),
  ResearchSource(
    id: 'alifta-sunnah',
    group: ResearchSourceGroup.shariaHadith,
    url: 'https://sunna.alifta.gov.sa',
    status: ResearchIntegrationStatus.needsPermission,
  ),
  // مكتبات الكتب والمخطوطات.
  ResearchSource(
    id: 'shamela',
    group: ResearchSourceGroup.booksManuscripts,
    url: 'https://shamela.ws/search',
    status: ResearchIntegrationStatus.needsPermission,
  ),
  ResearchSource(
    id: 'ketabonline',
    group: ResearchSourceGroup.booksManuscripts,
    url: 'https://ketabonline.com',
    status: ResearchIntegrationStatus.needsPermission,
  ),
  ResearchSource(
    id: 'waqfeya',
    group: ResearchSourceGroup.booksManuscripts,
    url: 'https://waqfeya.net/search',
    status: ResearchIntegrationStatus.needsPermission,
  ),
  ResearchSource(
    id: 'turath',
    group: ResearchSourceGroup.booksManuscripts,
    url: 'https://turath.io',
    status: ResearchIntegrationStatus.needsPermission,
  ),
  // مصادر بحثية وأكاديمية.
  ResearchSource(
    id: 'openalex',
    group: ResearchSourceGroup.academic,
    url: 'https://openalex.org',
    status: ResearchIntegrationStatus.apiNotIntegrated,
  ),
  ResearchSource(
    id: 'crossref',
    group: ResearchSourceGroup.academic,
    url: 'https://search.crossref.org',
    status: ResearchIntegrationStatus.apiNotIntegrated,
  ),
];

/// مصادر مجموعة بعينها، بالترتيب الثابت أعلاه.
List<ResearchSource> researchSourcesIn(ResearchSourceGroup group) =>
    [for (final s in researchSources) if (s.group == group) s];
