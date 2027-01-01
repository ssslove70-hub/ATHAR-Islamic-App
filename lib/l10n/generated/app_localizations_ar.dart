// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Arabic (`ar`).
class AppLocalizationsAr extends AppLocalizations {
  AppLocalizationsAr([String locale = 'ar']) : super(locale);

  @override
  String get appTitle => 'أَثَر';

  @override
  String get appTagline => 'رفيقك في القرآن والعلم والعبادة';

  @override
  String get navHome => 'الرئيسية';

  @override
  String get navQuran => 'القرآن';

  @override
  String get navMemorization => 'التحفيظ';

  @override
  String get navSciences => 'العلوم';

  @override
  String get navAssistant => 'رفيق أثر';

  @override
  String get navAssistantShort => 'رفيق أثر';

  @override
  String get greeting => 'السلام عليكم';

  @override
  String get clockTitle => 'الساعة';

  @override
  String get gregorianDate => 'التاريخ الميلادي';

  @override
  String get hijriDate => 'التاريخ الهجري';

  @override
  String get hijriSuffix => 'هـ';

  @override
  String get gregorianSuffix => 'م';

  @override
  String get calendarUsed => 'التقويم المستخدم: أم القرى';

  @override
  String hijriAdjustment(String days) {
    return 'تعديل التاريخ الهجري: $days يوم';
  }

  @override
  String get hijriDisclaimer =>
      'التاريخ الهجري محسوب وفق تقويم أم القرى، وقد يختلف عن الإعلان الرسمي لدخول الشهر في بلدك بسبب اختلاف الرؤية الشرعية.';

  @override
  String get hijriOutOfRange =>
      'هذا التاريخ خارج نطاق بيانات تقويم أم القرى المتاحة.';

  @override
  String get timeZone => 'المنطقة الزمنية';

  @override
  String get settingsTitle => 'الإعدادات';

  @override
  String get appearance => 'المظهر';

  @override
  String get themeSystem => 'حسب النظام';

  @override
  String get themeLight => 'نهاري';

  @override
  String get themeDark => 'ليلي';

  @override
  String get language => 'اللغة';

  @override
  String get languageArabic => 'العربية';

  @override
  String get languageEnglish => 'English';

  @override
  String get clockAndCalendar => 'الساعة والتقويم';

  @override
  String get use24Hour => 'نظام 24 ساعة';

  @override
  String get showSeconds => 'إظهار الثواني';

  @override
  String get fontScale => 'حجم الخط';

  @override
  String get settingsNotPersisted =>
      'ملاحظة: الإعدادات لا تُحفظ بعد إغلاق التطبيق في هذه النسخة؛ سيُضاف الحفظ المحلي في المرحلة 3.';

  @override
  String get underDevelopmentTitle => 'قيد التطوير';

  @override
  String underDevelopmentBody(String phase) {
    return 'هذا القسم لم يُبنَ بعد، وهو مخطط له في المرحلة $phase من خارطة الطريق.';
  }

  @override
  String get plannedTitle => 'قريبًا في أثر';

  @override
  String plannedPhase(String phase) {
    return 'المرحلة $phase';
  }

  @override
  String get featurePrayerTimes => 'مواقيت الصلاة والصلاة القادمة';

  @override
  String get featureQibla => 'بوصلة القبلة';

  @override
  String get featureDailyAdhkar => 'أذكار اليوم';

  @override
  String get featureQuranWird => 'ورد القرآن';

  @override
  String get featureMemorizationProgress => 'متابعة الحفظ والمراجعة';

  @override
  String get featureAssistant => 'رفيق أثر — المساعد الذكي';

  @override
  String get openSettings => 'الإعدادات';

  @override
  String get goodMorning => 'صباح الخير';

  @override
  String get goodEvening => 'مساء الخير';

  @override
  String get notifications => 'الإشعارات';

  @override
  String get notificationsSoon => 'تُفعَّل الإشعارات والتنبيهات في المرحلة 9';

  @override
  String get accountSoon =>
      'الحساب الشخصي — يُفعَّل مع نظام الحسابات (المرحلة 3)';

  @override
  String get moreTitle => 'المزيد';

  @override
  String get moreSubtitle => 'كل خدمات أثر في مكان واحد';

  @override
  String get moreWorship => 'العبادات';

  @override
  String get moreLearning => 'التعلم';

  @override
  String get morePersonal => 'الشخصي';

  @override
  String get comingSoon => 'قريبًا';

  @override
  String get openCalendar => 'فتح الساعة والتقويم';

  @override
  String get prayerCardTitle => 'مواقيت الصلاة';

  @override
  String get prayerNext => 'الصلاة القادمة';

  @override
  String get prayerCountdown => 'العد التنازلي';

  @override
  String get prayerNotActive =>
      'لم تُعدّ مواقيت الصلاة بعد، فلا تُعرض أي أوقات.';

  @override
  String get prayerFajr => 'الفجر';

  @override
  String get prayerSunrise => 'الشروق';

  @override
  String get prayerDhuhr => 'الظهر';

  @override
  String get prayerAsr => 'العصر';

  @override
  String get prayerMaghrib => 'المغرب';

  @override
  String get prayerIsha => 'العشاء';

  @override
  String get prayerTitle => 'مواقيت الصلاة';

  @override
  String get prayerTodayTitle => 'صلوات اليوم';

  @override
  String get prayerCalcMethod => 'طريقة الحساب';

  @override
  String get prayerAsrMethod => 'حساب العصر';

  @override
  String get prayerLocation => 'الموقع';

  @override
  String get notSetYet => 'لم يُحدَّد بعد';

  @override
  String get quickAccessTitle => 'الوصول السريع';

  @override
  String get qaMushaf => 'المصحف';

  @override
  String get qaHifz => 'التحفيظ';

  @override
  String get qaAdhkar => 'الأذكار';

  @override
  String get qaQibla => 'القبلة';

  @override
  String get qaPrayer => 'الصلاة';

  @override
  String get qaSciences => 'العلوم الشرعية';

  @override
  String get qaAssistant => 'رفيق أثر';

  @override
  String get journeyTitle => 'رحلتك مع أثر';

  @override
  String get journeySubtitle => 'برنامج شخصي هادئ يناسب وقتك، دون سباق أو ضغط';

  @override
  String get journeyQuran => 'رحلة القرآن';

  @override
  String get journeyKnowledge => 'رحلة العلم';

  @override
  String get journeyWorship => 'رحلة العبادة';

  @override
  String get journeyNotStarted => 'لم تبدأ بعد';

  @override
  String get journeyStartNote =>
      'تبدأ رحلتك عند تفعيل الحسابات والمتابعة (المرحلتان 3 و5). لا نعرض أي إنجاز قبل وجود بيانات حقيقية.';

  @override
  String get todayTitle => 'برنامج اليوم';

  @override
  String get todayEmptyTitle => 'لا يوجد برنامج بعد';

  @override
  String get todayEmptyBody =>
      'هنا سيظهر وردك القرآني ومهام الحفظ والأذكار من خططك عند بنائها.';

  @override
  String get quranSubtitle => 'المصحف الشريف بالرسم العثماني من مصدر موثق';

  @override
  String get quranSearchHint => 'ابحث في القرآن الكريم';

  @override
  String get quranStatusMessage =>
      'نص المصحف من Tanzil مضمّن ومحقق البصمة (114 سورة، 6236 آية). عرض الآيات ينتظر اعتماد خط عثماني متخصص، ثم التصفح والبحث في المرحلة 4.';

  @override
  String get quranTabSurahs => 'السور';

  @override
  String get quranTabJuz => 'الأجزاء';

  @override
  String get quranTabHizb => 'الأحزاب';

  @override
  String get quranTabBookmarks => 'العلامات';

  @override
  String get lastReadTitle => 'آخر موضع قراءة';

  @override
  String get lastReadEmpty => 'لم تبدأ القراءة بعد، وسيُحفظ موضعك تلقائيًا.';

  @override
  String get surahsEmptyTitle => 'قائمة السور';

  @override
  String get surahsEmptyBody =>
      'تُحمَّل أسماء السور وعدد آياتها وتصنيفها المكي والمدني من بيانات Tanzil الموثقة، ولا تُكتب يدويًا.';

  @override
  String juzLabel(int n) {
    return 'الجزء $n';
  }

  @override
  String hizbLabel(int n) {
    return 'الحزب $n';
  }

  @override
  String get indexPreviewNote =>
      'معاينة للفهرس؛ يُفعَّل الانتقال إلى المواضع مع تضمين النص.';

  @override
  String get bookmarksEmptyTitle => 'لا توجد علامات';

  @override
  String get bookmarksEmptyBody =>
      'احفظ الآيات التي تريد الرجوع إليها، وستظهر هنا.';

  @override
  String get mushafSpaceTitle => 'المصحف';

  @override
  String get mushafSpaceBody =>
      'عرض بالصفحات أو بالآيات، ووضع قراءة ليلي، وتلاوات بعد التنزيل.';

  @override
  String get tafsirSpaceTitle => 'التفسير ومعاني الآيات';

  @override
  String get tafsirSpaceBody =>
      'عند الضغط على أي آية تظهر بطاقة: التفسير، المفردات، التلاوة، أسباب النزول، الأحكام — من مصادر مرخّصة فقط.';

  @override
  String get hifzSubtitle => 'احفظ وراجع بخطة تناسبك، مع تسميع ومتابعة';

  @override
  String get hifzStatusMessage =>
      'أدوات التحفيظ والتسميع قيد البناء في المرحلة 5.';

  @override
  String get hifzProgressTitle => 'تقدم الحفظ';

  @override
  String get hifzProgressEmpty =>
      'لا توجد بيانات حفظ بعد. تظهر هنا مؤشرات حفظك ومراجعتك من جلساتك الفعلية فقط.';

  @override
  String get hifzMemorized => 'المحفوظ';

  @override
  String get hifzReviewed => 'المراجَع';

  @override
  String get hifzWeak => 'مواضع للتثبيت';

  @override
  String get hifzTeacherNote =>
      'التقييم الآلي للتلاوة مساعد فقط، وليس بديلًا عن المعلم المجاز.';

  @override
  String get hifzToolsTitle => 'أدوات التحفيظ';

  @override
  String get toolNew => 'حفظ جديد';

  @override
  String get toolNewDesc =>
      'اختر السورة والمقدار، وقسّم الآيات إلى مقاطع مع الاستماع والتكرار.';

  @override
  String get toolReview => 'مراجعة المحفوظ';

  @override
  String get toolReviewDesc => 'مراجعة منتظمة لما حفظته وفق جدول ذكي.';

  @override
  String get toolTest => 'اختبر حفظي';

  @override
  String get toolTestDesc =>
      'إكمال الآية أو المقطع، موضع عشوائي، الآية التالية، والمتشابهات.';

  @override
  String get toolLog => 'سجل الحفظ';

  @override
  String get toolLogDesc =>
      'سجل جلساتك وأخطائك لتعرف المواضع التي تحتاج تثبيتًا.';

  @override
  String get toolPlan => 'خطة الحفظ';

  @override
  String get toolPlanDesc => 'خطط يومية وأسبوعية وشهرية بحسب وقتك.';

  @override
  String get toolReviewPlan => 'خطة المراجعة';

  @override
  String get toolReviewPlanDesc =>
      'توزيع المراجعة على الأيام مع تذكير بالمواضع الضعيفة.';

  @override
  String get toolMutashabihat => 'المتشابهات';

  @override
  String get toolMutashabihatDesc => 'تمييز الآيات المتشابهة لفظًا واختبارها.';

  @override
  String get toolRecitation => 'التسميع الصوتي';

  @override
  String get toolRecitationDesc =>
      'سجّل تلاوتك بإذنك وقارنها بالنص مع بيان مستوى الثقة.';

  @override
  String get toolCircles => 'حلقات التحفيظ';

  @override
  String get toolCirclesDesc =>
      'المعلمون والطلاب، توزيع الحفظ، مواعيد التسميع، وتقارير الأداء.';

  @override
  String get sciencesSubtitle =>
      'مركز علمي يجمع العلوم الشرعية من مصادرها المعتمدة';

  @override
  String get sciencesNote =>
      'لن يُعرض أي حكم أو معلومة شرعية إلا موثقة ومعتمدة من مراجعين مختصين.';

  @override
  String get sciTopicsTitle => 'ما سيحتويه هذا القسم';

  @override
  String get sciContentNote =>
      'يُضاف المحتوى من مصادر مرخّصة بعد المراجعة الشرعية، مع ذكر الكتاب والمؤلف والجزء والصفحة.';

  @override
  String get sciQuran => 'القرآن وعلومه';

  @override
  String get sciQuranDesc => 'التفسير وعلوم القرآن وأسباب النزول والقراءات.';

  @override
  String get sciQuranTopics =>
      'التفسير · علوم القرآن · أسباب النزول · غريب القرآن · المتشابه اللفظي';

  @override
  String get sciHadith => 'الحديث وعلومه';

  @override
  String get sciHadithDesc =>
      'كتب السنة مع التخريج ودرجة الحديث كما نقلها المحققون.';

  @override
  String get sciHadithTopics =>
      'الصحيحان · السنن الأربعة · الموطأ · المسند · مصطلح الحديث · التخريج · الجرح والتعديل';

  @override
  String get sciFiqh => 'الفقه والأحكام';

  @override
  String get sciFiqhDesc =>
      'المسائل في المذاهب الأربعة بتحرير الخلاف وأدلته ومراجعه.';

  @override
  String get sciFiqhTopics =>
      'الطهارة · الصلاة · الزكاة · الصيام · الحج والعمرة · الأسرة · المعاملات · الأطعمة واللباس · الآداب';

  @override
  String get sciAqeedah => 'العقيدة';

  @override
  String get sciAqeedahDesc => 'أصول الإيمان من الكتب المعتمدة.';

  @override
  String get sciAqeedahTopics =>
      'أركان الإيمان · التوحيد · الأسماء والصفات · النبوات · اليوم الآخر';

  @override
  String get sciUsul => 'أصول الفقه';

  @override
  String get sciUsulDesc => 'قواعد الاستنباط والقواعد الفقهية والمقاصد.';

  @override
  String get sciUsulTopics =>
      'الأدلة الشرعية · دلالات الألفاظ · القواعد الفقهية · المقاصد الشرعية';

  @override
  String get sciSeerah => 'السيرة النبوية';

  @override
  String get sciSeerahDesc =>
      'السيرة والشمائل والتاريخ الإسلامي من مصادر موثقة.';

  @override
  String get sciSeerahTopics =>
      'السيرة · الشمائل · الغزوات · تاريخ الخلفاء · التاريخ الإسلامي';

  @override
  String get sciTajweed => 'التجويد';

  @override
  String get sciTajweedDesc =>
      'أكاديمية تعليمية بالأمثلة والتمارين والتدريب الصوتي.';

  @override
  String get sciTajweedTopics =>
      'النون الساكنة والتنوين · الميم الساكنة · المدود · مخارج الحروف · الصفات · التفخيم والترقيق · الوقف والابتداء';

  @override
  String get sciArabic => 'اللغة العربية';

  @override
  String get sciArabicDesc => 'النحو والصرف والبلاغة لفهم النصوص الشرعية.';

  @override
  String get sciArabicTopics => 'النحو · الصرف · البلاغة · غريب القرآن والحديث';

  @override
  String get sciLibrary => 'المكتبة العلمية';

  @override
  String get sciLibraryDesc => 'كتب مرخّصة مع البحث داخلها بالجزء والصفحة.';

  @override
  String get sciLibraryTopics =>
      'كتب العقيدة والتفسير والحديث والفقه والسيرة واللغة · البحث داخل الكتب · بيانات المؤلف والمحقق والطبعة';

  @override
  String get assistantTagline =>
      'مساعد علمي يجيب من المصادر المعتمدة، ويذكر الدليل والمرجع وحدود المعلومة.';

  @override
  String get assistantStatusTitle => 'قيد الإعداد';

  @override
  String get assistantStatusMessage =>
      'المساعد غير متصل بأي نموذج ذكاء اصطناعي حاليًا، ولن يجيب قبل اكتمال البحث في المصادر وضوابط التوثيق (المرحلة 8).';

  @override
  String get assistantSuggestedTitle => 'أمثلة لما ستتمكن من سؤاله';

  @override
  String get suggestTafsir => 'تفسير آية من التفاسير المعتمدة';

  @override
  String get suggestHadith => 'تخريج حديث ودرجته';

  @override
  String get suggestFiqh => 'مسألة فقهية في المذاهب الأربعة';

  @override
  String get suggestTajweed => 'حكم تجويدي مع أمثلته';

  @override
  String get suggestLanguage => 'معنى كلمة من غريب القرآن';

  @override
  String get assistantAnatomyTitle => 'كيف ستبدو كل إجابة';

  @override
  String get anatomyAnswer => 'الجواب';

  @override
  String get anatomyAnswerDesc => 'شرح واضح مميَّز عن النصوص الأصلية.';

  @override
  String get anatomyQuotes => 'النصوص المستند إليها';

  @override
  String get anatomyQuotesDesc =>
      'الآيات والأحاديث بنصها كما في قاعدة البيانات الموثقة.';

  @override
  String get anatomySources => 'المصادر والتوثيق';

  @override
  String get anatomySourcesDesc => 'اسم الكتاب والمؤلف والجزء والصفحة.';

  @override
  String get anatomyDisagreement => 'بيان الخلاف';

  @override
  String get anatomyDisagreementDesc => 'عرض الأقوال عند تعددها مع أدلتها.';

  @override
  String get anatomyConfidence => 'درجة الثقة وحدود المعلومة';

  @override
  String get anatomyConfidenceDesc => 'وتصريح واضح عند عدم كفاية المصادر.';

  @override
  String get anatomyReport => 'الإبلاغ عن خطأ';

  @override
  String get anatomyReportDesc => 'زر في كل إجابة يُحيلها إلى مراجعة المختصين.';

  @override
  String get assistantInputHint => 'سيتاح السؤال عند تفعيل المساعد';

  @override
  String get assistantSend => 'إرسال';

  @override
  String get assistantVoice => 'السؤال بالصوت — لاحقًا';

  @override
  String get assistantNotFatwa => 'إجابات المساعد للتعلم وليست فتوى.';

  @override
  String get adhkarTitle => 'مركز الأذكار';

  @override
  String get adhkarSubtitle => 'أذكار وأدعية مأثورة بمصادرها وتخريجها';

  @override
  String get adhkarNote =>
      'لا يُعرض أي ذكر إلا بنصه المضبوط ومصدره وتخريجه بعد المراجعة الشرعية (المرحلة 6).';

  @override
  String get adhkarMorning => 'أذكار الصباح';

  @override
  String get adhkarEvening => 'أذكار المساء';

  @override
  String get adhkarSleep => 'أذكار النوم';

  @override
  String get adhkarWaking => 'أذكار الاستيقاظ';

  @override
  String get adhkarPrayer => 'أذكار الصلاة';

  @override
  String get adhkarRuqyah => 'الرقية الشرعية';

  @override
  String get adhkarQuranicDuas => 'أدعية من القرآن';

  @override
  String get adhkarPropheticDuas => 'الأدعية النبوية';

  @override
  String get adhkarCategoryEmptyTitle => 'لم يُضف متن هذا القسم بعد';

  @override
  String get adhkarCategoryEmptyBody =>
      'تُضاف الأذكار من مصادرها الحديثية الموثقة بعد مراجعتها شرعيًا.';

  @override
  String get adhkarAnatomyTitle => 'ما سيعرضه كل ذكر';

  @override
  String get adhkarFields =>
      'النص مضبوطًا بالشكل · المصدر · التخريج · درجة الحديث · عدد التكرار عند ثبوته · شرح الكلمات · الفضل بدليله · عداد التكرار';

  @override
  String get calendarTitle => 'الساعة والتقويم';

  @override
  String get clockFace => 'شكل الساعة';

  @override
  String get clockFaceDigital => 'رقمية';

  @override
  String get clockFaceAnalog => 'تناظرية';

  @override
  String get hijriMonthView => 'الشهر الهجري';

  @override
  String get gregorianMonthView => 'الشهر الميلادي';

  @override
  String get dateSettings => 'إعدادات التاريخ والوقت';

  @override
  String get qiblaTitle => 'بوصلة القبلة';

  @override
  String get compassTitle => 'البوصلة';

  @override
  String get qiblaAngle => 'زاوية القبلة';

  @override
  String get qiblaDistance => 'المسافة إلى الكعبة';

  @override
  String get compassPreview => 'معاينة تصميم — غير مرتبطة بمستشعر الجهاز';

  @override
  String get compassNotActive =>
      'تُفعَّل البوصلة الحية ودقة المستشعر ومعالجة التشويش في المرحلة 9.';

  @override
  String get calibrationTitle => 'معايرة البوصلة';

  @override
  String get calibrationBody =>
      'عند التفعيل: أبعد الهاتف عن المعادن والمغناطيس، ثم حرّكه في الهواء على شكل الرقم 8 عدة مرات حتى تتحسن الدقة.';

  @override
  String get qiblaArrowLegend =>
      'يُظهر الخط الاتجاه المحسوب نسبةً إلى الشمال الحقيقي في أعلى القرص.';

  @override
  String get qiblaComputedTitle => 'اتجاه محسوب، لا بوصلة حية';

  @override
  String get qiblaComputedBody =>
      'يُحسب الاتجاه من الإحداثيات التي أدخلتها. القرص لا يقرأ أي مستشعر ولا يدور مع الهاتف، والشمال الحقيقي في أعلاه دائمًا.';

  @override
  String get qiblaNoLocationTitle => 'لم يُحدَّد موقع';

  @override
  String get qiblaNoLocationBody =>
      'أدخل إحداثيات موقعك في إعدادات المواقيت لحساب القبلة. الموقع نفسه يُستعمل لمواقيت الصلاة.';

  @override
  String get qiblaSetLocation => 'حدّد الموقع';

  @override
  String get qiblaChangeLocation => 'غيّر الموقع';

  @override
  String qiblaAngleValue(String angle) {
    return '$angle° من الشمال الحقيقي';
  }

  @override
  String qiblaDistanceValue(String km) {
    return 'نحو $km كم';
  }

  @override
  String get qiblaDirection => 'الاتجاه';

  @override
  String get qiblaLocationSource => 'مصدر الموقع';

  @override
  String get qiblaLocationManual => 'إدخال يدوي';

  @override
  String get qiblaAtKaabaTitle => 'أنت عند الكعبة';

  @override
  String get qiblaAtKaabaBody =>
      'على بعد نحو كيلومتر من الكعبة لا يفيد اتجاه محسوب من الإحداثيات، فلا يُعرض اتجاه.';

  @override
  String get qiblaAntipodeTitle => 'لا اتجاه واحد هنا';

  @override
  String get qiblaAntipodeBody =>
      'هذا الموقع في الجهة المقابلة للكعبة من الأرض، فكل الاتجاهات تصل إليها بمسافة متقاربة. لا يُعرض اتجاه.';

  @override
  String get qiblaSensitiveNote =>
      'هذا الموقع يبعد أكثر من 19,000 كم عن الكعبة، وهنا يغيّر خطأ صغير في الإحداثيات الاتجاه بوضوح. تحقّق من إحداثياتك.';

  @override
  String get qiblaLimitsTitle => 'حدود الدقة';

  @override
  String get qiblaLimitTrueNorth =>
      'تُقاس الزاوية من الشمال الحقيقي. البوصلة المغناطيسية تشير إلى الشمال المغناطيسي، والفرق بينهما (الانحراف المغناطيسي) يختلف بالمكان والسنة وقد يتجاوز 10°.';

  @override
  String get qiblaLimitSphere =>
      'تُعامل الأرض ككرة. في المدن المختبرة يختلف هذا عن الشكل الإهليلجي الدقيق بأقل من 0.2° في الاتجاه و0.5% في المسافة.';

  @override
  String get qiblaLimitCoordinates => 'دقة النتيجة من دقة الإحداثيات المدخلة.';

  @override
  String get qiblaLimitInterference =>
      'إن استعملت بوصلة فأبعدها عن المعادن والمغانط والأجهزة الإلكترونية.';

  @override
  String qiblaDialSemantics(String angle, String direction) {
    return 'قرص ثابت، الشمال الحقيقي في أعلاه. خط القبلة عند $angle درجة، $direction.';
  }

  @override
  String get qiblaDialNoLine =>
      'قرص ثابت، الشمال الحقيقي في أعلاه. لا خط قبلة بلا موقع.';

  @override
  String get compassPointNorth => 'شمال';

  @override
  String get compassPointNorthEast => 'شمال شرق';

  @override
  String get compassPointEast => 'شرق';

  @override
  String get compassPointSouthEast => 'جنوب شرق';

  @override
  String get compassPointSouth => 'جنوب';

  @override
  String get compassPointSouthWest => 'جنوب غرب';

  @override
  String get compassPointWest => 'غرب';

  @override
  String get compassPointNorthWest => 'شمال غرب';

  @override
  String get northNote =>
      'سيُميَّز الشمال الحقيقي عن المغناطيسي مع مراعاة الانحراف المغناطيسي.';

  @override
  String get dirNorth => 'ش';

  @override
  String get dirEast => 'ق';

  @override
  String get dirSouth => 'ج';

  @override
  String get dirWest => 'غ';

  @override
  String get settingsSectionClock => 'الساعة';

  @override
  String get settingsSectionHijri => 'التاريخ الهجري';

  @override
  String get settingsSectionNotifications => 'الإشعارات';

  @override
  String get settingsSectionPrivacy => 'الخصوصية';

  @override
  String get settingsSectionAbout => 'عن التطبيق';

  @override
  String get privacyTitle => 'الخصوصية';

  @override
  String get privacySubtitle => 'كيف نتعامل مع بياناتك';

  @override
  String get privacyCurrent =>
      'في هذه النسخة: لا حساب، ولا اتصال بالإنترنت، ولا جمع لأي بيانات.';

  @override
  String get privacyLocalFirst =>
      'بياناتك الشخصية تبقى على جهازك ما لم تفعّل المزامنة.';

  @override
  String get privacyConsent =>
      'لا نستخدم الموقع أو الميكروفون أو الإشعارات إلا بإذنك الصريح، ويعمل التطبيق عند الرفض.';

  @override
  String get privacyNoAds =>
      'لا إعلانات، ولا بيع أو مشاركة لبياناتك لأغراض تسويقية.';

  @override
  String get privacyDeletion =>
      'ستتمكن من حذف حسابك وبياناتك من داخل التطبيق عند تفعيل الحسابات.';

  @override
  String get privacyPolicyNote =>
      'تُنشر سياسة الخصوصية الرسمية برابط عام قبل إطلاق التطبيق.';

  @override
  String get aboutTitle => 'عن أثر';

  @override
  String aboutVersion(String version) {
    return 'الإصدار $version';
  }

  @override
  String get aboutDescription =>
      'منصة إسلامية ذكية تجمع القرآن والسنة والعلم والعبادة، بمحتوى موثق وتصميم حديث.';

  @override
  String get aboutPrinciplesTitle => 'مبادئنا';

  @override
  String get principleQuran =>
      'لا يُغيَّر حرف من النص القرآني، ويُتحقق منه آليًا مقابل مصدره.';

  @override
  String get principleSources => 'لا محتوى شرعي بلا مصدر موثق ومراجعة مختصين.';

  @override
  String get principleNotFatwa => 'إجابات المساعد للتعلم وليست فتوى.';

  @override
  String get principleNoRace => 'العبادة ليست سباقًا: لا منافسة ولا ضغط.';

  @override
  String get aboutSourcesTitle => 'مصادر المحتوى';

  @override
  String get aboutSourcesBody =>
      'النص القرآني من مشروع Tanzil مع ذكر المصدر وفق ترخيصه، ويُضاف في المرحلة 4. تُذكر كل المصادر وتراخيصها هنا عند إضافتها.';

  @override
  String get aboutFonts =>
      'الخطوط: Noto Sans Arabic وNoto Naskh Arabic بترخيص SIL Open Font License 1.1.';

  @override
  String get aboutLicenses => 'تراخيص البرمجيات والخطوط';

  @override
  String get myLibraryTitle => 'مكتبتي';

  @override
  String get myLibraryDesc =>
      'الآيات والأحاديث والأذكار المفضلة والملاحظات والفوائد والأسئلة السابقة في مكان واحد، مع البحث والتصنيف والمزامنة.';

  @override
  String get journeysTitle => 'الرحلات';

  @override
  String get journeysDesc =>
      'رحلات تعليمية وتعبدية مرنة: الحفظ، المراجعة، الصلاة، الفقه، الحديث، الأذكار، القراءة — بخطة تناسب وقتك ومستواك.';

  @override
  String get quranIndexTitle => 'فهرس المصحف';

  @override
  String get researchTitle => 'البحث العلمي الموحّد';

  @override
  String get researchCardDesc =>
      'افتح المواقع الرسمية للمكتبات والموسوعات الشرعية والمصادر الأكاديمية، وابحث فيها بعبارتك.';

  @override
  String get researchSubtitle =>
      'اكتب عبارتك، ثم افتح الموقع الرسمي للمصدر الذي تختاره.';

  @override
  String get researchNoteTitle => 'بحث خارجي';

  @override
  String get researchNote =>
      'يفتح أثر الصفحة الرسمية للمصدر في المتصفح، وقد تحتاج إلى لصق عبارة البحث داخل موقعه. لا يعرض أثر نتائج من هذه المصادر، ولا يحفظ عبارتك ولا يرسلها إلى أي جهة.';

  @override
  String get researchQueryLabel => 'عبارة البحث';

  @override
  String get researchQueryHint => 'اكتب الكلمة أو العبارة';

  @override
  String get researchClear => 'مسح العبارة';

  @override
  String get researchCopy => 'نسخ العبارة';

  @override
  String get researchCopied =>
      'نُسخت العبارة. الصقها في خانة البحث داخل موقع المصدر.';

  @override
  String get researchOpen => 'فتح الموقع الرسمي';

  @override
  String researchOpenSemantics(String name) {
    return 'فتح موقع $name في المتصفح';
  }

  @override
  String get researchOpenFailed => 'تعذّر فتح الرابط.';

  @override
  String get researchCopyLink => 'نسخ الرابط';

  @override
  String get researchLinkCopied => 'نُسخ الرابط.';

  @override
  String get researchGroupSharia => 'مصادر شرعية وحديثية';

  @override
  String get researchGroupBooks => 'مكتبات الكتب والمخطوطات';

  @override
  String get researchGroupAcademic => 'مصادر بحثية وأكاديمية';

  @override
  String get researchModeExternal => 'بحث خارجي';

  @override
  String get researchStatusExternal => 'بحث خارجي فقط';

  @override
  String get researchStatusNeedsPermission => 'التكامل يحتاج إلى تصريح';

  @override
  String get researchStatusApiNotIntegrated => 'واجهة API لم تُدمج بعد';

  @override
  String get researchSrcDorar => 'الدرر السنية';

  @override
  String get researchSrcDorarDesc => 'موسوعات في الحديث والعلوم الشرعية.';

  @override
  String get researchSrcAlifta => 'جامع خادم الحرمين الشريفين للسنة النبوية';

  @override
  String get researchSrcAliftaDesc => 'جامع لمصادر السنة النبوية.';

  @override
  String get researchSrcShamela => 'المكتبة الشاملة';

  @override
  String get researchSrcShamelaDesc => 'مكتبة رقمية لكتب التراث الإسلامي.';

  @override
  String get researchSrcKetab => 'مكتبة الكتاب';

  @override
  String get researchSrcKetabDesc => 'مكتبة رقمية للكتب الإسلامية.';

  @override
  String get researchSrcWaqfeya => 'المكتبة الوقفية';

  @override
  String get researchSrcWaqfeyaDesc => 'مكتبة رقمية للكتب والمخطوطات.';

  @override
  String get researchSrcTurath => 'تراث';

  @override
  String get researchSrcTurathDesc => 'منصة لقراءة كتب التراث والبحث فيها.';

  @override
  String get researchSrcOpenalex => 'OpenAlex';

  @override
  String get researchSrcOpenalexDesc =>
      'فهرس مفتوح للأبحاث والمنشورات العلمية.';

  @override
  String get researchSrcCrossref => 'Crossref';

  @override
  String get researchSrcCrossrefDesc =>
      'بحث في البيانات الوصفية للمنشورات العلمية ومعرّفات DOI.';

  @override
  String get prayerSetupTitle => 'حدّد موقعك وطريقة الحساب';

  @override
  String get prayerSetupBody =>
      'لا تُعرض الأوقات حتى تختار طريقة الحساب وتُدخل إحداثيات موقعك ومنطقته الزمنية.';

  @override
  String get prayerMissingMethod => 'لم تُختر طريقة الحساب';

  @override
  String get prayerMissingLocation => 'لم يُحدَّد الموقع';

  @override
  String get prayerOpenSettings => 'إعداد المواقيت';

  @override
  String get prayerSettingsTitle => 'إعدادات المواقيت';

  @override
  String get prayerUnavailableTitle => 'تعذّر حساب المواقيت اليوم';

  @override
  String get prayerUnavailableBody =>
      'لا يعطي الحساب أوقاتًا صالحة لهذا الموقع في هذا اليوم، مثلًا حين لا تغرب الشمس أو لا تشرق، أو حين تُخل التعديلات بترتيب الأوقات. لا تُعرض أوقات تقريبية.';

  @override
  String prayerRemaining(String duration) {
    return 'بعد $duration';
  }

  @override
  String get prayerTomorrow => 'غدًا';

  @override
  String get prayerCurrent => 'الحالية';

  @override
  String get prayerNoNext => 'لا وقت قادم محسوب';

  @override
  String get prayerNotSavedNote =>
      'هذه الإعدادات في الذاكرة فقط، وتُفقد عند إغلاق التطبيق حتى يُضاف الحفظ.';

  @override
  String get prayerSavedNote =>
      'محفوظة على هذا الجهاز. تُحفظ الإحداثيات بأربع منازل عشرية (نحو 11 م).';

  @override
  String get prayerSavingNote => 'جارٍ الحفظ على هذا الجهاز…';

  @override
  String get prayerSaveFailedNote =>
      'تعذّر الحفظ على هذا الجهاز. ستُفقد آخر التغييرات عند إغلاق التطبيق.';

  @override
  String get prayerSaveRetry => 'أعد المحاولة';

  @override
  String get prayerRestoreTitle => 'لم تُستعد بعض إعدادات الصلاة المحفوظة';

  @override
  String get prayerReadFailed =>
      'تعذّرت قراءة إعدادات الصلاة المحفوظة. لا يُكتب فوق المحفوظ حتى تغيّر أحد الإعدادات.';

  @override
  String get prayerRestoreNewerFormat =>
      'حُفظت بإصدار أحدث من التطبيق، فاستُعيد ما يفهمه هذا الإصدار فقط.';

  @override
  String get prayerRestoreInvalidFormat =>
      'لم يكن للبيانات المحفوظة رقم صيغة صالح، فاستُعيد ما أمكنت قراءته.';

  @override
  String get prayerRestoreUnknownMethod =>
      'طريقة الحساب المحفوظة لم تعد متاحة. اختر طريقة من جديد.';

  @override
  String get prayerRestoreInvalidMadhab =>
      'إعداد العصر المحفوظ غير صالح، فأُعيد إلى الجمهور.';

  @override
  String get prayerRestoreInvalidRule =>
      'قاعدة خطوط العرض العالية المحفوظة غير صالحة، فأُعيدت إلى التلقائي.';

  @override
  String get prayerRestoreInvalidAdjustment =>
      'تعديل محفوظ أو أكثر غير صالح، فأُعيد إلى 0.';

  @override
  String get prayerRestoreInvalidLocation =>
      'الموقع المحفوظ ناقص أو غير صالح، فأُزيل. أدخله من جديد.';

  @override
  String get prayerRestoreUnknownTimeZone =>
      'المنطقة الزمنية للموقع المحفوظ لم تعد معروفة، فأُزيل الموقع. أدخله من جديد.';

  @override
  String get prayerRestoreDismiss => 'إغلاق';

  @override
  String prayerCoordinates(String latitude, String longitude) {
    return '$latitude، $longitude';
  }

  @override
  String prayerTimeZoneValue(String zone) {
    return 'المنطقة الزمنية: $zone';
  }

  @override
  String prayerRuleValue(String rule) {
    return 'خطوط العرض العالية: $rule';
  }

  @override
  String prayerRowSemantics(String prayer, String time) {
    return '$prayer، $time';
  }

  @override
  String prayerNextSemantics(String prayer, String time, String remaining) {
    return 'الصلاة القادمة $prayer الساعة $time، $remaining';
  }

  @override
  String get methodMuslimWorldLeague => 'رابطة العالم الإسلامي';

  @override
  String get methodEgyptian => 'الهيئة المصرية العامة للمساحة';

  @override
  String get methodKarachi => 'جامعة العلوم الإسلامية، كراتشي';

  @override
  String get methodUmmAlQura => 'أم القرى، مكة المكرمة';

  @override
  String get methodDubai =>
      'الإمارات (الهيئة العامة للشؤون الإسلامية والأوقاف)';

  @override
  String get methodMoonsightingCommittee => 'لجنة رؤية الهلال';

  @override
  String get methodNorthAmerica => 'أمريكا الشمالية (ISNA)';

  @override
  String get methodKuwait => 'الكويت';

  @override
  String get methodQatar => 'قطر';

  @override
  String get methodSingapore => 'سنغافورة';

  @override
  String get methodTurkey => 'تركيا (رئاسة الشؤون الدينية)';

  @override
  String get methodTehran => 'معهد الجيوفيزياء، جامعة طهران';

  @override
  String get prayerRefOfficial => 'مطابقة في الاختبارات لجدول من الجهة الرسمية';

  @override
  String get prayerRefUnofficial =>
      'مطابقة في الاختبارات لجدول من مصدر غير رسمي';

  @override
  String get prayerRefNone =>
      'لا جدول مرجعي في الاختبارات: زوايا الطريقة المنشورة فقط';

  @override
  String get prayerUmmAlQuraRamadanNote =>
      'العشاء بعد المغرب بـ 90 دقيقة. لا تُطبَّق تلقائيًا الـ 120 دقيقة في رمضان.';

  @override
  String get asrStandard => 'الجمهور: ظل الشيء مثله';

  @override
  String get asrHanafi => 'الحنفي: ظل الشيء مثلاه';

  @override
  String get prayerHighLatitude => 'خطوط العرض العالية';

  @override
  String get prayerHighLatitudeHint =>
      'تحدّ الفجر والعشاء حين تطول الليالي أو لا تبلغ الشمس زاويتيهما.';

  @override
  String get highLatitudeAuto => 'تلقائي (موصى به)';

  @override
  String get highLatitudeMiddle => 'نصف الليل';

  @override
  String get highLatitudeSeventh => 'سُبع الليل';

  @override
  String get highLatitudeTwilight => 'زاوية الشفق';

  @override
  String get prayerAdjustments => 'تعديلات بالدقائق';

  @override
  String get prayerAdjustmentsHint => 'من ‎-30 إلى +30 دقيقة لكل وقت.';

  @override
  String prayerAdjustIncrease(String prayer) {
    return 'زيادة دقيقة إلى $prayer';
  }

  @override
  String prayerAdjustDecrease(String prayer) {
    return 'إنقاص دقيقة من $prayer';
  }

  @override
  String prayerAdjustValue(String prayer, String minutes) {
    return '$prayer: $minutes دقيقة';
  }

  @override
  String get locationLabelField => 'اسم الموقع (اختياري)';

  @override
  String get locationLatitude => 'خط العرض';

  @override
  String get locationLongitude => 'خط الطول';

  @override
  String get locationLatitudeHint => 'من ‎-90 إلى 90، والجنوب بالسالب';

  @override
  String get locationLongitudeHint => 'من ‎-180 إلى 180، والغرب بالسالب';

  @override
  String get locationTimeZone => 'المنطقة الزمنية للموقع';

  @override
  String get locationTimeZoneHint => 'ابحث بالاسم، مثل Asia/Gaza';

  @override
  String get locationSave => 'اعتماد الموقع';

  @override
  String get locationClear => 'مسح الموقع';

  @override
  String get locationErrorLatitude => 'أدخل رقمًا بين ‎-90 و90';

  @override
  String get locationErrorLongitude => 'أدخل رقمًا بين ‎-180 و180';

  @override
  String get locationErrorTimeZone => 'اختر منطقة زمنية من القائمة';

  @override
  String get locationAccuracyNote =>
      'أدخل الإحداثيات بدقة: خطأ درجة واحدة في خط الطول يغيّر الأوقات نحو 4 دقائق.';

  @override
  String get prayerReset => 'إعادة ضبط إعدادات المواقيت';

  @override
  String get quranMeccan => 'مكية';

  @override
  String get quranMedinan => 'مدنية';

  @override
  String quranSurahMeta(String place, String count) {
    return '$place · عدد الآيات: $count';
  }

  @override
  String quranSurahSemantics(
    String number,
    String name,
    String place,
    String count,
  ) {
    return 'سورة $name، رقم $number، $place، عدد الآيات: $count';
  }

  @override
  String get quranTextAwaitsFont =>
      'الفهرس من بيانات Tanzil. فتح السورة وعرض آياتها ينتظر اعتماد خط عثماني متخصص، فلا يُعرض النص القرآني بخط غير متخصص.';

  @override
  String get quranSourceAttribution =>
      'نص القرآن الكريم وبياناته من مشروع Tanzil (tanzil.net)، الإصدار 1.1، برخصة CC BY 3.0، دون أي تعديل.';

  @override
  String get quranOpenTanzil => 'افتح tanzil.net';

  @override
  String get quranLoadFailedTitle => 'تعذّر تحميل نص المصحف';

  @override
  String get quranLoadFailedBody =>
      'الملف لا يطابق المصدر الموثق أو تعذّرت قراءته، فلا يُعرض منه شيء.';

  @override
  String quranAyahIdentity(String surah, String ayah) {
    return 'سورة $surah، الآية $ayah';
  }

  @override
  String quranAyahOf(String ayah, String count) {
    return 'الآية $ayah من $count';
  }

  @override
  String get quranPrevAyah => 'الآية السابقة';

  @override
  String get quranNextAyah => 'الآية التالية';

  @override
  String get quranChooseAyah => 'اختر الآية';

  @override
  String get quranAyahTextAwaitsFont =>
      'نص هذه الآية مضمّن ومتحقق من بصمته، ويظهر هنا حين يُعتمد خط المصحف العثماني.';

  @override
  String get quranSurahNotFound => 'السورة غير موجودة';

  @override
  String get quranSurahNotFoundBody => 'رقم السورة في الرابط خارج 1–114.';

  @override
  String get quranContinueTitle => 'متابعة القراءة';

  @override
  String quranContinueBody(String surah, String ayah) {
    return 'سورة $surah، الآية $ayah — آخر موضع في هذه الجلسة، ولا يُحفظ بعد إغلاق التطبيق بعد.';
  }

  @override
  String tafsirTitle(String ref) {
    return 'التفسير المختصر للآية $ref';
  }

  @override
  String get tafsirSourceName => 'المختصر في تفسير القرآن الكريم';

  @override
  String get tafsirPublisher => 'إصدار مركز تفسير للدراسات القرآنية';

  @override
  String get tafsirNotBundled =>
      'لم يثبت بعد ترخيص يسمح بتضمين نص هذا التفسير في التطبيق، فلا يُعرض منه شيء هنا. يمكنك الرجوع إلى تفسير الآية في الموقع الرسمي للمركز.';

  @override
  String get tafsirOpenOfficial => 'افتح الموقع الرسمي';

  @override
  String get recitationTitle => 'الاستماع';

  @override
  String get recitationUnavailable =>
      'المشغل جاهز، لكن التلاوات غير متاحة بعد: لم يثبت مصدر تسجيلات يسمح باستخدامها داخل التطبيق.';

  @override
  String get recitationMurattal => 'مرتل';

  @override
  String get recitationMujawwad => 'مجود';

  @override
  String get recitationMuallim => 'معلم';

  @override
  String recitationSource(String riwaya, String style, String source) {
    return '$riwaya · $style · المصدر: $source';
  }

  @override
  String get recitationSurahUnavailable =>
      'هذه السورة غير متاحة بصوت هذا القارئ في المصدر.';

  @override
  String get recitationAyahRepeat => 'تكرار الآية';

  @override
  String get recitationRangeRepeat => 'تكرار المقطع';

  @override
  String get recitationPlayAyah => 'استمع للآية';

  @override
  String get recitationPlayFromHere => 'من هذه الآية إلى آخر السورة';

  @override
  String recitationNowPlaying(String ref) {
    return 'تُتلى الآن: الآية $ref';
  }

  @override
  String get recitationLoadFailed => 'تعذّر تحميل التسجيل.';

  @override
  String get recitationInterrupted => 'انقطع التشغيل.';

  @override
  String get recitationRetry => 'إعادة المحاولة';

  @override
  String get recitationPause => 'إيقاف مؤقت';

  @override
  String get recitationResume => 'متابعة';

  @override
  String get recitationStop => 'إيقاف';

  @override
  String get recitationPlaySurah => 'السورة كاملة';

  @override
  String recitationNowPlayingSurah(String surah) {
    return 'تُتلى الآن: السورة $surah كاملة، دون تحديد الآية (لا توقيتات موثقة لها)';
  }

  @override
  String get recitationTimingsUnavailable =>
      'تعذّر جلب توقيتات الآيات من المصدر، فلا يمكن البدء من آية أو تكرارها الآن. يمكنك تشغيل السورة كاملة أو إعادة المحاولة.';

  @override
  String get recitationOpenSource => 'صفحة القارئ في المصدر';

  @override
  String get recitationVolume => 'مستوى الصوت';

  @override
  String get isnadTitle => 'شجرة الأسانيد ومداراتها';

  @override
  String get isnadCardDesc =>
      'طرق الحديث ورواتها ومدار الأسانيد، بإدخال موثق ومراجعة شرعية.';

  @override
  String get isnadSearchHint => 'ابحث في المتن أو الرواة أو المصادر';

  @override
  String get isnadModeMatn => 'المتن';

  @override
  String get isnadModeNarrator => 'الراوي';

  @override
  String get isnadModeSource => 'المصدر';

  @override
  String get isnadEmptyTitle => 'لا أحاديث بعد';

  @override
  String get isnadEmptyMessage =>
      'أضف حديثًا بمتنه كما في مصدره، ثم أضف طرقه كما وردت في المصادر. لا يظهر هنا شيء لم يُدخل ويوثق.';

  @override
  String get isnadNoResults => 'لا نتائج';

  @override
  String get isnadAddHadith => 'إضافة حديث';

  @override
  String get isnadAddIsnad => 'إضافة طريق';

  @override
  String get isnadAddNarrator => 'إضافة راوٍ';

  @override
  String get isnadAddSource => 'إضافة مصدر';

  @override
  String get isnadAddMadar => 'توثيق مدار';

  @override
  String get isnadTabRoutes => 'الطرق';

  @override
  String get isnadTabNetwork => 'الشبكة';

  @override
  String get isnadTabMadar => 'المدار';

  @override
  String isnadRouteN(int n) {
    return 'الطريق $n';
  }

  @override
  String get isnadRawText => 'نص الإسناد كما في المصدر';

  @override
  String get isnadVolume => 'الجزء';

  @override
  String get isnadPage => 'الصفحة';

  @override
  String get isnadNumber => 'الرقم';

  @override
  String get isnadEdition => 'الطبعة';

  @override
  String get isnadUnlinked => 'غير مربوط بهوية راوٍ';

  @override
  String get isnadShared => 'الرواة المشتركون';

  @override
  String get isnadConvergence => 'نقاط الالتقاء';

  @override
  String isnadLevel(int n) {
    return 'المستوى $n من آخر الإسناد';
  }

  @override
  String get isnadNetworkNote =>
      'تجتمع الطرق في الشبكة بهوية الراوي المحررة فقط؛ الأسماء غير المربوطة تبقى منفصلة ولو تشابهت.';

  @override
  String get isnadMadarDocumented => 'مدارات موثقة';

  @override
  String get isnadMadarCandidates => 'مرشحون آليًا';

  @override
  String get isnadAutomatedBadge => 'اقتراح آلي — غير معتمد';

  @override
  String isnadCandidateStats(int routes, int students) {
    return '$routes طرق · $students تلاميذ';
  }

  @override
  String get isnadBranches => 'الرواة عن المدار';

  @override
  String isnadBranchRoutes(int n) {
    return '$n طرق';
  }

  @override
  String get isnadMutabaat => 'متابعات مقترحة';

  @override
  String get isnadShawahid => 'شواهد مقترحة';

  @override
  String get isnadRelations => 'متابعات وشواهد موثقة';

  @override
  String get isnadNoGradeNote =>
      'اجتماع الطرق أو كثرتها لا يعني حكمًا على الحديث. الحكم يُنقل عن أهل العلم بعزوه.';

  @override
  String get isnadRationale => 'وجه اختيار المدار';

  @override
  String get isnadCriticQuote => 'قول الناقد كما في مصدره';

  @override
  String get isnadStatusDraft => 'مسودة';

  @override
  String get isnadStatusInReview => 'قيد المراجعة';

  @override
  String get isnadStatusApproved => 'معتمد';

  @override
  String get isnadStatusRejected => 'مردود';

  @override
  String get isnadProvTransmitted => 'منقول';

  @override
  String get isnadProvAutomated => 'آلي';

  @override
  String get isnadProvEditorial => 'تحرير علمي';

  @override
  String get isnadSubmit => 'إرسال للمراجعة';

  @override
  String get isnadShaykhs => 'شيوخه في الأسانيد';

  @override
  String get isnadStudents => 'تلاميذه في الأسانيد';

  @override
  String get isnadBio => 'الترجمة';

  @override
  String get isnadKunya => 'الكنية';

  @override
  String get isnadNisba => 'النسبة';

  @override
  String get isnadTabaqa => 'الطبقة';

  @override
  String get isnadDeathAh => 'سنة الوفاة (هـ)';

  @override
  String get isnadName => 'الاسم';

  @override
  String get isnadHadithTitle => 'العنوان';

  @override
  String get isnadMatn => 'المتن كما في المصدر';

  @override
  String get isnadRouteMatn => 'لفظ هذا الطريق';

  @override
  String get isnadSourceTitle => 'عنوان الكتاب';

  @override
  String get isnadAuthor => 'المؤلف';

  @override
  String get isnadPublisher => 'الناشر';

  @override
  String get isnadSource => 'المصدر';

  @override
  String get isnadNoSources => 'أضف مصدرًا أولًا';

  @override
  String get isnadSuggestChain => 'اقتراح تقسيم الرواة';

  @override
  String get isnadSuggestNote =>
      'اقتراح آلي من صيغ الأداء. راجع كل حلقة، واربطها بهوية راوٍ أو اتركها غير مربوطة.';

  @override
  String get isnadAddLink => 'إضافة حلقة';

  @override
  String get isnadForm => 'صيغة الأداء';

  @override
  String get isnadLinkNarrator => 'ربط بهوية راوٍ';

  @override
  String get isnadUnlink => 'إلغاء الربط';

  @override
  String get isnadRemove => 'حذف';

  @override
  String get isnadChooseNarrator => 'اختر الراوي';

  @override
  String get isnadSave => 'حفظ';

  @override
  String get isnadRequired => 'مطلوب';

  @override
  String get isnadSaved => 'حُفظ مسودة';

  @override
  String get isnadBioNeedsSource => 'الترجمة تحتاج مصدرها';

  @override
  String isnadSaveFailed(String error) {
    return 'تعذّر الحفظ: $error';
  }

  @override
  String get isnadSelectedShared => 'المشترك بين الطرق المحددة';

  @override
  String get isnadPairHadiths => 'أحاديث بينهما رواية مباشرة';

  @override
  String get isnadOpenNarrator => 'صفحة الراوي';

  @override
  String get isnadHadithsAsNarrator => 'أحاديثه';

  @override
  String get isnadHadithsAsSahabi => 'أحاديثه في آخر الإسناد';

  @override
  String get isnadHadithsAsMadar => 'أحاديث هو مدارها';

  @override
  String get isnadMergedInto => 'دُمج هذا السجل في راوٍ آخر';

  @override
  String get isnadNone => 'لا شيء بعد';

  @override
  String get isnadNotFound => 'لم يُعثر على السجل';

  @override
  String get accountTitle => 'الحساب والمزامنة';

  @override
  String get accountSubtitle => 'حفظ بياناتك في حسابك ومزامنتها بين الأجهزة';

  @override
  String get accountLocalOnly =>
      'هذه النسخة محلية بالكامل: بياناتك على هذا الجهاز فقط، ولم يُربط التطبيق بخادم. تُتاح الحسابات والمزامنة في نسخة مُعدة للاتصال.';

  @override
  String get accountGuestNote =>
      'أنت تستخدم التطبيق ضيفًا. عند الدخول أو إنشاء حساب تنتقل بياناتك الحالية على هذا الجهاز (العلامات والملاحظات والخطط ومسودات الأسانيد) إلى حسابك، ولا يضيع منها شيء.';

  @override
  String get accountEmail => 'البريد الإلكتروني';

  @override
  String get accountPassword => 'كلمة المرور (8 أحرف على الأقل)';

  @override
  String get accountSignIn => 'الدخول';

  @override
  String get accountSignUp => 'إنشاء حساب';

  @override
  String get accountInvalidInput =>
      'أدخل بريدًا صحيحًا وكلمة مرور من 8 أحرف على الأقل.';

  @override
  String get accountConfirmEmail =>
      'أُنشئ الحساب. افتح رسالة التأكيد في بريدك، ثم ادخل.';

  @override
  String get accountOffline =>
      'لا اتصال بالإنترنت. بياناتك محفوظة على الجهاز؛ حاول الدخول عند عودة الاتصال.';

  @override
  String get accountRejected =>
      'تعذر الدخول: البريد أو كلمة المرور غير صحيحة، أو الحساب غير مؤكد.';

  @override
  String get accountFailed => 'تعذر الاتصال بالخادم. حاول لاحقًا.';

  @override
  String get accountSignedIn => 'داخل بحسابك';

  @override
  String get accountSyncNow => 'زامن الآن';

  @override
  String get accountSyncIdle => 'لم تجرِ مزامنة بعد في هذه الجلسة';

  @override
  String get accountSyncDone => 'تمت المزامنة';

  @override
  String get accountSyncOffline =>
      'دون اتصال: التغييرات محفوظة على الجهاز وتُرسل عند عودة الاتصال';

  @override
  String get accountSyncFailed =>
      'تعذرت المزامنة هذه المرة؛ التغييرات محفوظة وستُعاد المحاولة';

  @override
  String accountSyncCounts(int pushed, int pulled, int pending) {
    return 'أُرسل $pushed، ووصل $pulled، وينتظر $pending';
  }

  @override
  String get accountSignOut => 'الخروج';

  @override
  String get accountSignOutNote =>
      'بعد الخروج تبقى بيانات حسابك على الجهاز معزولة ولا يراها الضيف، وتعود عند الدخول مرة أخرى.';

  @override
  String get isnadImportTitle => 'استيراد من ملف';

  @override
  String get isnadImportIntro =>
      'الصق ملف الاستيراد بصيغة JSON الموثقة في docs/IMPORT.md. يُفحص الملف أولًا، ثم يُحفظ كله مسودات أو لا يُحفظ منه شيء. لا يُعتمد شيء هنا: المسودات تُراجع وتُصحح ثم تُرسل للمراجعة الشرعية.';

  @override
  String get isnadImportPaste => 'نص ملف الاستيراد';

  @override
  String get isnadImportCheck => 'افحص الملف';

  @override
  String get isnadImportReady => 'الملف سليم: جاهز للحفظ مسودات';

  @override
  String get isnadImportBlocked => 'في الملف أخطاء: لن يُحفظ منه شيء حتى تُصحح';

  @override
  String isnadImportCounts(
    int sources,
    int narrators,
    int hadiths,
    int isnads,
    int total,
  ) {
    return 'المصادر $sources، الرواة $narrators، الأحاديث $hadiths، الطرق $isnads؛ المجموع $total';
  }

  @override
  String get isnadImportApply => 'احفظ مسودات';

  @override
  String isnadImportDone(int n) {
    return 'حُفظ $n سجلًا مسودات. راجعها ثم أرسلها للمراجعة.';
  }

  @override
  String isnadImportFailed(String error) {
    return 'لم يُحفظ شيء: $error';
  }

  @override
  String get libTitle => 'المكتبة المركزية';

  @override
  String get libIntro =>
      'بحث واحد في مصادر العلوم الشرعية. تظهر نتائج كل مصدر منفصلة بحالتها ومصدرها، ولا يُدمج نص مع غيره.';

  @override
  String get libQuery => 'عبارة البحث';

  @override
  String get libSearch => 'ابحث';

  @override
  String get libFilters => 'عوامل التصفية';

  @override
  String get libFilterScience => 'العلم';

  @override
  String get libFilterSourceType => 'نوع المصدر';

  @override
  String get libFilterMaterial => 'نوع المادة';

  @override
  String get libFilterDocumentation => 'درجة التوثيق';

  @override
  String get libFilterBook => 'الكتاب';

  @override
  String get libFilterAuthor => 'المؤلف';

  @override
  String get libFilterEdition => 'الطبعة';

  @override
  String get libFilterDeath => 'الوفاة قبل سنة (هـ)';

  @override
  String get libSeparateNote =>
      'النتائج مفصولة بحسب المصدر. المكتبات الخارجية تُفتح في المتصفح ولا يُنسخ منها شيء.';

  @override
  String get libFilteredOut => 'لا نتيجة تطابق عوامل التصفية.';

  @override
  String get libOpenSearch => 'افتح البحث في الموقع';

  @override
  String get libOpenSite => 'افتح الموقع الرسمي';

  @override
  String get libCopyPhrase => 'انسخ العبارة';

  @override
  String get libOpenInApp => 'افتح في التطبيق';

  @override
  String get libSelectForCompare => 'اختر للمقارنة';

  @override
  String libCompare(int count) {
    return 'قارن $count نصوص';
  }

  @override
  String get libComparison => 'المقارنة';

  @override
  String get libComparisonNote =>
      'كل نص بمصدره كما هو. المقارنة عرض فقط، ولا ترجيح آليًا بين النصوص.';

  @override
  String get libBook => 'الكتاب';

  @override
  String get libAuthor => 'المؤلف';

  @override
  String get libEdition => 'الطبعة';

  @override
  String get libVolume => 'الجزء';

  @override
  String get libPage => 'الصفحة';

  @override
  String get libPosition => 'الموضع';

  @override
  String get libSourceLink => 'رابط المصدر';

  @override
  String get libNotStated => 'غير مذكور في المصدر';

  @override
  String get libRegistry => 'سجل المكتبات';

  @override
  String get libRegistryIntro =>
      'كل مصدر بحالة تكامل موثقة وتاريخ آخر تحقق. المتصل هو ما نجح فيه بحث حقيقي فقط.';

  @override
  String libEntries(int count) {
    return '$count مدخلات';
  }

  @override
  String get libLastVerified => 'آخر تحقق';

  @override
  String get libHeldBy => 'يوجد في:';

  @override
  String get libCatHadith => 'الحديث والسنة';

  @override
  String get libCatQuran => 'القرآن والتفسير';

  @override
  String get libCatFiqh => 'الفقه وأصوله';

  @override
  String get libCatAqidah => 'العقيدة والفرق';

  @override
  String get libCatRijal => 'الرجال والتراجم';

  @override
  String get libCatLugha => 'اللغة العربية';

  @override
  String get libCatTarikh => 'التاريخ والسيرة';

  @override
  String get libCatManuscripts => 'المخطوطات';

  @override
  String get libCatGeneral => 'المكتبات العامة';

  @override
  String get libStatusConnected => 'متصل';

  @override
  String get libStatusNeedsKey => 'واجهة موثقة تنتظر المفتاح';

  @override
  String get libStatusMcp => 'MCP موثق';

  @override
  String get libStatusExternal => 'رابط بحث خارجي';

  @override
  String get libStatusCatalog => 'فهرسة فقط';

  @override
  String get libStatusRights => 'يحتاج موافقة حقوقية';

  @override
  String get libStatusStudy => 'قيد الدراسة';

  @override
  String get libStateOk => 'نتائج';

  @override
  String get libStateEmpty => 'لا نتائج';

  @override
  String get libStateOffline => 'لا اتصال';

  @override
  String get libStateFailed => 'تعذر البحث';

  @override
  String get libStateTimedOut => 'انتهت المهلة';

  @override
  String get libStateNeedsKey => 'ينتظر المفتاح على الخادم';

  @override
  String get libStateNeedsAccount => 'سجّل الدخول أولًا';

  @override
  String get libStateExternal => 'رابط خارجي';

  @override
  String get libStateRights => 'ينتظر الموافقة';

  @override
  String get libStateNotLinked => 'العنوان لم يُتحقق منه';

  @override
  String get libProvTransmitted => 'منقول';

  @override
  String get libProvUser => 'توثيق المستخدم';

  @override
  String get libProvAutomated => 'آلي';

  @override
  String get libDocVerified => 'نص موثق';

  @override
  String get libDocApproved => 'معتمد';

  @override
  String get libDocDraft => 'مسودة';

  @override
  String get libDocProvider => 'نص المزوّد';

  @override
  String get libMatAyah => 'آية';

  @override
  String get libMatHadith => 'حديث';

  @override
  String get libMatNarrator => 'راوٍ';

  @override
  String get libMatCritic => 'قول ناقد';

  @override
  String get libMatBook => 'كتاب';

  @override
  String get libMatOther => 'أخرى';

  @override
  String get libProvBundled => 'مضمّن';

  @override
  String get libProvLocal => 'محلي';

  @override
  String get libProvApi => 'واجهة برمجية';

  @override
  String get libProvWebsite => 'موقع';

  @override
  String get libProvCatalog => 'فهرس';

  @override
  String get libHadithLinks => 'الحديث في المكتبة';

  @override
  String get libSearchLibraries => 'ابحث في المكتبات';

  @override
  String get libRoutes => 'الطرق ومصادرها';

  @override
  String get libNarratorsAndCritics => 'الرواة وأقوال النقاد';

  @override
  String get libHadithWorks => 'التخريج والعلل والشروح والمصطلح';

  @override
  String get libNoneDocumented => 'لم يُوثَّق شيء بعد.';

  @override
  String get libAyahLinks => 'الآية في المكتبة';

  @override
  String get libAyahLinksNote =>
      'أحاديث ربطها مصدر بالآية، ومكتبات التفسير وأسباب النزول والقراءات. لا يُعرض نص تفسير حتى يتوفر نص مرخص.';

  @override
  String get fiqhTitle => 'موسوعة المسائل الفقهية';

  @override
  String get fiqhCardDesc =>
      'مسائل بأقوال المذاهب والعلماء وأدلتها، كل قول بنصه المنقول ومصدره.';

  @override
  String get fiqhNotice =>
      'مادة منقولة بمصادرها للدراسة والمقارنة، وليست فتوى ولا حكمًا معتمدًا لحالة بعينها.';

  @override
  String get fiqhEmpty =>
      'لا مسائل بعد. أضف مسألة بمصدرها أو استورد ملفًا موثقًا.';

  @override
  String get fiqhSearchIssues => 'ابحث في المسائل';

  @override
  String get fiqhSearchPositions => 'ابحث في الأقوال';

  @override
  String get fiqhAllChapters => 'كل الأبواب';

  @override
  String get fiqhNewIssue => 'مسألة جديدة';

  @override
  String get fiqhEditIssue => 'تعديل المسألة';

  @override
  String get fiqhIssueTitle => 'عنوان المسألة';

  @override
  String get fiqhDescription => 'الوصف';

  @override
  String get fiqhChapter => 'الباب';

  @override
  String get fiqhTopic => 'الموضوع';

  @override
  String get fiqhClassification => 'التصنيف';

  @override
  String get fiqhKeywords => 'كلمات مفتاحية';

  @override
  String get fiqhPositions => 'الأقوال';

  @override
  String get fiqhNoPositions => 'لا أقوال موثقة في هذه المسألة بعد.';

  @override
  String get fiqhAddPosition => 'إضافة قول';

  @override
  String get fiqhSchool => 'المذهب';

  @override
  String get fiqhScholar => 'العالم';

  @override
  String get fiqhNoSchool => 'عالم خارج المذاهب';

  @override
  String get fiqhOtherSchool => 'مذهب آخر (مفتاح لاتيني صغير)';

  @override
  String get fiqhSpeakerRequired => 'اذكر المذهب أو العالم';

  @override
  String get fiqhPositionText => 'القول كما في المصدر';

  @override
  String get fiqhInternalNote => 'رواية أو وجه داخل المذهب';

  @override
  String get fiqhLayerQuoted => 'النص المنقول';

  @override
  String get fiqhLayerEvidence => 'الدليل';

  @override
  String get fiqhLayerIstidlal => 'وجه الاستدلال المنقول';

  @override
  String get fiqhLayerAnalysis => 'تحليل علمي';

  @override
  String get fiqhLayerTarjih => 'ترجيح محرر';

  @override
  String get fiqhEditorialLabel => 'تحرير بشري موسوم، وليس من النصوص المنقولة.';

  @override
  String get fiqhAddEvidence => 'إضافة دليل';

  @override
  String get fiqhEvidenceKind => 'نوع الدليل';

  @override
  String get fiqhKindQuran => 'آية';

  @override
  String get fiqhKindHadith => 'حديث';

  @override
  String get fiqhKindIjma => 'إجماع';

  @override
  String get fiqhKindQiyas => 'قياس';

  @override
  String get fiqhKindOther => 'دليل آخر';

  @override
  String get fiqhAyahKey => 'الآية (سورة:آية)';

  @override
  String get fiqhAyahInvalid => 'لا توجد آية بهذا الرقم';

  @override
  String get fiqhHadith => 'الحديث';

  @override
  String get fiqhNoHadiths => 'لا أحاديث في شجرة الأسانيد بعد';

  @override
  String get fiqhEvidenceText => 'الدليل كما نقله المصدر';

  @override
  String get fiqhTakhrij => 'التخريج';

  @override
  String get fiqhNotes => 'ملاحظة علمية';

  @override
  String get fiqhForPosition => 'للقول';

  @override
  String get fiqhGeneralEvidence => 'أدلة المسألة عامة';

  @override
  String get fiqhAddNote => 'إضافة تحليل أو ترجيح';

  @override
  String get fiqhNoteKind => 'نوع التحرير';

  @override
  String get fiqhNoteBody => 'النص';

  @override
  String get fiqhTarjihHidden =>
      'لا يظهر الترجيح للقراء إلا بعد اعتماده من المعتمد الشرعي.';

  @override
  String get fiqhOpenAyah => 'الآية وتفسيرها';

  @override
  String get fiqhOpenHadith => 'الحديث وأسانيده';

  @override
  String get fiqhOpenSource => 'المصدر الأصلي في المكتبة';

  @override
  String get fiqhFiqhLibraries => 'مكتبات الفقه';

  @override
  String get fiqhCompare => 'مقارنة الأقوال';

  @override
  String get fiqhCompareNote =>
      'كل قول في عموده بنصه ومصدره، دون دمج ولا ترجيح.';

  @override
  String get fiqhFavorite => 'المفضلة';

  @override
  String get fiqhSubmitIssue => 'إرسال المسألة وأقوالها للمراجعة';

  @override
  String get fiqhBabTaharah => 'الطهارة';

  @override
  String get fiqhBabSalah => 'الصلاة';

  @override
  String get fiqhBabJanaiz => 'الجنائز';

  @override
  String get fiqhBabZakah => 'الزكاة';

  @override
  String get fiqhBabSiyam => 'الصيام';

  @override
  String get fiqhBabHajj => 'الحج';

  @override
  String get fiqhBabMuamalat => 'المعاملات';

  @override
  String get fiqhBabNikah => 'النكاح';

  @override
  String get fiqhBabTalaq => 'الطلاق';

  @override
  String get fiqhBabJinayat => 'الجنايات';

  @override
  String get fiqhBabHudud => 'الحدود';

  @override
  String get fiqhBabAqdiyah => 'القضاء';

  @override
  String get fiqhBabAtimah => 'الأطعمة';

  @override
  String get fiqhBabAyman => 'الأيمان والنذور';

  @override
  String get fiqhBabFaraid => 'الفرائض';

  @override
  String get fiqhBabOther => 'أخرى';

  @override
  String get fiqhSchoolHanafi => 'الحنفية';

  @override
  String get fiqhSchoolMaliki => 'المالكية';

  @override
  String get fiqhSchoolShafii => 'الشافعية';

  @override
  String get fiqhSchoolHanbali => 'الحنابلة';

  @override
  String get libMatFiqh => 'قول فقهي';

  @override
  String fiqhChapterCount(int count) {
    return 'مسائل: $count';
  }

  @override
  String fiqhPendingTarjih(int count) {
    return 'ترجيحات لك بانتظار الاعتماد: $count';
  }

  @override
  String get fiqhCitingIssues => 'مسائل فقهية يُستدل فيها بهذا';

  @override
  String get reviewTitle => 'قائمة المراجعة';

  @override
  String get reviewEntry => 'قائمة المراجعة';

  @override
  String get reviewEntrySubtitle => 'ما أُرسل للمراجعة من المحتوى العلمي';

  @override
  String get reviewNoCloud => 'المراجعة تحتاج حسابًا سحابيًا مسجلًا.';

  @override
  String get reviewNoRole =>
      'ليس لحسابك دور مراجعة أو اعتماد. تُمنح الأدوار على الخادم فقط.';

  @override
  String get reviewEmpty => 'لا شيء في المراجعة الآن.';

  @override
  String get reviewLoadFailed =>
      'تعذر تحميل قائمة المراجعة. تحقق من الاتصال ثم أعد المحاولة.';

  @override
  String get reviewReviewerNotice =>
      'دورك مراجع: تطّلع على ما في المراجعة، والقرار للمعتمد الشرعي.';

  @override
  String get reviewServerNotice =>
      'القرار يحكم فيه الخادم ويسجله. لا تعتمد ما ليس له مصدر موثق، ولا تعتمد ما كتبته بنفسك.';

  @override
  String get reviewApprove => 'اعتماد';

  @override
  String get reviewReject => 'رد';

  @override
  String get reviewCancel => 'إلغاء';

  @override
  String get reviewRefresh => 'تحديث';

  @override
  String get reviewConfirmApprove =>
      'اعتماد هذا السجل؟ سيظهر لكل القراء بعد المزامنة.';

  @override
  String get reviewConfirmReject => 'رد هذا السجل إلى كاتبه؟';

  @override
  String get reviewDone => 'سُجّل القرار.';

  @override
  String get reviewOffline => 'لا اتصال. لم يُسجَّل القرار.';

  @override
  String reviewRefused(String reason) {
    return 'رفض الخادم القرار: $reason';
  }

  @override
  String reviewEntity(String entity) {
    String _temp0 = intl.Intl.selectLogic(entity, {
      'scholarly_sources': 'مصدر',
      'narrators': 'راوٍ',
      'hadiths': 'حديث',
      'isnads': 'طريق',
      'madars': 'مدار',
      'hadith_relations': 'علاقة بين حديثين',
      'critic_statements': 'قول ناقد',
      'narrator_links': 'صلة شيخ بتلميذ',
      'ayah_hadith_links': 'ربط آية بحديث',
      'fiqh_issues': 'مسألة فقهية',
      'fiqh_positions': 'قول فقهي',
      'fiqh_evidences': 'دليل',
      'fiqh_editorial_notes': 'تحرير علمي',
      'other': '$entity',
    });
    return '$_temp0';
  }

  @override
  String get reviewTabQueue => 'في المراجعة';

  @override
  String get reviewTabLog => 'سجل القرارات';

  @override
  String get reviewLogEmpty => 'لا قيود في السجل بعد.';

  @override
  String get reviewLogMore => 'تحميل المزيد';

  @override
  String reviewAction(String action) {
    String _temp0 = intl.Intl.selectLogic(action, {
      'approve': 'اعتماد',
      'reject': 'رد',
      'withdraw': 'سحب اعتماد',
      'create': 'إنشاء',
      'update': 'تعديل',
      'submit': 'إرسال للمراجعة',
      'return_to_draft': 'إعادة إلى مسودة',
      'delete': 'حذف',
      'edit_chain': 'تعديل السلسلة',
      'merge': 'دمج راويين',
      'relink_after_merge': 'إعادة ربط بعد الدمج',
      'other': '$action',
    });
    return '$_temp0';
  }

  @override
  String isnadSelectRoute(int n) {
    return 'تحديد الطريق $n للمقارنة';
  }
}
