// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for English (`en`).
class AppLocalizationsEn extends AppLocalizations {
  AppLocalizationsEn([String locale = 'en']) : super(locale);

  @override
  String get appTitle => 'ATHAR';

  @override
  String get appTagline => 'Your companion in Quran, knowledge and worship';

  @override
  String get navHome => 'Home';

  @override
  String get navQuran => 'Quran';

  @override
  String get navMemorization => 'Hifz';

  @override
  String get navSciences => 'Sciences';

  @override
  String get navAssistant => 'Athar Companion';

  @override
  String get navAssistantShort => 'Assistant';

  @override
  String get greeting => 'Assalamu alaikum';

  @override
  String get clockTitle => 'Clock';

  @override
  String get gregorianDate => 'Gregorian date';

  @override
  String get hijriDate => 'Hijri date';

  @override
  String get hijriSuffix => 'AH';

  @override
  String get gregorianSuffix => 'CE';

  @override
  String get calendarUsed => 'Calendar used: Umm al-Qura';

  @override
  String hijriAdjustment(String days) {
    return 'Hijri adjustment: $days day(s)';
  }

  @override
  String get hijriDisclaimer =>
      'The Hijri date is calculated with the Umm al-Qura calendar and may differ from the official announcement of the month in your country due to differences in moon sighting.';

  @override
  String get hijriOutOfRange =>
      'This date is outside the range of the available Umm al-Qura data.';

  @override
  String get timeZone => 'Time zone';

  @override
  String get settingsTitle => 'Settings';

  @override
  String get appearance => 'Appearance';

  @override
  String get themeSystem => 'System';

  @override
  String get themeLight => 'Light';

  @override
  String get themeDark => 'Dark';

  @override
  String get language => 'Language';

  @override
  String get languageArabic => 'العربية';

  @override
  String get languageEnglish => 'English';

  @override
  String get clockAndCalendar => 'Clock and calendar';

  @override
  String get use24Hour => '24-hour clock';

  @override
  String get showSeconds => 'Show seconds';

  @override
  String get fontScale => 'Text size';

  @override
  String get settingsNotPersisted =>
      'Note: settings are not saved after closing the app in this build; local persistence arrives in Phase 3.';

  @override
  String get underDevelopmentTitle => 'Under development';

  @override
  String underDevelopmentBody(String phase) {
    return 'This section is not built yet. It is planned for Phase $phase of the roadmap.';
  }

  @override
  String get plannedTitle => 'Coming to Athar';

  @override
  String plannedPhase(String phase) {
    return 'Phase $phase';
  }

  @override
  String get featurePrayerTimes => 'Prayer times and next prayer';

  @override
  String get featureQibla => 'Qibla compass';

  @override
  String get featureDailyAdhkar => 'Daily adhkar';

  @override
  String get featureQuranWird => 'Quran daily reading';

  @override
  String get featureMemorizationProgress => 'Memorization and review progress';

  @override
  String get featureAssistant => 'Athar Companion — AI assistant';

  @override
  String get openSettings => 'Settings';

  @override
  String get goodMorning => 'Good morning';

  @override
  String get goodEvening => 'Good evening';

  @override
  String get notifications => 'Notifications';

  @override
  String get notificationsSoon => 'Notifications arrive in Phase 9';

  @override
  String get accountSoon =>
      'Personal account — available with accounts (Phase 3)';

  @override
  String get moreTitle => 'More';

  @override
  String get moreSubtitle => 'All Athar services in one place';

  @override
  String get moreWorship => 'Worship';

  @override
  String get moreLearning => 'Learning';

  @override
  String get morePersonal => 'Personal';

  @override
  String get comingSoon => 'Coming soon';

  @override
  String get openCalendar => 'Open clock and calendar';

  @override
  String get prayerCardTitle => 'Prayer times';

  @override
  String get prayerNext => 'Next prayer';

  @override
  String get prayerCountdown => 'Countdown';

  @override
  String get prayerNotActive =>
      'Prayer times are not set up yet, so no times are shown.';

  @override
  String get prayerFajr => 'Fajr';

  @override
  String get prayerSunrise => 'Sunrise';

  @override
  String get prayerDhuhr => 'Dhuhr';

  @override
  String get prayerAsr => 'Asr';

  @override
  String get prayerMaghrib => 'Maghrib';

  @override
  String get prayerIsha => 'Isha';

  @override
  String get prayerTitle => 'Prayer times';

  @override
  String get prayerTodayTitle => 'Today\'s prayers';

  @override
  String get prayerCalcMethod => 'Calculation method';

  @override
  String get prayerAsrMethod => 'Asr calculation';

  @override
  String get prayerLocation => 'Location';

  @override
  String get notSetYet => 'Not set yet';

  @override
  String get quickAccessTitle => 'Quick access';

  @override
  String get qaMushaf => 'Mushaf';

  @override
  String get qaHifz => 'Memorization';

  @override
  String get qaAdhkar => 'Adhkar';

  @override
  String get qaQibla => 'Qibla';

  @override
  String get qaPrayer => 'Prayer';

  @override
  String get qaSciences => 'Islamic sciences';

  @override
  String get qaAssistant => 'Athar Companion';

  @override
  String get journeyTitle => 'Your journey with Athar';

  @override
  String get journeySubtitle =>
      'A calm personal programme that fits your time — no racing, no pressure';

  @override
  String get journeyQuran => 'Quran journey';

  @override
  String get journeyKnowledge => 'Knowledge journey';

  @override
  String get journeyWorship => 'Worship journey';

  @override
  String get journeyNotStarted => 'Not started';

  @override
  String get journeyStartNote =>
      'Your journey starts once accounts and tracking are enabled (Phases 3 and 5). No progress is shown before real data exists.';

  @override
  String get todayTitle => 'Today\'s programme';

  @override
  String get todayEmptyTitle => 'No programme yet';

  @override
  String get todayEmptyBody =>
      'Your Quran reading, memorization tasks and adhkar from your plans will appear here once they are built.';

  @override
  String get quranSubtitle =>
      'The Holy Quran in Uthmani script from a verified source';

  @override
  String get quranSearchHint => 'Search the Quran';

  @override
  String get quranStatusMessage =>
      'The Tanzil Quran text is bundled and its fingerprint verified (114 surahs, 6236 verses). Showing the verses awaits approval of a specialised Uthmani font; browsing and search follow in Phase 4.';

  @override
  String get quranTabSurahs => 'Surahs';

  @override
  String get quranTabJuz => 'Juz';

  @override
  String get quranTabHizb => 'Hizb';

  @override
  String get quranTabBookmarks => 'Bookmarks';

  @override
  String get lastReadTitle => 'Last read';

  @override
  String get lastReadEmpty =>
      'You haven\'t started reading yet; your position will be saved automatically.';

  @override
  String get surahsEmptyTitle => 'Surah list';

  @override
  String get surahsEmptyBody =>
      'Surah names, verse counts and Makki/Madani classification are loaded from verified Tanzil data, never typed by hand.';

  @override
  String juzLabel(int n) {
    return 'Juz $n';
  }

  @override
  String hizbLabel(int n) {
    return 'Hizb $n';
  }

  @override
  String get indexPreviewNote =>
      'Index preview; jumping to positions is enabled once the text is included.';

  @override
  String get bookmarksEmptyTitle => 'No bookmarks';

  @override
  String get bookmarksEmptyBody =>
      'Save verses you want to return to, and they will appear here.';

  @override
  String get mushafSpaceTitle => 'Mushaf reader';

  @override
  String get mushafSpaceBody =>
      'Page or verse view, night reading mode, and recitations after download.';

  @override
  String get tafsirSpaceTitle => 'Tafsir and meanings';

  @override
  String get tafsirSpaceBody =>
      'Tapping a verse opens a card with tafsir, vocabulary, recitation, occasions of revelation and rulings — from licensed sources only.';

  @override
  String get hifzSubtitle => 'Memorize and review with a plan that suits you';

  @override
  String get hifzStatusMessage =>
      'Memorization and recitation tools are being built in Phase 5.';

  @override
  String get hifzProgressTitle => 'Memorization progress';

  @override
  String get hifzProgressEmpty =>
      'No memorization data yet. Indicators will come only from your actual sessions.';

  @override
  String get hifzMemorized => 'Memorized';

  @override
  String get hifzReviewed => 'Reviewed';

  @override
  String get hifzWeak => 'To strengthen';

  @override
  String get hifzTeacherNote =>
      'Automated recitation feedback is only an aid and never replaces a certified teacher.';

  @override
  String get hifzToolsTitle => 'Memorization tools';

  @override
  String get toolNew => 'New memorization';

  @override
  String get toolNewDesc =>
      'Choose a surah and amount, split verses into segments, listen and repeat.';

  @override
  String get toolReview => 'Review';

  @override
  String get toolReviewDesc =>
      'Regular review of what you memorized on a smart schedule.';

  @override
  String get toolTest => 'Test my memorization';

  @override
  String get toolTestDesc =>
      'Complete a verse or passage, random position, next verse, and similar verses.';

  @override
  String get toolLog => 'Memorization log';

  @override
  String get toolLogDesc =>
      'A log of your sessions and mistakes to find positions that need strengthening.';

  @override
  String get toolPlan => 'Memorization plan';

  @override
  String get toolPlanDesc =>
      'Daily, weekly and monthly plans that fit your time.';

  @override
  String get toolReviewPlan => 'Review plan';

  @override
  String get toolReviewPlanDesc =>
      'Spread review across days with reminders for weak positions.';

  @override
  String get toolMutashabihat => 'Similar verses';

  @override
  String get toolMutashabihatDesc =>
      'Distinguish verses with similar wording and test yourself on them.';

  @override
  String get toolRecitation => 'Audio recitation';

  @override
  String get toolRecitationDesc =>
      'Record your recitation with permission and compare it with the text, with a confidence level.';

  @override
  String get toolCircles => 'Memorization circles';

  @override
  String get toolCirclesDesc =>
      'Teachers and students, assignments, recitation schedules and reports.';

  @override
  String get sciencesSubtitle =>
      'A learning hub for the Islamic sciences from authoritative sources';

  @override
  String get sciencesNote =>
      'No ruling or religious information is shown unless documented and approved by qualified reviewers.';

  @override
  String get sciTopicsTitle => 'What this section will contain';

  @override
  String get sciContentNote =>
      'Content is added from licensed sources after scholarly review, citing book, author, volume and page.';

  @override
  String get sciQuran => 'Quran and its sciences';

  @override
  String get sciQuranDesc =>
      'Tafsir, Quranic sciences, occasions of revelation and readings.';

  @override
  String get sciQuranTopics =>
      'Tafsir · Quranic sciences · Occasions of revelation · Rare words · Similar verses';

  @override
  String get sciHadith => 'Hadith and its sciences';

  @override
  String get sciHadithDesc =>
      'Hadith collections with takhrij and grading as reported by scholars.';

  @override
  String get sciHadithTopics =>
      'The two Sahihs · The four Sunan · Muwatta · Musnad · Hadith terminology · Takhrij · Narrator criticism';

  @override
  String get sciFiqh => 'Fiqh and rulings';

  @override
  String get sciFiqhDesc =>
      'Issues across the four schools with their evidence and references.';

  @override
  String get sciFiqhTopics =>
      'Purification · Prayer · Zakat · Fasting · Hajj and Umrah · Family · Transactions · Food and clothing · Etiquette';

  @override
  String get sciAqeedah => 'Creed';

  @override
  String get sciAqeedahDesc => 'Foundations of faith from authoritative works.';

  @override
  String get sciAqeedahTopics =>
      'Pillars of faith · Tawhid · Names and attributes · Prophethood · The Last Day';

  @override
  String get sciUsul => 'Principles of jurisprudence';

  @override
  String get sciUsulDesc => 'Rules of derivation, legal maxims and objectives.';

  @override
  String get sciUsulTopics =>
      'Sources of law · Linguistic indications · Legal maxims · Objectives of Sharia';

  @override
  String get sciSeerah => 'The Prophet\'s biography';

  @override
  String get sciSeerahDesc =>
      'Seerah, character and Islamic history from documented sources.';

  @override
  String get sciSeerahTopics =>
      'Seerah · Shama\'il · Expeditions · The caliphs · Islamic history';

  @override
  String get sciTajweed => 'Tajweed';

  @override
  String get sciTajweedDesc =>
      'An academy with examples, exercises and audio practice.';

  @override
  String get sciTajweedTopics =>
      'Noon sakinah and tanween · Meem sakinah · Madd · Articulation points · Attributes · Heavy and light letters · Stopping and starting';

  @override
  String get sciArabic => 'Arabic language';

  @override
  String get sciArabicDesc =>
      'Grammar, morphology and rhetoric for understanding texts.';

  @override
  String get sciArabicTopics =>
      'Grammar · Morphology · Rhetoric · Rare words of Quran and Hadith';

  @override
  String get sciLibrary => 'Scholarly library';

  @override
  String get sciLibraryDesc =>
      'Licensed books with in-book search by volume and page.';

  @override
  String get sciLibraryTopics =>
      'Books on creed, tafsir, hadith, fiqh, seerah and language · In-book search · Author, editor and edition data';

  @override
  String get assistantTagline =>
      'A knowledge assistant that answers from authoritative sources, citing evidence, references and limits.';

  @override
  String get assistantStatusTitle => 'Being prepared';

  @override
  String get assistantStatusMessage =>
      'The assistant is not connected to any AI model yet and will not answer before source search and citation safeguards are complete (Phase 8).';

  @override
  String get assistantSuggestedTitle =>
      'Examples of what you will be able to ask';

  @override
  String get suggestTafsir => 'Explain a verse from approved tafsir';

  @override
  String get suggestHadith => 'Takhrij and grading of a hadith';

  @override
  String get suggestFiqh => 'A fiqh issue across the four schools';

  @override
  String get suggestTajweed => 'A tajweed rule with examples';

  @override
  String get suggestLanguage => 'Meaning of a rare Quranic word';

  @override
  String get assistantAnatomyTitle => 'What every answer will include';

  @override
  String get anatomyAnswer => 'Answer';

  @override
  String get anatomyAnswerDesc =>
      'A clear explanation, kept distinct from source texts.';

  @override
  String get anatomyQuotes => 'Supporting texts';

  @override
  String get anatomyQuotesDesc =>
      'Verses and hadith verbatim from the verified database.';

  @override
  String get anatomySources => 'Sources and citations';

  @override
  String get anatomySourcesDesc => 'Book, author, volume and page.';

  @override
  String get anatomyDisagreement => 'Differences of opinion';

  @override
  String get anatomyDisagreementDesc =>
      'Opinions and their evidence where scholars differ.';

  @override
  String get anatomyConfidence => 'Confidence and limits';

  @override
  String get anatomyConfidenceDesc =>
      'And a clear statement when sources are insufficient.';

  @override
  String get anatomyReport => 'Report a mistake';

  @override
  String get anatomyReportDesc =>
      'A button on every answer that sends it to expert review.';

  @override
  String get assistantInputHint =>
      'Asking will be available once the assistant is enabled';

  @override
  String get assistantSend => 'Send';

  @override
  String get assistantVoice => 'Ask by voice — later';

  @override
  String get assistantNotFatwa =>
      'The assistant\'s answers are for learning and are not a fatwa.';

  @override
  String get adhkarTitle => 'Adhkar centre';

  @override
  String get adhkarSubtitle => 'Authentic adhkar and duas with their sources';

  @override
  String get adhkarNote =>
      'No dhikr is shown without its vowelled text, source and takhrij after scholarly review (Phase 6).';

  @override
  String get adhkarMorning => 'Morning adhkar';

  @override
  String get adhkarEvening => 'Evening adhkar';

  @override
  String get adhkarSleep => 'Before sleep';

  @override
  String get adhkarWaking => 'Upon waking';

  @override
  String get adhkarPrayer => 'Prayer adhkar';

  @override
  String get adhkarRuqyah => 'Ruqyah';

  @override
  String get adhkarQuranicDuas => 'Duas from the Quran';

  @override
  String get adhkarPropheticDuas => 'Prophetic duas';

  @override
  String get adhkarCategoryEmptyTitle => 'This section has no text yet';

  @override
  String get adhkarCategoryEmptyBody =>
      'Adhkar are added from documented hadith sources after scholarly review.';

  @override
  String get adhkarAnatomyTitle => 'What each dhikr will show';

  @override
  String get adhkarFields =>
      'Vowelled text · Source · Takhrij · Hadith grade · Repetitions where established · Word meanings · Virtue with evidence · Counter';

  @override
  String get calendarTitle => 'Clock and calendar';

  @override
  String get clockFace => 'Clock face';

  @override
  String get clockFaceDigital => 'Digital';

  @override
  String get clockFaceAnalog => 'Analog';

  @override
  String get hijriMonthView => 'Hijri month';

  @override
  String get gregorianMonthView => 'Gregorian month';

  @override
  String get dateSettings => 'Date and time settings';

  @override
  String get qiblaTitle => 'Qibla compass';

  @override
  String get compassTitle => 'Compass';

  @override
  String get qiblaAngle => 'Qibla angle';

  @override
  String get qiblaDistance => 'Distance to the Kaaba';

  @override
  String get compassPreview =>
      'Design preview — not connected to the device sensor';

  @override
  String get compassNotActive =>
      'The live compass, sensor accuracy and interference handling arrive in Phase 9.';

  @override
  String get calibrationTitle => 'Compass calibration';

  @override
  String get calibrationBody =>
      'Once enabled: keep the phone away from metal and magnets, then move it in a figure-8 several times until accuracy improves.';

  @override
  String get qiblaArrowLegend =>
      'The line shows the calculated direction relative to true north at the top of the dial.';

  @override
  String get qiblaComputedTitle => 'Calculated direction, not a live compass';

  @override
  String get qiblaComputedBody =>
      'The direction is calculated from the coordinates you entered. The dial does not read any sensor and does not turn with your phone; true north is always at the top.';

  @override
  String get qiblaNoLocationTitle => 'No location set';

  @override
  String get qiblaNoLocationBody =>
      'Enter your location\'s coordinates in the prayer time settings to calculate the qibla. The same location is used for prayer times.';

  @override
  String get qiblaSetLocation => 'Set location';

  @override
  String get qiblaChangeLocation => 'Change location';

  @override
  String qiblaAngleValue(String angle) {
    return '$angle° from true north';
  }

  @override
  String qiblaDistanceValue(String km) {
    return 'About $km km';
  }

  @override
  String get qiblaDirection => 'Direction';

  @override
  String get qiblaLocationSource => 'Location source';

  @override
  String get qiblaLocationManual => 'Entered manually';

  @override
  String get qiblaAtKaabaTitle => 'You are at the Kaaba';

  @override
  String get qiblaAtKaabaBody =>
      'Within about 1 km of the Kaaba, a direction calculated from coordinates is not useful, so none is shown.';

  @override
  String get qiblaAntipodeTitle => 'No single direction here';

  @override
  String get qiblaAntipodeBody =>
      'This location is on the opposite side of the Earth from the Kaaba, so every direction leads to it over about the same distance. No direction is shown.';

  @override
  String get qiblaSensitiveNote =>
      'This location is more than 19,000 km from the Kaaba, where a small error in the coordinates can change the direction noticeably. Check your coordinates.';

  @override
  String get qiblaLimitsTitle => 'Accuracy limits';

  @override
  String get qiblaLimitTrueNorth =>
      'The angle is measured from true north. A magnetic compass points to magnetic north; the difference (magnetic declination) depends on place and year and can exceed 10°.';

  @override
  String get qiblaLimitSphere =>
      'The Earth is treated as a sphere. In tested cities this differs from the exact ellipsoid by less than 0.2° in direction and 0.5% in distance.';

  @override
  String get qiblaLimitCoordinates =>
      'The result is only as accurate as the coordinates entered.';

  @override
  String get qiblaLimitInterference =>
      'If you use a compass, keep it away from metal, magnets and electronic devices.';

  @override
  String qiblaDialSemantics(String angle, String direction) {
    return 'Static dial, true north at the top. Qibla line at $angle degrees, $direction.';
  }

  @override
  String get qiblaDialNoLine =>
      'Static dial, true north at the top. No qibla line without a location.';

  @override
  String get compassPointNorth => 'North';

  @override
  String get compassPointNorthEast => 'North-east';

  @override
  String get compassPointEast => 'East';

  @override
  String get compassPointSouthEast => 'South-east';

  @override
  String get compassPointSouth => 'South';

  @override
  String get compassPointSouthWest => 'South-west';

  @override
  String get compassPointWest => 'West';

  @override
  String get compassPointNorthWest => 'North-west';

  @override
  String get northNote =>
      'True north will be distinguished from magnetic north, accounting for declination.';

  @override
  String get dirNorth => 'N';

  @override
  String get dirEast => 'E';

  @override
  String get dirSouth => 'S';

  @override
  String get dirWest => 'W';

  @override
  String get settingsSectionClock => 'Clock';

  @override
  String get settingsSectionHijri => 'Hijri date';

  @override
  String get settingsSectionNotifications => 'Notifications';

  @override
  String get settingsSectionPrivacy => 'Privacy';

  @override
  String get settingsSectionAbout => 'About';

  @override
  String get privacyTitle => 'Privacy';

  @override
  String get privacySubtitle => 'How we handle your data';

  @override
  String get privacyCurrent =>
      'In this build: no account, no internet connection and no data collection.';

  @override
  String get privacyLocalFirst =>
      'Your personal data stays on your device unless you enable sync.';

  @override
  String get privacyConsent =>
      'Location, microphone and notifications are used only with your explicit permission, and the app works if you decline.';

  @override
  String get privacyNoAds =>
      'No ads, and your data is never sold or shared for marketing.';

  @override
  String get privacyDeletion =>
      'You will be able to delete your account and data from within the app once accounts exist.';

  @override
  String get privacyPolicyNote =>
      'The official privacy policy will be published at a public link before launch.';

  @override
  String get aboutTitle => 'About Athar';

  @override
  String aboutVersion(String version) {
    return 'Version $version';
  }

  @override
  String get aboutDescription =>
      'A smart Islamic platform bringing together Quran, Sunnah, knowledge and worship, with documented content and modern design.';

  @override
  String get aboutPrinciplesTitle => 'Our principles';

  @override
  String get principleQuran =>
      'Not a letter of the Quran is altered; it is verified automatically against its source.';

  @override
  String get principleSources =>
      'No religious content without a documented source and expert review.';

  @override
  String get principleNotFatwa =>
      'Assistant answers are for learning, not fatwa.';

  @override
  String get principleNoRace =>
      'Worship is not a race: no competition, no pressure.';

  @override
  String get aboutSourcesTitle => 'Content sources';

  @override
  String get aboutSourcesBody =>
      'The Quran text comes from the Tanzil Project with attribution per its license, added in Phase 4. All sources and licenses will be listed here as they are added.';

  @override
  String get aboutFonts =>
      'Fonts: Noto Sans Arabic and Noto Naskh Arabic under the SIL Open Font License 1.1.';

  @override
  String get aboutLicenses => 'Software and font licenses';

  @override
  String get myLibraryTitle => 'My library';

  @override
  String get myLibraryDesc =>
      'Favourite verses, hadith and adhkar, notes, benefits and past questions in one place, with search, tags and sync.';

  @override
  String get journeysTitle => 'Journeys';

  @override
  String get journeysDesc =>
      'Flexible learning and worship journeys — memorization, review, prayer, fiqh, hadith, adhkar, reading — fitted to your time and level.';

  @override
  String get quranIndexTitle => 'Mushaf index';

  @override
  String get researchTitle => 'Unified research search';

  @override
  String get researchCardDesc =>
      'Open the official sites of Islamic libraries, encyclopedias and academic sources, and search them with your phrase.';

  @override
  String get researchSubtitle =>
      'Type your phrase, then open the official site of the source you choose.';

  @override
  String get researchNoteTitle => 'External search';

  @override
  String get researchNote =>
      'ATHAR opens the source\'s official page in your browser; you may need to paste your search phrase on that site. ATHAR shows no results from these sources, and does not store or send your phrase anywhere.';

  @override
  String get researchQueryLabel => 'Search phrase';

  @override
  String get researchQueryHint => 'Type a word or phrase';

  @override
  String get researchClear => 'Clear phrase';

  @override
  String get researchCopy => 'Copy phrase';

  @override
  String get researchCopied =>
      'Phrase copied. Paste it into the search box on the source\'s site.';

  @override
  String get researchOpen => 'Open official site';

  @override
  String researchOpenSemantics(String name) {
    return 'Open the $name site in the browser';
  }

  @override
  String get researchOpenFailed => 'Couldn\'t open the link.';

  @override
  String get researchCopyLink => 'Copy link';

  @override
  String get researchLinkCopied => 'Link copied.';

  @override
  String get researchGroupSharia => 'Sharia and hadith sources';

  @override
  String get researchGroupBooks => 'Book and manuscript libraries';

  @override
  String get researchGroupAcademic => 'Research and academic sources';

  @override
  String get researchModeExternal => 'External search';

  @override
  String get researchStatusExternal => 'External search only';

  @override
  String get researchStatusNeedsPermission => 'Integration needs permission';

  @override
  String get researchStatusApiNotIntegrated => 'API not integrated yet';

  @override
  String get researchSrcDorar => 'Dorar Al-Saniyyah';

  @override
  String get researchSrcDorarDesc =>
      'Encyclopedias of hadith and Islamic sciences.';

  @override
  String get researchSrcAlifta =>
      'Custodian of the Two Holy Mosques\' Sunnah Collection';

  @override
  String get researchSrcAliftaDesc => 'A collection of Sunnah sources.';

  @override
  String get researchSrcShamela => 'Al-Maktaba Al-Shamela';

  @override
  String get researchSrcShamelaDesc =>
      'A digital library of classical Islamic books.';

  @override
  String get researchSrcKetab => 'Ketab Online';

  @override
  String get researchSrcKetabDesc => 'A digital library of Islamic books.';

  @override
  String get researchSrcWaqfeya => 'Al-Waqfeya Library';

  @override
  String get researchSrcWaqfeyaDesc =>
      'A digital library of books and manuscripts.';

  @override
  String get researchSrcTurath => 'Turath';

  @override
  String get researchSrcTurathDesc =>
      'A platform for reading and searching classical books.';

  @override
  String get researchSrcOpenalex => 'OpenAlex';

  @override
  String get researchSrcOpenalexDesc => 'An open index of scholarly works.';

  @override
  String get researchSrcCrossref => 'Crossref';

  @override
  String get researchSrcCrossrefDesc =>
      'Search scholarly publication metadata and DOIs.';

  @override
  String get prayerSetupTitle => 'Set your location and calculation method';

  @override
  String get prayerSetupBody =>
      'No times are shown until you choose a calculation method and enter your location\'s coordinates and time zone.';

  @override
  String get prayerMissingMethod => 'No calculation method chosen';

  @override
  String get prayerMissingLocation => 'No location set';

  @override
  String get prayerOpenSettings => 'Set up prayer times';

  @override
  String get prayerSettingsTitle => 'Prayer time settings';

  @override
  String get prayerUnavailableTitle =>
      'Prayer times can\'t be calculated today';

  @override
  String get prayerUnavailableBody =>
      'The calculation gives no valid times for this location today, for example when the sun does not set or rise, or when adjustments break the order of the times. No approximate times are shown.';

  @override
  String prayerRemaining(String duration) {
    return 'in $duration';
  }

  @override
  String get prayerTomorrow => 'tomorrow';

  @override
  String get prayerCurrent => 'current';

  @override
  String get prayerNoNext => 'No upcoming time calculated';

  @override
  String get prayerNotSavedNote =>
      'These settings are kept in memory only and are lost when the app closes, until saving is added.';

  @override
  String get prayerSavedNote =>
      'Saved on this device. Coordinates are kept to 4 decimal places (about 11 m).';

  @override
  String get prayerSavingNote => 'Saving on this device…';

  @override
  String get prayerSaveFailedNote =>
      'Couldn\'t save on this device. Your latest changes will be lost when the app closes.';

  @override
  String get prayerSaveRetry => 'Try again';

  @override
  String get prayerRestoreTitle =>
      'Some saved prayer settings weren\'t restored';

  @override
  String get prayerReadFailed =>
      'The saved prayer settings couldn\'t be read. Nothing saved is overwritten until you change a setting.';

  @override
  String get prayerRestoreNewerFormat =>
      'They were saved by a newer version of the app; only what this version understands was restored.';

  @override
  String get prayerRestoreInvalidFormat =>
      'The saved data had no valid format number; what could be read was restored.';

  @override
  String get prayerRestoreUnknownMethod =>
      'The saved calculation method is no longer available. Choose a method again.';

  @override
  String get prayerRestoreInvalidMadhab =>
      'The saved Asr setting was invalid and was reset to the majority view.';

  @override
  String get prayerRestoreInvalidRule =>
      'The saved high-latitude rule was invalid and was reset to automatic.';

  @override
  String get prayerRestoreInvalidAdjustment =>
      'One or more saved adjustments were invalid and were reset to 0.';

  @override
  String get prayerRestoreInvalidLocation =>
      'The saved location was incomplete or invalid and was removed. Enter it again.';

  @override
  String get prayerRestoreUnknownTimeZone =>
      'The saved location\'s time zone is no longer recognised, so the location was removed. Enter it again.';

  @override
  String get prayerRestoreDismiss => 'Dismiss';

  @override
  String prayerCoordinates(String latitude, String longitude) {
    return '$latitude, $longitude';
  }

  @override
  String prayerTimeZoneValue(String zone) {
    return 'Time zone: $zone';
  }

  @override
  String prayerRuleValue(String rule) {
    return 'High latitudes: $rule';
  }

  @override
  String prayerRowSemantics(String prayer, String time) {
    return '$prayer, $time';
  }

  @override
  String prayerNextSemantics(String prayer, String time, String remaining) {
    return 'Next prayer $prayer at $time, $remaining';
  }

  @override
  String get methodMuslimWorldLeague => 'Muslim World League';

  @override
  String get methodEgyptian => 'Egyptian General Authority of Survey';

  @override
  String get methodKarachi => 'University of Islamic Sciences, Karachi';

  @override
  String get methodUmmAlQura => 'Umm al-Qura, Makkah';

  @override
  String get methodDubai =>
      'UAE (General Authority of Islamic Affairs and Endowments)';

  @override
  String get methodMoonsightingCommittee => 'Moonsighting Committee';

  @override
  String get methodNorthAmerica => 'North America (ISNA)';

  @override
  String get methodKuwait => 'Kuwait';

  @override
  String get methodQatar => 'Qatar';

  @override
  String get methodSingapore => 'Singapore';

  @override
  String get methodTurkey => 'Turkey (Diyanet)';

  @override
  String get methodTehran => 'Institute of Geophysics, University of Tehran';

  @override
  String get prayerRefOfficial =>
      'Matches a table from the official body in our tests';

  @override
  String get prayerRefUnofficial =>
      'Matches a table from an unofficial source in our tests';

  @override
  String get prayerRefNone =>
      'No reference table in our tests: the method\'s published angles only';

  @override
  String get prayerUmmAlQuraRamadanNote =>
      'Isha is 90 minutes after Maghrib. The 120 minutes in Ramadan are not applied automatically.';

  @override
  String get asrStandard => 'Majority: shadow equals length';

  @override
  String get asrHanafi => 'Hanafi: shadow twice the length';

  @override
  String get prayerHighLatitude => 'High latitudes';

  @override
  String get prayerHighLatitudeHint =>
      'Limits Fajr and Isha when nights are long or the sun does not reach their angles.';

  @override
  String get highLatitudeAuto => 'Automatic (recommended)';

  @override
  String get highLatitudeMiddle => 'Middle of the night';

  @override
  String get highLatitudeSeventh => 'Seventh of the night';

  @override
  String get highLatitudeTwilight => 'Twilight angle';

  @override
  String get prayerAdjustments => 'Adjustments in minutes';

  @override
  String get prayerAdjustmentsHint => 'From -30 to +30 minutes for each time.';

  @override
  String prayerAdjustIncrease(String prayer) {
    return 'Add a minute to $prayer';
  }

  @override
  String prayerAdjustDecrease(String prayer) {
    return 'Subtract a minute from $prayer';
  }

  @override
  String prayerAdjustValue(String prayer, String minutes) {
    return '$prayer: $minutes minutes';
  }

  @override
  String get locationLabelField => 'Location name (optional)';

  @override
  String get locationLatitude => 'Latitude';

  @override
  String get locationLongitude => 'Longitude';

  @override
  String get locationLatitudeHint => 'From -90 to 90, south is negative';

  @override
  String get locationLongitudeHint => 'From -180 to 180, west is negative';

  @override
  String get locationTimeZone => 'Location time zone';

  @override
  String get locationTimeZoneHint => 'Search by name, e.g. Asia/Gaza';

  @override
  String get locationSave => 'Use this location';

  @override
  String get locationClear => 'Clear location';

  @override
  String get locationErrorLatitude => 'Enter a number from -90 to 90';

  @override
  String get locationErrorLongitude => 'Enter a number from -180 to 180';

  @override
  String get locationErrorTimeZone => 'Choose a time zone from the list';

  @override
  String get locationAccuracyNote =>
      'Enter the coordinates carefully: an error of one degree in longitude shifts the times by about 4 minutes.';

  @override
  String get prayerReset => 'Reset prayer time settings';

  @override
  String get quranMeccan => 'Meccan';

  @override
  String get quranMedinan => 'Medinan';

  @override
  String quranSurahMeta(String place, String count) {
    return '$place · Verses: $count';
  }

  @override
  String quranSurahSemantics(
    String number,
    String name,
    String place,
    String count,
  ) {
    return 'Surah $name, number $number, $place, verses: $count';
  }

  @override
  String get quranTextAwaitsFont =>
      'The index comes from Tanzil data. Opening a surah and showing its verses awaits approval of a specialised Uthmani font, so the Quran text is never shown in a non-specialised font.';

  @override
  String get quranSourceAttribution =>
      'The Quran text and data are from the Tanzil Project (tanzil.net), version 1.1, under CC BY 3.0, unchanged.';

  @override
  String get quranOpenTanzil => 'Open tanzil.net';

  @override
  String get quranLoadFailedTitle => 'The Quran text could not be loaded';

  @override
  String get quranLoadFailedBody =>
      'The file does not match the verified source or could not be read, so nothing from it is shown.';

  @override
  String quranAyahIdentity(String surah, String ayah) {
    return 'Surah $surah, verse $ayah';
  }

  @override
  String quranAyahOf(String ayah, String count) {
    return 'Verse $ayah of $count';
  }

  @override
  String get quranPrevAyah => 'Previous verse';

  @override
  String get quranNextAyah => 'Next verse';

  @override
  String get quranChooseAyah => 'Choose a verse';

  @override
  String get quranAyahTextAwaitsFont =>
      'This verse\'s text is bundled and its fingerprint verified; it appears here once the Uthmani mushaf font is approved.';

  @override
  String get quranSurahNotFound => 'Surah not found';

  @override
  String get quranSurahNotFoundBody =>
      'The surah number in the link is outside 1–114.';

  @override
  String get quranContinueTitle => 'Continue reading';

  @override
  String quranContinueBody(String surah, String ayah) {
    return 'Surah $surah, verse $ayah — last position in this session; it is not yet kept after the app closes.';
  }

  @override
  String tafsirTitle(String ref) {
    return 'Al-Mukhtasar tafsir of verse $ref';
  }

  @override
  String get tafsirSourceName => 'Al-Mukhtasar fi Tafsir al-Qur\'an al-Karim';

  @override
  String get tafsirPublisher =>
      'Published by the Tafsir Center for Quranic Studies';

  @override
  String get tafsirNotBundled =>
      'No license yet permits including this tafsir\'s text in the app, so none of it is shown here. You can read the verse\'s tafsir on the Center\'s official website.';

  @override
  String get tafsirOpenOfficial => 'Open the official site';

  @override
  String get recitationTitle => 'Listening';

  @override
  String get recitationUnavailable =>
      'The player is ready, but recitations are not available yet: no recording source has been confirmed to permit use inside the app.';

  @override
  String get recitationMurattal => 'Murattal';

  @override
  String get recitationMujawwad => 'Mujawwad';

  @override
  String get recitationMuallim => 'Teaching';

  @override
  String recitationSource(String riwaya, String style, String source) {
    return '$riwaya · $style · Source: $source';
  }

  @override
  String get recitationSurahUnavailable =>
      'This surah is not available in this reciter\'s voice at the source.';

  @override
  String get recitationAyahRepeat => 'Repeat verse';

  @override
  String get recitationRangeRepeat => 'Repeat range';

  @override
  String get recitationPlayAyah => 'Listen to verse';

  @override
  String get recitationPlayFromHere =>
      'From this verse to the end of the surah';

  @override
  String recitationNowPlaying(String ref) {
    return 'Now reciting: verse $ref';
  }

  @override
  String get recitationLoadFailed => 'The recording could not be loaded.';

  @override
  String get recitationInterrupted => 'Playback was interrupted.';

  @override
  String get recitationRetry => 'Retry';

  @override
  String get recitationPause => 'Pause';

  @override
  String get recitationResume => 'Resume';

  @override
  String get recitationStop => 'Stop';

  @override
  String get recitationPlaySurah => 'Whole surah';

  @override
  String recitationNowPlayingSurah(String surah) {
    return 'Now reciting: surah $surah in full, without verse tracking (no verified timings)';
  }

  @override
  String get recitationTimingsUnavailable =>
      'The verse timings could not be fetched from the source, so playback cannot start from a verse or repeat it now. You can play the whole surah or retry.';

  @override
  String get recitationOpenSource => 'Reciter page at the source';

  @override
  String get recitationVolume => 'Volume';

  @override
  String get isnadTitle => 'Isnad tree and madars';

  @override
  String get isnadCardDesc =>
      'Routes of a hadith, their narrators and the madar, with documented entry and sharia review.';

  @override
  String get isnadSearchHint => 'Search matn, narrators or sources';

  @override
  String get isnadModeMatn => 'Matn';

  @override
  String get isnadModeNarrator => 'Narrator';

  @override
  String get isnadModeSource => 'Source';

  @override
  String get isnadEmptyTitle => 'No hadiths yet';

  @override
  String get isnadEmptyMessage =>
      'Add a hadith with its matn as in its source, then add its routes as the sources give them. Nothing shows here until it is entered and documented.';

  @override
  String get isnadNoResults => 'No results';

  @override
  String get isnadAddHadith => 'Add hadith';

  @override
  String get isnadAddIsnad => 'Add route';

  @override
  String get isnadAddNarrator => 'Add narrator';

  @override
  String get isnadAddSource => 'Add source';

  @override
  String get isnadAddMadar => 'Document a madar';

  @override
  String get isnadTabRoutes => 'Routes';

  @override
  String get isnadTabNetwork => 'Network';

  @override
  String get isnadTabMadar => 'Madar';

  @override
  String isnadRouteN(int n) {
    return 'Route $n';
  }

  @override
  String get isnadRawText => 'Isnad text as in the source';

  @override
  String get isnadVolume => 'Volume';

  @override
  String get isnadPage => 'Page';

  @override
  String get isnadNumber => 'Number';

  @override
  String get isnadEdition => 'Edition';

  @override
  String get isnadUnlinked => 'Not linked to a narrator identity';

  @override
  String get isnadShared => 'Shared narrators';

  @override
  String get isnadConvergence => 'Convergence points';

  @override
  String isnadLevel(int n) {
    return 'Level $n from the end of the isnad';
  }

  @override
  String get isnadNetworkNote =>
      'Routes join in the network only through an edited narrator identity; unlinked names stay separate even when they look alike.';

  @override
  String get isnadMadarDocumented => 'Documented madars';

  @override
  String get isnadMadarCandidates => 'Automated candidates';

  @override
  String get isnadAutomatedBadge => 'Automated suggestion — not approved';

  @override
  String isnadCandidateStats(int routes, int students) {
    return '$routes routes · $students students';
  }

  @override
  String get isnadBranches => 'Narrators from the madar';

  @override
  String isnadBranchRoutes(int n) {
    return '$n routes';
  }

  @override
  String get isnadMutabaat => 'Suggested mutaba\'at';

  @override
  String get isnadShawahid => 'Suggested shawahid';

  @override
  String get isnadRelations => 'Documented mutaba\'at and shawahid';

  @override
  String get isnadNoGradeNote =>
      'Many or converging routes are not a grading of the hadith. Gradings are quoted from scholars with their references.';

  @override
  String get isnadRationale => 'Why this narrator is the madar';

  @override
  String get isnadCriticQuote => 'Critic\'s words as in the source';

  @override
  String get isnadStatusDraft => 'Draft';

  @override
  String get isnadStatusInReview => 'In review';

  @override
  String get isnadStatusApproved => 'Approved';

  @override
  String get isnadStatusRejected => 'Rejected';

  @override
  String get isnadProvTransmitted => 'Transmitted';

  @override
  String get isnadProvAutomated => 'Automated';

  @override
  String get isnadProvEditorial => 'Editorial';

  @override
  String get isnadSubmit => 'Send for review';

  @override
  String get isnadShaykhs => 'Teachers in the isnads';

  @override
  String get isnadStudents => 'Students in the isnads';

  @override
  String get isnadBio => 'Biography';

  @override
  String get isnadKunya => 'Kunya';

  @override
  String get isnadNisba => 'Nisba';

  @override
  String get isnadTabaqa => 'Tabaqa';

  @override
  String get isnadDeathAh => 'Death year (AH)';

  @override
  String get isnadName => 'Name';

  @override
  String get isnadHadithTitle => 'Title';

  @override
  String get isnadMatn => 'Matn as in the source';

  @override
  String get isnadRouteMatn => 'Wording of this route';

  @override
  String get isnadSourceTitle => 'Book title';

  @override
  String get isnadAuthor => 'Author';

  @override
  String get isnadPublisher => 'Publisher';

  @override
  String get isnadSource => 'Source';

  @override
  String get isnadNoSources => 'Add a source first';

  @override
  String get isnadSuggestChain => 'Suggest narrator split';

  @override
  String get isnadSuggestNote =>
      'An automated suggestion from transmission words. Review each link, then link it to a narrator identity or leave it unlinked.';

  @override
  String get isnadAddLink => 'Add link';

  @override
  String get isnadForm => 'Transmission form';

  @override
  String get isnadLinkNarrator => 'Link to a narrator';

  @override
  String get isnadUnlink => 'Unlink';

  @override
  String get isnadRemove => 'Remove';

  @override
  String get isnadChooseNarrator => 'Choose a narrator';

  @override
  String get isnadSave => 'Save';

  @override
  String get isnadRequired => 'Required';

  @override
  String get isnadSaved => 'Saved as draft';

  @override
  String get isnadBioNeedsSource => 'A biography needs its source';

  @override
  String isnadSaveFailed(String error) {
    return 'Could not save: $error';
  }

  @override
  String get isnadSelectedShared => 'Shared by the selected routes';

  @override
  String get isnadPairHadiths =>
      'Hadiths with a direct transmission between them';

  @override
  String get isnadOpenNarrator => 'Narrator page';

  @override
  String get isnadHadithsAsNarrator => 'His hadiths';

  @override
  String get isnadHadithsAsSahabi => 'His hadiths at the end of the isnad';

  @override
  String get isnadHadithsAsMadar => 'Hadiths where he is the madar';

  @override
  String get isnadMergedInto => 'This record was merged into another narrator';

  @override
  String get isnadNone => 'Nothing yet';

  @override
  String get isnadNotFound => 'Record not found';

  @override
  String get accountTitle => 'Account and sync';

  @override
  String get accountSubtitle =>
      'Keep your data in your account and sync it across devices';

  @override
  String get accountLocalOnly =>
      'This build is fully local: your data stays on this device and the app is not connected to a server. Accounts and sync are available in a build configured to connect.';

  @override
  String get accountGuestNote =>
      'You are using the app as a guest. When you sign in or create an account, your current data on this device (bookmarks, notes, plans and isnad drafts) moves to your account, and nothing is lost.';

  @override
  String get accountEmail => 'Email';

  @override
  String get accountPassword => 'Password (at least 8 characters)';

  @override
  String get accountSignIn => 'Sign in';

  @override
  String get accountSignUp => 'Create account';

  @override
  String get accountInvalidInput =>
      'Enter a valid email and a password of at least 8 characters.';

  @override
  String get accountConfirmEmail =>
      'Account created. Open the confirmation email, then sign in.';

  @override
  String get accountOffline =>
      'No internet connection. Your data is saved on the device; sign in when you are back online.';

  @override
  String get accountRejected =>
      'Could not sign in: wrong email or password, or the account is not confirmed.';

  @override
  String get accountFailed => 'Could not reach the server. Try again later.';

  @override
  String get accountSignedIn => 'Signed in';

  @override
  String get accountSyncNow => 'Sync now';

  @override
  String get accountSyncIdle => 'No sync yet in this session';

  @override
  String get accountSyncDone => 'Synced';

  @override
  String get accountSyncOffline =>
      'Offline: changes are saved on the device and sent when you are back online';

  @override
  String get accountSyncFailed =>
      'Sync failed this time; changes are kept and it will retry';

  @override
  String accountSyncCounts(int pushed, int pulled, int pending) {
    return 'Sent $pushed, received $pulled, waiting $pending';
  }

  @override
  String get accountSignOut => 'Sign out';

  @override
  String get accountSignOutNote =>
      'After signing out, your account\'s data stays on the device, isolated from the guest, and returns when you sign in again.';

  @override
  String get isnadImportTitle => 'Import from a file';

  @override
  String get isnadImportIntro =>
      'Paste an import file in the JSON format documented in docs/IMPORT.md. The file is checked first, then saved entirely as drafts or not at all. Nothing is approved here: drafts are reviewed and corrected, then sent for scholarly review.';

  @override
  String get isnadImportPaste => 'Import file text';

  @override
  String get isnadImportCheck => 'Check the file';

  @override
  String get isnadImportReady => 'The file is valid: ready to save as drafts';

  @override
  String get isnadImportBlocked =>
      'The file has errors: nothing will be saved until they are fixed';

  @override
  String isnadImportCounts(
    int sources,
    int narrators,
    int hadiths,
    int isnads,
    int total,
  ) {
    return 'Sources $sources, narrators $narrators, hadiths $hadiths, routes $isnads; total $total';
  }

  @override
  String get isnadImportApply => 'Save as drafts';

  @override
  String isnadImportDone(int n) {
    return 'Saved $n records as drafts. Review them, then send them for review.';
  }

  @override
  String isnadImportFailed(String error) {
    return 'Nothing was saved: $error';
  }

  @override
  String get libTitle => 'Central library';

  @override
  String get libIntro =>
      'One search across the sources of the Islamic sciences. Each source\'s results stay separate, with its state and citation; no text is merged with another.';

  @override
  String get libQuery => 'Search phrase';

  @override
  String get libSearch => 'Search';

  @override
  String get libFilters => 'Filters';

  @override
  String get libFilterScience => 'Science';

  @override
  String get libFilterSourceType => 'Source type';

  @override
  String get libFilterMaterial => 'Material type';

  @override
  String get libFilterDocumentation => 'Documentation level';

  @override
  String get libFilterBook => 'Book';

  @override
  String get libFilterAuthor => 'Author';

  @override
  String get libFilterEdition => 'Edition';

  @override
  String get libFilterDeath => 'Died by year (AH)';

  @override
  String get libSeparateNote =>
      'Results are separated by source. External libraries open in the browser; nothing is copied from them.';

  @override
  String get libFilteredOut => 'No result matches the filters.';

  @override
  String get libOpenSearch => 'Open the site\'s search';

  @override
  String get libOpenSite => 'Open the official site';

  @override
  String get libCopyPhrase => 'Copy the phrase';

  @override
  String get libOpenInApp => 'Open in the app';

  @override
  String get libSelectForCompare => 'Select to compare';

  @override
  String libCompare(int count) {
    return 'Compare $count texts';
  }

  @override
  String get libComparison => 'Comparison';

  @override
  String get libComparisonNote =>
      'Each text as its source gives it. The comparison only shows them; nothing is ranked automatically.';

  @override
  String get libBook => 'Book';

  @override
  String get libAuthor => 'Author';

  @override
  String get libEdition => 'Edition';

  @override
  String get libVolume => 'Volume';

  @override
  String get libPage => 'Page';

  @override
  String get libPosition => 'Position';

  @override
  String get libSourceLink => 'Source link';

  @override
  String get libNotStated => 'Not given by the source';

  @override
  String get libRegistry => 'Library registry';

  @override
  String get libRegistryIntro =>
      'Every source with its documented integration state and the date it was last checked. Connected means a real search has passed.';

  @override
  String libEntries(int count) {
    return '$count entries';
  }

  @override
  String get libLastVerified => 'Last checked';

  @override
  String get libHeldBy => 'Held by:';

  @override
  String get libCatHadith => 'Hadith and Sunnah';

  @override
  String get libCatQuran => 'Quran and tafsir';

  @override
  String get libCatFiqh => 'Fiqh and its principles';

  @override
  String get libCatAqidah => 'Creed and sects';

  @override
  String get libCatRijal => 'Narrators and biographies';

  @override
  String get libCatLugha => 'Arabic language';

  @override
  String get libCatTarikh => 'History and sira';

  @override
  String get libCatManuscripts => 'Manuscripts';

  @override
  String get libCatGeneral => 'General libraries';

  @override
  String get libStatusConnected => 'Connected';

  @override
  String get libStatusNeedsKey => 'Documented API, awaiting a key';

  @override
  String get libStatusMcp => 'Documented MCP';

  @override
  String get libStatusExternal => 'External search link';

  @override
  String get libStatusCatalog => 'Catalog only';

  @override
  String get libStatusRights => 'Needs rights approval';

  @override
  String get libStatusStudy => 'Under study';

  @override
  String get libStateOk => 'Results';

  @override
  String get libStateEmpty => 'No results';

  @override
  String get libStateOffline => 'Offline';

  @override
  String get libStateFailed => 'Search failed';

  @override
  String get libStateTimedOut => 'Timed out';

  @override
  String get libStateNeedsKey => 'Awaiting the server key';

  @override
  String get libStateNeedsAccount => 'Sign in first';

  @override
  String get libStateExternal => 'External link';

  @override
  String get libStateRights => 'Awaiting permission';

  @override
  String get libStateNotLinked => 'Address not verified';

  @override
  String get libProvTransmitted => 'Transmitted';

  @override
  String get libProvUser => 'User-documented';

  @override
  String get libProvAutomated => 'Automated';

  @override
  String get libDocVerified => 'Verified text';

  @override
  String get libDocApproved => 'Approved';

  @override
  String get libDocDraft => 'Draft';

  @override
  String get libDocProvider => 'Provider text';

  @override
  String get libMatAyah => 'Ayah';

  @override
  String get libMatHadith => 'Hadith';

  @override
  String get libMatNarrator => 'Narrator';

  @override
  String get libMatCritic => 'Critic\'s statement';

  @override
  String get libMatBook => 'Book';

  @override
  String get libMatOther => 'Other';

  @override
  String get libProvBundled => 'Bundled';

  @override
  String get libProvLocal => 'Local';

  @override
  String get libProvApi => 'API';

  @override
  String get libProvWebsite => 'Website';

  @override
  String get libProvCatalog => 'Catalog';

  @override
  String get libHadithLinks => 'Hadith in the library';

  @override
  String get libSearchLibraries => 'Search the libraries';

  @override
  String get libRoutes => 'Routes and their sources';

  @override
  String get libNarratorsAndCritics => 'Narrators and critics\' statements';

  @override
  String get libHadithWorks => 'Takhrij, ilal, commentaries and terminology';

  @override
  String get libNoneDocumented => 'Nothing documented yet.';

  @override
  String get libAyahLinks => 'This ayah in the library';

  @override
  String get libAyahLinksNote =>
      'Hadiths a source links to this ayah, and tafsir, asbab al-nuzul and qiraat libraries. No tafsir text is shown until a licensed one exists.';

  @override
  String get fiqhTitle => 'Fiqh issues encyclopedia';

  @override
  String get fiqhCardDesc =>
      'Issues with the positions of schools and scholars and their evidence, each with its quoted text and source.';

  @override
  String get fiqhNotice =>
      'Transmitted material with its sources, for study and comparison. It is not a fatwa or an approved ruling for any case.';

  @override
  String get fiqhEmpty =>
      'No issues yet. Add an issue with its source, or import a documented file.';

  @override
  String get fiqhSearchIssues => 'Search issues';

  @override
  String get fiqhSearchPositions => 'Search positions';

  @override
  String get fiqhAllChapters => 'All chapters';

  @override
  String get fiqhNewIssue => 'New issue';

  @override
  String get fiqhEditIssue => 'Edit issue';

  @override
  String get fiqhIssueTitle => 'Issue title';

  @override
  String get fiqhDescription => 'Description';

  @override
  String get fiqhChapter => 'Chapter';

  @override
  String get fiqhTopic => 'Topic';

  @override
  String get fiqhClassification => 'Classification';

  @override
  String get fiqhKeywords => 'Keywords';

  @override
  String get fiqhPositions => 'Positions';

  @override
  String get fiqhNoPositions => 'No documented positions for this issue yet.';

  @override
  String get fiqhAddPosition => 'Add position';

  @override
  String get fiqhSchool => 'School';

  @override
  String get fiqhScholar => 'Scholar';

  @override
  String get fiqhNoSchool => 'Scholar outside the schools';

  @override
  String get fiqhOtherSchool => 'Other school (lowercase Latin key)';

  @override
  String get fiqhSpeakerRequired => 'Name the school or the scholar';

  @override
  String get fiqhPositionText => 'The position as the source states it';

  @override
  String get fiqhInternalNote => 'Riwayah or wajh within the school';

  @override
  String get fiqhLayerQuoted => 'Quoted text';

  @override
  String get fiqhLayerEvidence => 'Evidence';

  @override
  String get fiqhLayerIstidlal => 'Transmitted reasoning';

  @override
  String get fiqhLayerAnalysis => 'Scholarly analysis';

  @override
  String get fiqhLayerTarjih => 'Editor\'s tarjih';

  @override
  String get fiqhEditorialLabel =>
      'Labelled human editing, not part of the transmitted texts.';

  @override
  String get fiqhAddEvidence => 'Add evidence';

  @override
  String get fiqhEvidenceKind => 'Evidence type';

  @override
  String get fiqhKindQuran => 'Ayah';

  @override
  String get fiqhKindHadith => 'Hadith';

  @override
  String get fiqhKindIjma => 'Ijma';

  @override
  String get fiqhKindQiyas => 'Qiyas';

  @override
  String get fiqhKindOther => 'Other evidence';

  @override
  String get fiqhAyahKey => 'Ayah (surah:ayah)';

  @override
  String get fiqhAyahInvalid => 'No such ayah';

  @override
  String get fiqhHadith => 'Hadith';

  @override
  String get fiqhNoHadiths => 'No hadiths in the isnad tree yet';

  @override
  String get fiqhEvidenceText => 'The evidence as the source transmits it';

  @override
  String get fiqhTakhrij => 'Takhrij';

  @override
  String get fiqhNotes => 'Scholarly note';

  @override
  String get fiqhForPosition => 'For the position';

  @override
  String get fiqhGeneralEvidence => 'Evidence for the issue as a whole';

  @override
  String get fiqhAddNote => 'Add analysis or tarjih';

  @override
  String get fiqhNoteKind => 'Editing type';

  @override
  String get fiqhNoteBody => 'Text';

  @override
  String get fiqhTarjihHidden =>
      'A tarjih is shown to readers only once a sharia approver approves it.';

  @override
  String get fiqhOpenAyah => 'The ayah and its tafsir';

  @override
  String get fiqhOpenHadith => 'The hadith and its isnads';

  @override
  String get fiqhOpenSource => 'Original source in the library';

  @override
  String get fiqhFiqhLibraries => 'Fiqh libraries';

  @override
  String get fiqhCompare => 'Compare positions';

  @override
  String get fiqhCompareNote =>
      'Each position in its own column with its text and source, not merged and not ranked.';

  @override
  String get fiqhFavorite => 'Favorite';

  @override
  String get fiqhSubmitIssue => 'Submit the issue and its positions for review';

  @override
  String get fiqhBabTaharah => 'Purification';

  @override
  String get fiqhBabSalah => 'Prayer';

  @override
  String get fiqhBabJanaiz => 'Funerals';

  @override
  String get fiqhBabZakah => 'Zakah';

  @override
  String get fiqhBabSiyam => 'Fasting';

  @override
  String get fiqhBabHajj => 'Hajj';

  @override
  String get fiqhBabMuamalat => 'Transactions';

  @override
  String get fiqhBabNikah => 'Marriage';

  @override
  String get fiqhBabTalaq => 'Divorce';

  @override
  String get fiqhBabJinayat => 'Offences against persons';

  @override
  String get fiqhBabHudud => 'Hudud';

  @override
  String get fiqhBabAqdiyah => 'Judiciary';

  @override
  String get fiqhBabAtimah => 'Foods';

  @override
  String get fiqhBabAyman => 'Oaths and vows';

  @override
  String get fiqhBabFaraid => 'Inheritance';

  @override
  String get fiqhBabOther => 'Other';

  @override
  String get fiqhSchoolHanafi => 'Hanafi';

  @override
  String get fiqhSchoolMaliki => 'Maliki';

  @override
  String get fiqhSchoolShafii => 'Shafi\'i';

  @override
  String get fiqhSchoolHanbali => 'Hanbali';

  @override
  String get libMatFiqh => 'Fiqh position';

  @override
  String fiqhChapterCount(int count) {
    return '$count issues';
  }

  @override
  String fiqhPendingTarjih(int count) {
    return 'Your tarjih awaiting approval: $count';
  }

  @override
  String get fiqhCitingIssues => 'Fiqh issues citing this';

  @override
  String get reviewTitle => 'Review queue';

  @override
  String get reviewEntry => 'Review queue';

  @override
  String get reviewEntrySubtitle => 'Scholarly content submitted for review';

  @override
  String get reviewNoCloud => 'Review needs a signed-in cloud account.';

  @override
  String get reviewNoRole =>
      'Your account has no reviewer or approver role. Roles are granted on the server only.';

  @override
  String get reviewEmpty => 'Nothing is in review right now.';

  @override
  String get reviewLoadFailed =>
      'Could not load the review queue. Check the connection and try again.';

  @override
  String get reviewReviewerNotice =>
      'You are a reviewer: you can read what is in review; the sharia approver decides.';

  @override
  String get reviewServerNotice =>
      'The server rules on and logs every decision. Do not approve what lacks a documented source, or what you wrote yourself.';

  @override
  String get reviewApprove => 'Approve';

  @override
  String get reviewReject => 'Reject';

  @override
  String get reviewCancel => 'Cancel';

  @override
  String get reviewRefresh => 'Refresh';

  @override
  String get reviewConfirmApprove =>
      'Approve this record? All readers will see it after sync.';

  @override
  String get reviewConfirmReject => 'Return this record to its author?';

  @override
  String get reviewDone => 'Decision recorded.';

  @override
  String get reviewOffline => 'No connection. The decision was not recorded.';

  @override
  String reviewRefused(String reason) {
    return 'The server refused the decision: $reason';
  }

  @override
  String reviewEntity(String entity) {
    String _temp0 = intl.Intl.selectLogic(entity, {
      'scholarly_sources': 'Source',
      'narrators': 'Narrator',
      'hadiths': 'Hadith',
      'isnads': 'Route',
      'madars': 'Madar',
      'hadith_relations': 'Hadith relation',
      'critic_statements': 'Critic statement',
      'narrator_links': 'Shaykh–student link',
      'ayah_hadith_links': 'Ayah–hadith link',
      'fiqh_issues': 'Fiqh issue',
      'fiqh_positions': 'Fiqh position',
      'fiqh_evidences': 'Evidence',
      'fiqh_editorial_notes': 'Scholarly editing',
      'other': '$entity',
    });
    return '$_temp0';
  }

  @override
  String get reviewTabQueue => 'In review';

  @override
  String get reviewTabLog => 'Decision log';

  @override
  String get reviewLogEmpty => 'No entries in the log yet.';

  @override
  String get reviewLogMore => 'Load more';

  @override
  String reviewAction(String action) {
    String _temp0 = intl.Intl.selectLogic(action, {
      'approve': 'Approve',
      'reject': 'Reject',
      'withdraw': 'Withdraw approval',
      'create': 'Create',
      'update': 'Edit',
      'submit': 'Submit for review',
      'return_to_draft': 'Back to draft',
      'delete': 'Delete',
      'edit_chain': 'Edit chain',
      'merge': 'Merge narrators',
      'relink_after_merge': 'Relink after merge',
      'other': '$action',
    });
    return '$_temp0';
  }

  @override
  String isnadSelectRoute(int n) {
    return 'Select route $n for comparison';
  }
}
