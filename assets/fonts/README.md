# الخطوط المضمّنة

| الخط | الاستخدام | المصدر | الترخيص |
|---|---|---|---|
| Noto Sans Arabic (400/500/700) | نصوص الواجهة | `google/fonts` → `ofl/notosansarabic/NotoSansArabic[wdth,wght].ttf` | SIL OFL 1.1 — `OFL-NotoSansArabic.txt` |
| Noto Naskh Arabic (400/500/700) | العناوين والتاريخ الهجري | `google/fonts` → `ofl/notonaskharabic/NotoNaskhArabic[wght].ttf` | SIL OFL 1.1 — `OFL-NotoNaskhArabic.txt` |

- الملفات الثابتة (static) مشتقة من الخطوط المتغيرة الرسمية بأداة `fontTools varLib.instancer` (wght=400/500/700، wdth=100)، لأن Flutter لا يربط `FontWeight` بمحور الوزن في الخطوط المتغيرة تلقائيًا.
- الترخيص لا يحدد «اسم خط محجوز» (Reserved Font Name)، فيبقى الاسم الأصلي مسموحًا.
- تُضمَّن داخل التطبيق ولا تُحمَّل من الإنترنت، وتُعرض تراخيصها في «عن التطبيق ← التراخيص».
- تاريخ التنزيل: 2026-12-19.
