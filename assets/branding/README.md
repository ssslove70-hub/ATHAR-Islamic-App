# هوية أثر — الأيقونة والشعار

مصدر التصميم واحد: `AtharLogoPainter` و`AtharLogoGeometry` في `lib/core/widgets/athar_logo.dart`.
محراب ذهبي مبسّط داخل مربع متدرج (زمردي ← زمردي عميق ← كحلي)، وثلاث نقاط عاجية تصغر صعودًا ترمز إلى «الأثر» الذي يبقى.

| الملف | الاستخدام |
|---|---|
| `athar-icon-512.png` | أيقونة Google Play (512×512، مربع كامل؛ المتجر يطبّق القناع) |
| `athar-logo-1024.png` | الشعار كاملًا بدقة عالية (للوثائق والعروض) |

موارد Android (`android/app/src/main/res/`):
- `mipmap-anydpi-v26/ic_launcher.xml` و`ic_launcher_round.xml`: أيقونة تكيفية (Android 8+) من ثلاث طبقات:
  - `drawable/ic_launcher_background.xml`: تدرج الهوية.
  - `drawable/ic_launcher_foreground.xml`: المحراب والنقاط داخل المنطقة الآمنة (دائرة 66 من 108dp).
  - `drawable/ic_launcher_monochrome.xml`: الشكل بلون واحد لأيقونات Android 13 الملوّنة بالثيم.
- `mipmap-*dpi/ic_launcher.png` و`ic_launcher_round.png`: للأنظمة الأقدم (48 إلى 192 بكسل).
- `drawable/splash_logo.xml`: شعار الشاشة الافتتاحية قبل Android 12.

## إعادة التوليد بعد تعديل الشعار
```bash
python3 tool/brand/generate_android_vectors.py
flutter test tool/brand/generate_brand_assets_test.dart
flutter test --update-goldens test/goldens
```
السكربت الأول يقرأ الثوابت من كود الشعار ومن `app_colors.dart` مباشرة، فلا تُكتب الأرقام مرتين.
لا خطوط ولا صور من أطراف خارجية في الأيقونة؛ كلها أشكال هندسية مرسومة في هذا المستودع.
