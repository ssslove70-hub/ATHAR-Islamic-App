# استيراد المحتوى العلمي

آلية لإدخال المحتوى من مصادر موثقة، قابلة للمراجعة والتصحيح قبل الاعتماد.

- الصيغة والفحص: `lib/features/isnad/domain/isnad_import_format.dart`.
- الكتابة: `lib/features/isnad/data/isnad_import.dart`.

## المسار

1. **إعداد الملف** من المصدر المطبوع أو المحقق، بالصيغة أدناه.
2. **الفحص** على الجهاز، ولا يكتب شيئًا:
   ```bash
   dart run tool/isnad/isnad_import.dart check <file.json>
   ```
   يطبع الأعداد والأخطاء والتنبيهات. رمز الخروج 1 إن وُجد خطأ.
3. **الإدخال** من التطبيق: شجرة الأسانيد ← إضافة ← «استيراد من ملف».
   - تلصق الملف، ويظهر التقرير نفسه.
   - لا يُحفظ شيء إن كان في الملف خطأ واحد.
   - الملف السليم يُحفظ كله مسودات في معاملة واحدة، أو لا يُحفظ منه شيء.
4. **المراجعة والتصحيح** في شاشات الوحدة، ثم الإرسال للمراجعة.
5. **الاعتماد** على الخادم فقط، من `sharia_approver` لغير ما كتبه (docs/ISNAD.md).

كل سجل مستورد:
- مسودة باسم المستخدم؛
- الإسناد منقول (`transmitted`)، ونصه كما في الملف حرفًا بحرف؛
- له سطر `import` في `scholarly_revisions` باسم الملف (`label`)؛
- يُزامَن كبقية التغييرات.

## الضوابط

- **العزو إلزامي:**
  - المصدر (`source`) لكل إسناد ومدار وعلاقة وقول ناقد ورابط شيخ وتلميذ.
  - المصدر لكل ترجمة (`bioCitation`).
  - بلا جزء أو صفحة أو رقم تنبيه، لأن الموضع لا يمكن التحقق منه.
- **لا ربط بالاسم:**
  - الحلقة تُربط براوٍ فقط بمرجع صريح (`narrator`).
  - راويان بالاسم نفسه يبقيان منفصلين، مع تنبيه للمراجع.
  - الدمج بعد ذلك قرار تحريري بمصدر (`mergeNarrator`).
- **المدار** راوٍ مربوط في طرق الحديث نفسه في الملف، وإلا فهو خطأ.
- **أقوال النقاد** تُنقل بنصها وموضعها، ولا يُستخرج منها حكم آلي.
- **لا بيانات مخترعة.** الملف مسؤولية من يعده؛ التطبيق لا يُنشئ محتوى ولا يكمله.

## الصيغة (الإصدار 1)

ملف JSON واحد. الأقسام كلها اختيارية، ما عدا `format` و`version`.

- `ref` مفتاح داخلي فريد في قسمه، يربط السجلات داخل الملف.
- للإشارة إلى سجل موجود على الجهاز: `"id:<uuid>"`.

```json
{
  "format": "athar.isnad.import",
  "version": 1,
  "label": "اسم الملف أو وصفه",
  "sources": [
    {"ref": "s1", "title": "…", "author": "…", "edition": "…", "publisher": "…"}
  ],
  "narrators": [
    {"ref": "n1", "name": "…", "kunya": "…", "nisba": "…", "tabaqa": 1, "deathAh": 1,
     "bio": "…", "bioCitation": {"source": "s1", "volume": "…", "page": "…"}}
  ],
  "hadiths": [
    {"ref": "h1", "title": "…", "matn": "…"}
  ],
  "isnads": [
    {"ref": "i1", "hadith": "h1",
     "citation": {"source": "s1", "volume": "…", "page": "…", "number": "…"},
     "rawText": "نص الإسناد كما في المصدر",
     "matnText": "لفظ هذا الطريق إن اختلف",
     "chain": [{"name": "الاسم كما كُتب", "form": "حدثنا", "narrator": "n1"}]}
  ],
  "madars": [
    {"hadith": "h1", "narrator": "n1", "rationale": "…", "criticQuote": "…",
     "citation": {"source": "s1", "page": "…"}}
  ],
  "relations": [
    {"hadith": "h1", "related": "h2", "kind": "mutabaa", "note": "…",
     "citation": {"source": "s1", "page": "…"}}
  ],
  "criticStatements": [
    {"narrator": "n1", "critic": "…", "statement": "نص القول",
     "citation": {"source": "s1", "page": "…"}}
  ],
  "narratorLinks": [
    {"shaykh": "n2", "student": "n1", "note": "…",
     "citation": {"source": "s1", "page": "…"}}
  ],
  "ayahHadithLinks": [
    {"ayah": "2:255", "hadith": "h1", "note": "…",
     "citation": {"source": "s1", "volume": "…", "page": "…"}}
  ],
  "fiqhIssues": [
    {"ref": "f1", "title": "…", "chapter": "taharah", "description": "…",
     "topic": "…", "classification": "…", "keywords": "…"}
  ],
  "fiqhPositions": [
    {"ref": "p1", "issue": "f1", "school": "hanafi", "scholar": "…",
     "position": "…", "quotedText": "…", "internalNote": "…",
     "citation": {"source": "s1", "volume": "…", "page": "…"}}
  ],
  "fiqhEvidences": [
    {"issue": "f1", "position": "p1", "kind": "hadith", "hadith": "h1",
     "text": "…", "istidlal": "…", "notes": "…",
     "citation": {"source": "s1", "page": "…"},
     "takhrij": {"source": "s1", "volume": "…", "page": "…"}}
  ]
}
```

«…» مواضع تُملأ من المصدر.

**ترتيب السلسلة:**
- أولها شيخ المصنف، وآخرها أقرب الرواة إلى النبي ﷺ.
- الإشارة إلى النبي ﷺ ليست حلقة.

**أقوال النقاد:** `criticStatements` في راوٍ (`narrator`) أو في طريق (`isnad`)، لا كليهما.

**ربط الآية بالحديث:** `ayahHadithLinks` ربط نص عليه مصدر (تفسير أو تخريج)، بمصدره إلزاميًا.
- `ayah` بصيغة `سورة:آية` دون أصفار في أولها، وموضع موجود في المصحف: السورة من 1 إلى 114، والآية ضمن عدد آيات سورتها في بيانات Tanzil المضمّنة.
- `hadith` مرجع في الملف أو `id:` لحديث موجود.
- لا يُستنتج الربط من تشابه الألفاظ.

**موسوعة المسائل الفقهية** (docs/FIQH_ENCYCLOPEDIA.md):
- `fiqhIssues`: `title` و`chapter` إلزاميان. `chapter` مفتاح باب مثل `taharah`.
- `fiqhPositions`:
  - `school` مفتاح لاتيني صغير (`hanafi` و`maliki` و`shafii` و`hanbali` أو غيرها)، أو `scholar`، أو كلاهما؛
  - `quotedText` هو النص المنقول حرفيًا؛
  - `citation` إلزامي.
- `fiqhEvidences`:
  - `kind` واحد من `quran` و`hadith` و`ijma` و`qiyas` و`other`؛
  - `quran` يلزمه `ayah` صحيح، و`hadith` يلزمه `hadith`؛
  - `position` اختياري (دليل للمسألة عامة)؛
  - `citation` إلزامي، و`takhrij` اختياري بمصدره.
- لا حكم ولا ترجيح في الملف. التحليل والترجيح يكتبهما محرر في التطبيق.

**الحدود:**
- `tabaqa`: من 1 إلى 20.
- `deathAh`: من 1 إلى 1500.
- `kind`: `mutabaa` أو `shahid`.
