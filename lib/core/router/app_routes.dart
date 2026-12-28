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
}
