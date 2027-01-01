# المعمارية التقنية — ATHAR | أَثَر

## 1. نظرة عامة

```
┌──────────────────────────── Flutter App (Android أولًا) ───────────────────────────┐
│  presentation : Widgets + Riverpod (Notifier/AsyncNotifier) + GoRouter              │
│  domain       : Entities + UseCases + Repository interfaces  (Dart نقي، بلا Flutter) │
│  data         : Repository impl → LocalDataSource (Drift/SQLite)                    │
│                                 → RemoteDataSource (Supabase SDK / HTTP)            │
└──────────────┬──────────────────────────────────────────────┬──────────────────────┘
               │ offline-first                                  │ TLS + JWT
        SQLite محلي (مصدر الحقيقة)                     Supabase (الخادم)
        + أصول مضمّنة (القرآن، الأذكار)                  ├─ Auth (Email/OAuth)
        + حزم مُنزّلة (تفسير/تلاوات/كتب)                 ├─ Postgres + RLS + pgvector
                                                       ├─ Storage (صوتيات، حزم محتوى)
                                                       └─ Edge Functions (Deno/TS):
                                                            ai-gateway  → AiProvider (Claude الآن)
                                                            rag-search  → بحث دلالي + لفظي
                                                            sync        → push/pull
                                                            report      → بلاغات
  Admin Dashboard (Flutter Web) ───────────────► نفس Supabase بأدوار منفصلة
  FCM (اختياري) للإشعارات البعيدة؛ الأذان والتذكيرات محلية.
```

## 2. الطبقات وقواعد التبعية
- `presentation → domain ← data`. الطبقة `domain` لا تعرف Flutter ولا Supabase ولا Drift.
- كل ميزة في `lib/features/<feature>/` تحتوي `data/ domain/ presentation/` وتعرّض مزوداتها (Providers) فقط.
- المكونات المشتركة في `lib/core/` (الثيم، التوجيه، الترجمة، الأخطاء، الأدوات، الويدجتات العامة).
- حقن التبعيات عبر Riverpod providers؛ في الاختبارات تُستبدل بـ `overrides`.

## 3. هيكل المجلدات
```
lib/
  main.dart                  نقطة الدخول (تهيئة المناطق الزمنية ثم ProviderScope)
  app.dart                   MaterialApp.router + الثيم + الترجمة
  core/
    theme/                   app_colors.dart, app_theme.dart
    router/                  app_router.dart, app_routes.dart, app_shell.dart (StatefulShellRoute + FadingBranchContainer)
    widgets/                 ويدجتات عامة (UnderDevelopmentView ...)
  features/
    home/ clock/ quran/ memorization/ sciences/ assistant/ settings/ ...
      data/ domain/ presentation/
  l10n/                      app_ar.arb, app_en.arb (+ الملفات المولدة)
supabase/
  migrations/                ملفات SQL (المرحلة 3)
  functions/ai-gateway/      بوابة الذكاء الاصطناعي (المرحلة 8)
test/                        unit + widget
integration_test/            (المرحلة 11)
docs/
```

## 4. التقنيات المعتمدة
تحقّق من pub.dev بتاريخ 2026-12-19. تُثبَّت الإصدارات في `pubspec.yaml` وتُراجع كل مرحلة.

| الغرض | الحزمة | الإصدار الأحدث المتحقق | المرحلة |
|---|---|---|---|
| الحالة | `flutter_riverpod` | 3.5.0 | 1 |
| التنقل | `go_router` | 18.2.1 | 1 |
| التنسيق والترجمة | `intl`, `flutter_localizations` | 0.20.x / SDK | 1 |
| التقويم الهجري (أم القرى) | `hijri` | 3.0.1 | 1 |
| المناطق الزمنية | `timezone` | 0.11.2 | 1 |
| SQLite | `drift` و`sqlite3` و`path_provider` و`path` (للتطوير: `drift_dev` و`build_runner`) | 2.36.0 / 3.9.4 / 2.1.7 / 1.9.1 (2.36.0 / 2.17.2) | 3، ودخلت فرع الصلاة مع P4 من `35c16ee` كما هي |
| الخادم | `supabase_flutter` | 2.18.5 | 3 |
| التخزين الآمن | `flutter_secure_storage` | 11.2.0 | 3 |
| الاتصال | `connectivity_plus` | 7.3.2 | 3 |
| الصوت | `just_audio` | 0.10.6 | 4 |
| التسجيل | `record` | 7.2.0 | 5 |
| الموقع | `geolocator` | 14.2.0 | 9 |
| البوصلة | `flutter_compass` | 0.8.1 | 9 |
| الإشعارات | `flutter_local_notifications` | 23.2.0 | 9 |
| مواقيت الصلاة | تنفيذ داخلي منقول من adhan-js (MIT) | — | 9 |

**ملاحظة فنية:** حزمة `adhan` على pub.dev (آخر إصدار 2.0.0+1) تقيّد `sdk: <3.0.0`، فلا تعمل مع Dart 3.

**القرار (2026-12-26):** نُقلت الخوارزمية إلى Dart داخل التطبيق من adhan-js، مع اختبارات مقابل جداول مرجعية.
- الملفات: `lib/features/prayer/domain/` (`solar_position.dart`، `calculation_method.dart`، `madhab.dart`، `high_latitude_rule.dart`، `prayer_times.dart`، `prayer_calculator.dart`).
- دوال خالصة: لا شبكة ولا تخزين ولا ساعة الجهاز. الأوقات لحظات UTC، وتحوَّل إلى الوقت المحلي في طبقة العرض عبر `TimeZoneService.inZone`، فيُراعى التوقيت الصيفي.
- يوم الحساب مدني، والظهر المحلي يُقدَّر بخط الطول، فلا تعتمد النتيجة على منطقة الجهاز.
- لم تُنقل معالجة الدائرة القطبية ولا ارتفاع الراصد عن الأفق: حيث لا تُحسب الأوقات يرجع الحساب `null`، ولا تُعرض أوقات تقريبية.
- رخصة MIT: نصها في `assets/licenses/MIT-adhan-js.txt`، ويظهر في صفحة التراخيص داخل التطبيق (`lib/core/code_licenses.dart`).

**إعدادات المواقيت وعرضها (P2 وP3):**
- `PrayerSettings` و`PrayerLocation` في `lib/features/prayer/domain/`، وحقل `prayer` في `AppSettings`. يغيّرها `SettingsController` فقط، ويرفض القيم غير الصالحة بـ `ArgumentError` فلا تُخزَّن.
- منطقة الموقع الزمنية جزء من `PrayerLocation`، مستقلة عن منطقة الساعة `AppSettings.timeZoneId`: يوم الصلاة المحلي وعرض الأوقات من منطقة الموقع، فلا يتغيران بتغيير منطقة الساعة.
- `prayerViewProvider` (`lib/features/prayer/presentation/prayer_providers.dart`) يُرجع حالة مغلقة `PrayerView`: `PrayerNotConfigured` (لا أوقات)، أو `PrayerUnavailable` (رجع الحساب `null`)، أو `PrayerReady`. الواجهات تفرّع على الحالة بـ `switch`، فلا تُعرض أوقات بغير `PrayerReady`.
- أوقات اليوم تُحسب مرة لكل (إعدادات، تاريخ محلي) عبر `prayerTimesForDateProvider`، والنبضة كل ثانية تعيد حساب المتبقي فقط.
- الحفظ الدائم في P4 أدناه.

**حفظ إعدادات الصلاة (P4):**
- أساس القاعدة من Commit `35c16ee` في فرع المسبحة، كما هو: `lib/core/database/` (`AtharDatabase` بـ schemaVersion 1، رُفع إلى 2 في المرحلة 3 بإضافة جداول فقط، والجداول `tasbeeh_sessions` و`tasbeeh_day_counts` و`user_settings`)، و`openAtharConnection()` بملف `athar.sqlite` في مجلد دعم التطبيق. جداول المسبحة فارغة وغير مستخدمة في هذا الفرع.
- لا تغيير في المخطط: الإعدادات صفوف نصية في `user_settings` بمفاتيح `prayer.*`، وصيغتها مرقّمة (`prayer.format = 1`). التفاصيل في `docs/DATABASE.md`.
- `lib/features/prayer/data/prayer_settings_codec.dart`: دالتان خالصتان. `encodePrayerSettings` تكتب القيم غير الافتراضية فقط، والإحداثيات بأربع منازل عشرية. `decodePrayerSettings` متسامحة: المفتاح المجهول يُتجاهل، والقيمة غير الصالحة تُسقط حقلها وحده وتُسجَّل في `PrayerRestoreIssue`، والموقع كله أو لا شيء.
- `lib/features/prayer/data/prayer_settings_store.dart`: `load()` و`save()` و`clear()`. الحفظ معاملة واحدة تحذف `prayer.%` ثم تُدرج الحالة الكاملة، ولا يمس مفاتيح غيرها.
- `lib/features/prayer/presentation/prayer_persistence.dart`:
  - `loadPrayerSettingsSafely`: قراءة قبل `runApp` بمهلة 3 ثوانٍ. عند الخطأ أو انتهاء المهلة: إعدادات فارغة مع `readFailed`، ولا يُكتب فوق المحفوظ إلا بتغيير صريح من المستخدم.
  - `PrayerPersistence`: حالة الحفظ (`memoryOnly` بلا مخزن، و`notLoaded` بعد فشل القراءة حتى أول حفظ ناجح، و`saved`، و`saving`، و`failed`). الكتابات متسلسلة والأخيرة تفوز، ومعها `retry()` و`flush()` و`dismissIssues()`.
- `lib/features/prayer/presentation/prayer_save_status.dart`: سطر حالة الحفظ مع زر «إعادة المحاولة»، ولافتة لمرة واحدة بما أُسقط عند الاستعادة.
- `SettingsController.build()` يبدأ من `initialPrayerLoadProvider`، وكل تغيير في إعدادات الصلاة يطلب الحفظ. `lib/main.dart` يفتح القاعدة ويقرأ ويمرر القيم عبر `ProviderScope.overrides`.
- الإعدادات العامة (اللغة، المظهر، منطقة الساعة...) ما زالت في الذاكرة، خارج نطاق P4.

**القبلة (P5):**
- `lib/features/qibla/domain/qibla_calculator.dart`: دوال خالصة بلا Flutter.
  - إحداثيات الكعبة 21.4225241، 39.8261818 (كما في adhan-js، MIT).
  - الزاوية بصيغة الدائرة العظمى على كرة، من الشمال الحقيقي مع عقارب الساعة في [0, 360). المسافة بصيغة haversine بنصف القطر المتوسط 6371.0088 كم (GRS80).
  - `QiblaGeometry.of` يجمعهما مع `isAtKaaba` (أقل من 1 كم)، و`isNearAntipode` (ضمن 1 كم من النقطة المقابلة)، و`isDirectionSensitive` (أبعد من 19,000 كم)، والاتجاه بثماني جهات.
  - الإحداثيات غير الصالحة ترمي `ArgumentError`.
- `lib/features/qibla/presentation/qibla_providers.dart`: `qiblaViewProvider` يقرأ موقع الصلاة فقط، ويُرجع حالة مغلقة: `QiblaNoLocation`، أو `QiblaAtKaaba`، أو `QiblaNearAntipode`، أو `QiblaReady`. لا موقع خاص بالقبلة.
- `CompassDial` قرص ثابت (الشمال للأعلى) لا يقرأ أي مستشعر. الوسيط الاختياري `qiblaBearing` يرسم خط الاتجاه، ويُرسم في `QiblaReady` فقط. شاشة البوصلة `/compass` معاينة كما كانت.
- التقريب الكروي مقيس بمرجع جيوديسي: أكبر فرق عن GeographicLib (إهليلج WGS84) في 22 مدينة 0.18° في الزاوية و0.47% في المسافة. التفاصيل في `test/fixtures/qibla/README.md`.

### موسوعة المسائل الفقهية (`lib/features/fiqh/`)
- تعيد استعمال طبقة الأسانيد بدل تكرارها:
  - `FiqhRepository` يرث `IsnadRepository`، وهو جزء من مكتبته (`part`)، فيستعمل قاعدة الرؤية وسجل المراجعات والعزو وانتقالات المراجعة والحذف المنطقي نفسها.
  - المحررات جزء من `isnad_editors.dart`.
- لا طبقة مزامنة جديدة: الكيانات في `SyncEntity.scholarly`.
- الموصل `FiqhConnector` في محرك المكتبة الموحد.
- التفاصيل في docs/FIQH_ENCYCLOPEDIA.md.

### قائمة المراجعة (`lib/features/review/`)
- `ReviewGateway` يقرأ أدوار المستخدم (`user_roles`) وما في المراجعة من كتابة غيره في كل الجداول العلمية، ويرسل القرار تعديلًا لعمود `status` وحده.
- الخادم هو الحكم: `guard_scholarly()` وRLS يقرران ويسجلان. لا تكتب الطبقة أي حالة على الجهاز؛ المعتمد يصل بالمزامنة التي تعمل بعد كل قرار.
- الحقول تُعرض كما خزّنها كاتبها، بأسماء أعمدتها، دون تلخيص.
- القراءة مرقّمة بـ `range()`: 100 سجل في الصفحة بترتيب ثابت (`updated_at` ثم `id`)، حتى أول صفحة غير مكتملة (`fetchAllPages`).
- تبويب «سجل القرارات» يقرأ `scholarly_revisions` (الأحدث أولًا) صفحة بعد صفحة، للاطلاع فقط؛ RLS تعرضه للمراجع والمعتمد.
- المدخل في شاشة الحساب، ولا يظهر إلا لمن له `sharia_reviewer` أو `sharia_approver`. المسار `/account/review`.

## 5. التنقل
الملفات في `lib/core/router/`: المسارات في `app_router.dart`، وثوابتها في `app_routes.dart`، والإطار في `app_shell.dart`.

- **نقطة البداية `/splash`** (`initialLocation`): تعرض `SplashScreen` الشعار والاسم والعبارة، ثم تنتقل إلى `/home` بـ `go`، فلا تبقى في سجل الرجوع.
- **`StatefulShellRoute` بخمسة فروع:**
  - الرئيسية `/home`.
  - القرآن `/quran`.
  - التحفيظ `/memorization`، ومعها `tool/:id`.
  - العلوم `/sciences`، ومعها `section/:id`، والمكتبة `library`، وشجرة الأسانيد `isnad`، وموسوعة المسائل الفقهية `fiqh` (المسألة `issue/:id` ومقارنتها `compare` ومحرراتها).
  - رفيق أثر `/assistant`.
- **عرض الفروع:** يعرضها `FadingBranchContainer`، وهو يحفظ حالة كل فرع ويبدّل بينها بتلاشٍ 250ms (يُلغى مع «تقليل الحركة»).
- **`AppShell`:**
  - على الهاتف (أقل من 600dp): شريط سفلي.
  - على اللوحي (600dp فأكثر): `NavigationRail`، يتسع بالتسميات عند 1200dp، وفيه زر «المزيد».
  - على الهاتف تُفتح «المزيد» من زر في رأس الرئيسية.
- **مسارات الجذر فوق الإطار:**
  - `/more`، `/prayer`، `/adhkar` ومعها `/:id`، `/qibla`، `/compass`، `/calendar`.
  - `/my-library`، `/journeys`، `/settings`، `/about`، `/privacy`.
  - تُفتح بانتقال تلاشٍ وانزلاق خفيف، يُلغى مع «تقليل الحركة».

## 6. مزود الذكاء الاصطناعي القابل للاستبدال
- التطبيق يتعامل مع `AssistantRepository` فقط، الذي يستدعي Edge Function `ai-gateway` بعقد JSON ثابت (انظر `AI-GUARDRAILS.md`).
- داخل الخادم واجهة `AiProvider { complete(request): Promise<StructuredAnswer> }` مع تنفيذ `ClaudeProvider` افتراضيًا. التبديل بمتغير بيئة `AI_PROVIDER` دون إعادة بناء التطبيق.
- المفاتيح في أسرار Supabase (`supabase secrets set`) فقط؛ لا تظهر في التطبيق ولا في المستودع.

## 7. العمل دون إنترنت
| الميزة | آلية العمل دون إنترنت |
|---|---|
| المصحف | نص Tanzil مضمّن في الأصول ويُتحقق من SHA-256 عند التحميل (`features/quran/data/tanzil_quran.dart`). يُقرأ الآن في الذاكرة لعرض الفهرس، ويُنقل إلى SQLite (`ayahs` وFTS5) مع البحث بعد توفر Drift |
| الأذكار | حزمة معتمدة مضمّنة |
| التفسير/الكتب/التلاوات | حزم قابلة للتنزيل مع manifest + checksum |
| الملاحظات/المفضلة/خطط الحفظ | SQLite محلي + `sync_outbox` |
| الساعة والتاريخ | ساعة الجهاز + `timezone` + `hijri` محليًا |
| القبلة | حساب رياضي على الجهاز من موقع الصلاة المحفوظ |
| المواقيت | حساب فلكي محلي من الإعدادات المحفوظة |
| اختبارات الحفظ المحلية | منطق محلي بالكامل |
| رفيق أثر والمزامنة | تتطلب الإنترنت؛ تظهر رسالة واضحة دون اتصال |

## 8. المزامنة
- كل سجل مستخدم يحمل `id (UUID)`, `owner_id`, `updated_at`, `deleted_at`, `version`.
- التغييرات المحلية تُكتب في `sync_outbox` في معاملة التغيير نفسها (`UserDataRepository.recordChange`)، فلا تغيير بلا سجل ولا سجل بلا تغيير.
- الدفع (`core/sync/outbox_processor.dart`) خلف واجهة `SyncTransport`:
  - بالترتيب، ويُحذف السجل بعد النجاح فقط.
  - دون شبكة (`SyncOffline`) يتوقف دون احتساب محاولة.
  - الخطأ المؤقت يُعاد بمهلة 30ث ثم تتضاعف حتى ساعة، والرفض (`SyncRejected`) بساعة.
  - فشل تغيير لصف يؤجل تغييراته اللاحقة.
- حل التعارض (`core/sync/conflict_resolver.dart`): الإصدار الأعلى، ثم `updated_at` الأحدث، ثم الخادم عند التساوي التام. الملاحظة المعدّلة محليًا وعلى الخادم بنصين مختلفين تُحفظ نسختين (`conflict_of`).
- تطبيق الوارد (`core/sync/remote_applier.dart`) يرفض سجل مستخدم آخر.
- لا تنفيذ نقل فعلي بعد: المحوّل يأتي مع مشروع Supabase (المرحلة 3، الدفعة 3)، والمزامنة الكاملة في المرحلة 10.
- السحب بـ `updated_at > last_pulled_at` لكل جدول.

## 9. الأمان
- RLS على كل جدول بيانات مستخدم (`user_id = auth.uid()`).
- فصل الأدوار: `tech_admin` (إدارة تقنية) منفصل تمامًا عن `sharia_reviewer`/`sharia_approver` (اعتماد شرعي). يفرض ذلك مشغّل في PostgreSQL لا تتجاوزه صلاحية الخادم: لا يجتمع الدوران لمستخدم واحد، ولا يمنح أحد نفسه دورًا، ولا تُمنح الأدوار المميزة من التطبيق.
- الاعتماد الشرعي يُفرض في قاعدة البيانات لا في التطبيق: المحتوى لا يصير معتمدًا إلا بقرار مسجل من `sharia_approver` لمراجعته الحالية، ولا يُعدَّل وهو معتمد، وسجل القرارات إلحاقي (`docs/DATABASE.md` §4.1).
- حدود معدل على `ai-gateway`، وتسجيل في `audit_log` لكل تعديل محتوى.
- تخزين الرموز في `flutter_secure_storage`.
- القاعدة المحلية غير مشفّرة حاليًا (SQLCipher يحتاج حزمة جديدة بموافقة المالك)، والملاحظات لا تغادر الجهاز قبل تفعيل حساب.

## 10. القرارات المعمارية (ADR مختصرة)
| # | القرار | السبب |
|---|---|---|
| 1 | Flutter + Riverpod + GoRouter | طلب المالك، نضج المكتبات، اختبار سهل |
| 2 | Drift فوق SQLite | استعلامات مُنمّطة، migrations، دعم FTS5 للبحث |
| 3 | Supabase | Postgres + RLS + pgvector + Auth + Edge Functions في خدمة واحدة |
| 4 | Claude مزودًا أول خلف بوابة | قرار المالك؛ البوابة تمنع ربط التطبيق بمزود |
| 5 | Tanzil Uthmani | نص موثق، ترخيص يسمح بالتضمين مع منع التعديل |
| 6 | الهوية خلف `AuthGateway` مستقلة عن المزود، والضيف المحلي (`LocalGuestAuth`) معرّف UUID ثابت في `user_settings` | التطبيق يعمل كاملًا دون حساب؛ مزود المصادقة يُضاف لاحقًا دون تغيير المستودعات |
| 7 | عزل المستخدمين بـ `owner_id` في كل صف وكل استعلام محلي، وRLS سحابيًا | جهاز واحد قد يحمل بيانات ضيف وحساب؛ لا يرى أحدهما الآخر. نقل بيانات الضيف (`claimGuestData`) معاملة واحدة لا تحذف شيئًا فعليًا |
| 8 | `sync_outbox` موحّد يُكتب في معاملة التغيير | لا يضيع تغيير عند انقطاع، والمزامنة قابلة للاختبار دون خادم |

## 11. ملاحظات توافق (Flutter 3.50 / Dart 3.14)
- منذ Flutter 3.47 نُقلت Material وCupertino إلى حزمتين مستقلتين: `material_ui` و`cupertino_ui`، وأصبح `package:flutter/material.dart` مهملًا.
- `go_router` 18 يعتمد على `material_ui` (يتعرّف على `MaterialApp` منها لاختيار `MaterialPage`)، لذلك يستورد التطبيق كله `package:material_ui/material_ui.dart` ولا يخلط بينهما.
- `GlobalMaterialLocalizations` من `material_ui`، و`GlobalCupertinoLocalizations` من `cupertino_ui`، و`GlobalWidgetsLocalizations` من `flutter_localizations`.
- بيانات المناطق الزمنية من `timezone/data/latest_all.dart` (تشمل الأسماء المرتبطة مثل `Asia/Kuwait` و`UTC`).
- كل حزمة جديدة: يُتحقق من قيود `environment.sdk/flutter` في pub.dev ومن خلوّها من تعارض مع `material_ui` قبل إضافتها.

## 12. قابلية تخصيص الساعة والتقويم
- `HijriConverter` واجهة نطاق؛ التقاويم تُسجَّل في `hijriConvertersProvider` ويُختار منها بـ `AppSettings.hijriCalendarId`.
- خيارات العرض الحالية: 12/24 ساعة، إظهار الثواني، المنطقة الزمنية، تعديل الهجري ±1، اللغة. الساعة التناظرية والتقويم الشهري في المرحلة 9.
