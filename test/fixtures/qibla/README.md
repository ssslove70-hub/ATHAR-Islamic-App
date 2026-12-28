# مراجع اتجاه القبلة

يقارن `test/features/qibla/qibla_reference_test.dart` محرك القبلة بالملفين التاليين.
الحدود ثابتة في الاختبار، ولا تُوسَّع لإنجاحه.

| الملف | المصدر | الترخيص | الحد في الاختبار |
|---|---|---|---|
| `adhan-js-qibla.json` | القيم المنشورة في `test/qibla.test.ts` من [adhan-js](https://github.com/batoulapps/adhan-js)، أرشيف الإيداع `aa94a4b4bc50d8e697ff5d98ca98873b38525cd3`. 11 مدينة، منسوخة دون تعديل. | MIT، © 2016 Batoul Apps؛ النص في `test/fixtures/prayer/LICENSE-adhan-js.txt` | فرق < 0.0005°، أي `toBeCloseTo(value, 3)` كما في adhan-js |
| `geographiclib-qibla.json` | مولَّد بـ `generate_geographiclib.py` من GeographicLib 2.1 (C. F. F. Karney, *Algorithms for geodesics*, J. Geodesy 87, 2013): حل جيوديسي عكسي على إهليلج WGS84. 22 مدينة. | الملف ناتج حساب، لا نص منسوخ | الاتجاه ≤ 0.3°، والمسافة ≤ 0.6% |

**ما يقيسه كل مرجع:**
- adhan-js يستعمل الصيغة الكروية نفسها، فهو مرجع **انحدار** يثبت أن النقل صحيح، لا مرجع مستقل للدقة.
- GeographicLib يحسب على الشكل الإهليلجي الحقيقي للأرض، فيقيس خطأ التقريب الكروي المعلن في التطبيق.
  - عند إنشاء الملف كان أكبر فرق في الاتجاه 0.179° (سانتياغو)، وأكبر فرق في المسافة 0.469% (جوهانسبرغ).

**مراجع أخرى داخل `qibla_calculator_test.dart`، بلا ملفات:**
- حالات مغلقة الصيغة (خط طول مكة، والقطبان، وخط الاستواء، والنقطة المقابلة).
- تنفيذ ثانٍ مستقل بالمتجهات على شبكة عالمية كل 10° وعلى 2000 نقطة عشوائية.
- نصف القطر R₁ = (2a + b)/3 مشتق من محوري GRS80 المنشورين، لا من ثابت المحرك.

**إحداثيات المدن** مدخلات للاختبار فقط: المحرك والمرجع يحسبان من النقطة نفسها، فلا تؤثر دقتها في المقارنة.

**إعادة التوليد** (خارج المشروع؛ GeographicLib لا يدخل `pubspec`):
```bash
pip install --target /tmp/pylib geographiclib==2.1
PYTHONPATH=/tmp/pylib python3 -P test/fixtures/qibla/generate_geographiclib.py > test/fixtures/qibla/geographiclib-qibla.json
```
