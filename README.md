# ATHAR-Islamic-App
ATHAR - Islamic Smart Platform

---

# أَثَر | ATHAR

> **«رفيقك في القرآن والعلم والعبادة»**

منصة إسلامية ذكية متكاملة (تطبيق Android مبني بـ Flutter) تجمع القرآن الكريم والسنة والأذكار والتحفيظ والتجويد والفقه والعلوم الشرعية والعبادات، مع مساعد ذكي متخصص («رفيق أثر») يستند إلى مصادر معتمدة موثقة.

## الحالة الحالية: المرحلة 2 من 12 (بانتظار مراجعة المالك)
- المرحلة 1 (التأسيس): فرع `claude/sharp-thompson-nvpo92`.
- المرحلة 2 (الهوية البصرية والواجهات): فرع `claude/athar-phase-2-ui`، مبني على فرع المرحلة 1.

| ما أُنجز | ما لم يُنجز بعد |
|---|---|
| وثائق التخطيط الكاملة في `docs/` | محتوى المصحف والتحفيظ والأذكار والحديث والفقه (واجهاتها جاهزة بلا محتوى) |
| هيكل مشروع Flutter (Clean + Feature-based) | المساعد الذكي (الواجهة جاهزة وغير متصلة) |
| نظام تصميم: ألوان الهوية، مقاييس موحدة، 13 مكوّنًا في `lib/core/widgets/` | قاعدة البيانات المحلية والحسابات والمزامنة |
| خطوط Noto Sans Arabic وNoto Naskh Arabic وAmiri مضمّنة محليًا (OFL) — [سياسة الخطوط](docs/FONTS-POLICY.md) | القبلة (المرحلة 9) — الواجهة تعرض «—» فقط |
| عربية RTL افتراضية + إنجليزية، ووضعان فاتح وداكن | حفظ الإعدادات بعد إغلاق التطبيق (المرحلة 3) |
| ساعة حية رقمية وتناظرية، تاريخ ميلادي وهجري (أم القرى) مع تعديل ±1، عرض شهري، مناطق زمنية (`Asia/Gaza` افتراضيًا) | بناء APK (يحتاج Android SDK غير المتوفر في بيئة العمل الحالية) |
| أيقونة Android تكيفية (مع أحادية اللون) وأيقونة Google Play، وشاشة افتتاحية لـ Android 12+ وما قبله ثم شاشة أثر بالاسم والعبارة | |
| 301 اختبار منها 52 صورة Golden (هاتف ولوحي، فاتح وداكن، عربي وإنجليزي) | |
| مواقيت الصلاة (في فرع `claude/athar-prayer-times`، بانتظار المراجعة): محرك محلي مختبر بجداول مرجعية، و12 طريقة بوسم توثيق، وموقع يدوي بمنطقة زمنية خاصة به، والقادمة والعد التنازلي. لا أوقات قبل اختيار الطريقة والموقع، والإعدادات في الذاكرة فقط حتى مرحلة الحفظ | GPS، والأذان والتنبيهات، وحفظ إعدادات الصلاة |
| واجهة «البحث العلمي الموحّد» (`/sciences/research-search`): بحث خارجي فقط، تفتح المواقع الرسمية لثمانية مصادر في المتصفح. لا جلب نتائج داخل التطبيق، ولا API، ولا Scraping، ولا تخزين نتائج. العبارة في الذاكرة ما دامت الشاشة مفتوحة، ولا تُرسل إلى المصادر تلقائيًا، ولا تُحفظ سجلًا | تكامل المصادر برمجيًا (API) بعد التحقق من التصاريح وشروط الاستخدام |
| الشريط السفلي بخمسة أقسام، قائمة «المزيد»، NavigationRail للوحي؛ غير المكتمل يظهر صراحة «قيد التطوير» مع مرحلته | |

> لا يحتوي المستودع حاليًا على أي نص قرآني أو حديث أو ذكر. كل محتوى شرعي يُضاف في مرحلته من مصادر مرخصة وبعد المراجعة — انظر `docs/SHARIA-CONTENT.md`.

## الوثائق
| الملف | المحتوى |
|---|---|
| [docs/PRD.md](docs/PRD.md) | متطلبات المنتج والفئات والمبادئ |
| [docs/ARCHITECTURE.md](docs/ARCHITECTURE.md) | المعمارية والتقنيات والعمل دون إنترنت |
| [docs/DATABASE.md](docs/DATABASE.md) | تصميم قاعدة البيانات المحلية والسحابية |
| [docs/UI-UX.md](docs/UI-UX.md) | الهوية البصرية وخريطة الشاشات |
| [docs/ROADMAP.md](docs/ROADMAP.md) | المراحل الاثنتا عشرة ومعايير القبول |
| [docs/SHARIA-CONTENT.md](docs/SHARIA-CONTENT.md) | المصادر الشرعية والتراخيص وسير الاعتماد |
| [docs/AI-GUARDRAILS.md](docs/AI-GUARDRAILS.md) | ضوابط المساعد الذكي وبنية RAG |
| [docs/PRIVACY.md](docs/PRIVACY.md) | الخصوصية والأذونات |
| [docs/TESTING.md](docs/TESTING.md) | استراتيجية الاختبار |
| [docs/DEPLOYMENT.md](docs/DEPLOYMENT.md) | النشر والتوقيع وتقدير التكاليف |

## المتطلبات
- Flutter **3.50** (stable) أو أحدث، Dart **3.14**.
- Android SDK لبناء التطبيق وتشغيله.

## التشغيل
```bash
flutter pub get
flutter gen-l10n
flutter run
```

## التطوير
```bash
flutter analyze      # يجب أن يكون نظيفًا
flutter test         # unit + widget + golden
flutter test --exclude-tags golden          # على macOS/Windows
flutter test --update-goldens test/goldens  # بعد تغيير مقصود في الواجهة فقط
```

يشغّل [CI](.github/workflows/ci.yml) التحليل والاختبارات على كل PR إلى `main` وكل push إليه (تفاصيله في [docs/TESTING.md](docs/TESTING.md)).

### الهيكل
```
lib/
  main.dart, app.dart
  core/       theme/  router/  widgets/
  features/   home/ clock/ settings/ quran/ memorization/ sciences/ assistant/
              (كل ميزة: data/ domain/ presentation/)
  l10n/       app_ar.arb  app_en.arb  (generated/ تُولَّد تلقائيًا)
supabase/     migrations/  functions/ai-gateway/
test/         core/ features/ widget/
docs/
```

### إضافة نص مترجم
أضف المفتاح إلى `lib/l10n/app_ar.arb` و`lib/l10n/app_en.arb` ثم شغّل `flutter gen-l10n`.

### إضافة تقويم هجري حسابي آخر
نفّذ الواجهة `HijriConverter` (`lib/features/clock/domain/hijri_converter.dart`) وسجّله في `hijriConvertersProvider` مع اختبارات بتواريخ مرجعية.

## الأسرار
- **لا توضع** مفاتيح API أو كلمات مرور في التطبيق أو المستودع.
- أسرار الخادم عبر `supabase secrets set`. انظر `.env.example` و`env/example.json`.

## قواعد العمل
- التطوير على الفرع `claude/sharp-thompson-nvpo92`، ولا دمج في `main` دون موافقة المالك.
- لا خدمات مدفوعة ولا نشر دون موافقة المالك.
- كل مرحلة تُختبر وتُوثَّق قبل الانتقال إلى التالية.
