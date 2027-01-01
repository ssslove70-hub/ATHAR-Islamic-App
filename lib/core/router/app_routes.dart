/// مسارات التطبيق.
abstract final class AppRoutes {
  /// الشاشة الافتتاحية (نقطة البداية؛ تنتقل إلى الرئيسية بـ go).
  static const splash = '/splash';

  // التبويبات الخمسة.
  static const home = '/home';
  static const quran = '/quran';
  static const memorization = '/memorization';
  static const sciences = '/sciences';
  static const assistant = '/assistant';

  // داخل التبويبات.
  static String memorizationTool(String id) => '$memorization/tool/$id';
  static String scienceSection(String id) => '$sciences/section/$id';
  static const researchSearch = '$sciences/research-search';

  /// المكتبة المركزية: بحث موحد عبر المصادر، وسجل المكتبات.
  static const library = '$sciences/library';
  static String librarySearch(String q) =>
      Uri(path: library, queryParameters: {'q': q}).toString();
  static const libraryRegistry = '$library/registry';

  // شجرة الأسانيد ومداراتها (قسم الحديث وعلومه).
  static const isnad = '$sciences/isnad';
  static String isnadHadith(String id) => '$isnad/hadith/$id';
  static String isnadNarrator(String id) => '$isnad/narrator/$id';
  static String isnadAddIsnad(String hadithId) =>
      '$isnad/hadith/$hadithId/add-isnad';
  static String isnadAddMadar(String hadithId) =>
      '$isnad/hadith/$hadithId/add-madar';
  static const isnadNewHadith = '$isnad/new/hadith';
  static const isnadNewNarrator = '$isnad/new/narrator';
  static const isnadNewSource = '$isnad/new/source';
  static const isnadImport = '$isnad/import';

  // موسوعة المسائل الفقهية (قسم الفقه وأصوله).
  static const fiqh = '$sciences/fiqh';
  static const fiqhNewIssue = '$fiqh/new';
  static String fiqhIssue(String id) => '$fiqh/issue/$id';
  static String fiqhEditIssue(String id) => '$fiqh/issue/$id/edit';
  static String fiqhCompare(String id) => '$fiqh/issue/$id/compare';
  static String fiqhAddPosition(String id) => '$fiqh/issue/$id/add-position';
  static String fiqhAddEvidence(String id, {String? positionId}) => Uri(
    path: '$fiqh/issue/$id/add-evidence',
    queryParameters: positionId == null ? null : {'position': positionId},
  ).toString();
  static String fiqhAddNote(String id) => '$fiqh/issue/$id/add-note';

  /// السورة [surah]، مع آية مختارة اختياريًا.
  static String quranSurah(int surah, {int? ayah}) =>
      '$quran/surah/$surah${ayah == null ? '' : '?ayah=$ayah'}';

  // صفحات فوق الإطار.
  static const settings = '/settings';
  static const more = '/more';
  static const prayer = '/prayer';
  static const prayerSettings = '$prayer/settings';
  static const adhkar = '/adhkar';
  static String adhkarCategory(String id) => '$adhkar/$id';
  static const qibla = '/qibla';
  static const compass = '/compass';
  static const calendar = '/calendar';
  static const myLibrary = '/my-library';
  static const journeys = '/journeys';
  static const about = '/about';
  static const privacy = '/privacy';
  static const account = '/account';
  static const review = '/account/review';
}
