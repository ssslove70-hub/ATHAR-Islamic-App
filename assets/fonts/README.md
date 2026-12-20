# الخطوط المضمّنة

| الخط | الاستخدام | المصدر | الترخيص |
|---|---|---|---|
| Noto Sans Arabic (400/500/700) | نصوص الواجهة | `google/fonts` → `ofl/notosansarabic/NotoSansArabic[wdth,wght].ttf` | SIL OFL 1.1 — `OFL-NotoSansArabic.txt` |
| Noto Naskh Arabic (400/500/700) | العناوين والتاريخ الهجري | `google/fonts` → `ofl/notonaskharabic/NotoNaskhArabic[wght].ttf` | SIL OFL 1.1 — `OFL-NotoNaskhArabic.txt` |
| Amiri 1.002 (400/700) | الأحاديث والنصوص العلمية (لا يُستخدم للمصحف) | `google/fonts` → `ofl/amiri/Amiri-Regular.ttf` و`Amiri-Bold.ttf` (ملفات ثابتة كما هي، دون تعديل) | SIL OFL 1.1 — `OFL-Amiri.txt` |

- الملفات الثابتة (static) مشتقة من الخطوط المتغيرة الرسمية بأداة `fontTools varLib.instancer` (wght=400/500/700، wdth=100)، لأن Flutter لا يربط `FontWeight` بمحور الوزن في الخطوط المتغيرة تلقائيًا.
- الترخيص لا يحدد «اسم خط محجوز» (Reserved Font Name)، فيبقى الاسم الأصلي مسموحًا.
- تُضمَّن داخل التطبيق ولا تُحمَّل من الإنترنت، وتُعرض تراخيصها في «عن التطبيق ← التراخيص».
- تاريخ التنزيل: 2026-12-19 (Noto وAmiri).
- Amiri: Copyright 2010-2022 The Amiri Project Authors (https://github.com/aliftype/amiri). لا يوجد له وزن 500. بصمة SHA-256:
  - `Amiri-Regular.ttf`: `ab391c4147d054c48976e98322ad0eefe1427aa0e0502a12a4c75d80a70cfcd7`
  - `Amiri-Bold.ttf`: `cfccb794268e7d573d857e6d6a67f89cf8a053e8ffd85dfa0c8ec1bb36fc4827`
- لا يوجد خط قرآني هنا بعد. الخط العثماني المتخصص يُضاف في المرحلة 4 بعد اعتماد ترخيصه (`docs/FONTS-POLICY.md`).
