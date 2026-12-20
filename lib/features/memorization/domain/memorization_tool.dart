/// أدوات أكاديمية التحفيظ (كتالوج واجهة؛ لا بيانات مستخدم).
enum MemorizationTool {
  newMemorization('new'),
  review('review'),
  test('test'),
  log('log'),
  plan('plan'),
  reviewPlan('review-plan'),
  mutashabihat('mutashabihat'),
  recitation('recitation'),
  circles('circles');

  const MemorizationTool(this.id);
  final String id;

  /// كل الأدوات مخططة للمرحلة 5 (docs/ROADMAP.md).
  String get phase => '5';

  static MemorizationTool? byId(String id) {
    for (final t in values) {
      if (t.id == id) return t;
    }
    return null;
  }
}
