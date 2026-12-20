/// تصنيفات مركز الأذكار (أسماء أقسام فقط؛ لا متن لأي ذكر).
enum AdhkarCategory {
  morning('morning'),
  evening('evening'),
  sleep('sleep'),
  waking('waking'),
  prayer('prayer'),
  ruqyah('ruqyah'),
  quranicDuas('quranic-duas'),
  propheticDuas('prophetic-duas');

  const AdhkarCategory(this.id);
  final String id;

  static AdhkarCategory? byId(String id) {
    for (final c in values) {
      if (c.id == id) return c;
    }
    return null;
  }
}
