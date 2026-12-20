/// أقسام مركز العلوم الشرعية (كتالوج واجهة؛ لا محتوى شرعي).
enum ScienceSection {
  quranSciences('quran', '4–7'),
  hadith('hadith', '6'),
  fiqh('fiqh', '7'),
  aqeedah('aqeedah', '7'),
  usul('usul', '7'),
  seerah('seerah', '7'),
  tajweed('tajweed', '5'),
  arabic('arabic', '7'),
  library('library', '7');

  const ScienceSection(this.id, this.phase);
  final String id;

  /// المرحلة المخطط لها في docs/ROADMAP.md.
  final String phase;

  static ScienceSection? byId(String id) {
    for (final s in values) {
      if (s.id == id) return s;
    }
    return null;
  }
}
