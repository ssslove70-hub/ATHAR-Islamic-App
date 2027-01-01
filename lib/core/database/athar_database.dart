import 'package:drift/drift.dart';

import '../../features/fiqh/data/fiqh_tables.dart';
import '../../features/isnad/data/isnad_tables.dart';
import '../../features/tasbeeh/data/tasbeeh_tables.dart';
import 'user_data_tables.dart';
import 'user_settings_table.dart';

part 'athar_database.g.dart';

/// قاعدة البيانات المحلية لأثر (Drift / SQLite). تعمل دون إنترنت ودون حساب.
///
/// الإصدارات:
/// - 1: المسبحة و`user_settings`.
/// - 2: بيانات المستخدم القابلة للمزامنة و`sync_outbox`. إضافة فقط: جداول
///   الإصدار 1 لا تتغير.
/// - 3: شجرة الأسانيد ومداراتها. إضافة فقط.
///
/// كل خطوة ترقية قابلة للتكرار (docs/DATABASE.md §5).
@DriftDatabase(
  tables: [
    TasbeehSessions,
    TasbeehDayCounts,
    UserSettings,
    Bookmarks,
    Favorites,
    Notes,
    ReadingPositions,
    UserPlans,
    SyncOutbox,
    ScholarlySources,
    Narrators,
    Hadiths,
    Isnads,
    IsnadPositions,
    Madars,
    HadithRelations,
    ScholarlyRevisions,
    CriticStatements,
    NarratorLinks,
    AyahHadithLinks,
    FiqhIssues,
    FiqhPositions,
    FiqhEvidences,
    FiqhEditorialNotes,
  ],
)
class AtharDatabase extends _$AtharDatabase {
  AtharDatabase(super.executor);

  @override
  int get schemaVersion => 6;

  @override
  MigrationStrategy get migration => MigrationStrategy(
    onCreate: (m) => m.createAll(),
    onUpgrade: (m, from, to) async {
      // قاعدة من إصدار أحدث (بعد الرجوع إلى نسخة أقدم من التطبيق): لا يُحذف
      // ولا يُعدَّل شيء. الإصدارات إضافية فقط، فجداول هذا الإصدار موجودة.
      if (from > to) return;
      if (from < 2) {
        for (final TableInfo<Table, Object?> table in [
          bookmarks,
          favorites,
          notes,
          readingPositions,
          userPlans,
          syncOutbox,
        ]) {
          await m.createTable(table);
        }
        for (final index in [
          bookmarksOwnerRef,
          favoritesOwnerRef,
          notesOwnerRef,
          readingPositionsOwnerScope,
          userPlansOwner,
          syncOutboxDue,
        ]) {
          await m.createIndex(index);
        }
      }
      if (from < 3) {
        for (final TableInfo<Table, Object?> table in [
          scholarlySources,
          narrators,
          hadiths,
          isnads,
          isnadPositions,
          madars,
          hadithRelations,
          scholarlyRevisions,
        ]) {
          await m.createTable(table);
        }
        for (final index in [
          scholarlySourcesSearch,
          narratorsSearch,
          hadithsSearch,
          isnadsHadith,
          isnadPositionsNarrator,
          isnadPositionsName,
          madarsHadith,
          scholarlyRevisionsRow,
        ]) {
          await m.createIndex(index);
        }
      }
      // v4: أقوال النقاد وروابط الشيوخ والتلاميذ المنقولة. إضافي، وكل خطوة
      // قابلة للتكرار (IF NOT EXISTS).
      if (from < 4) {
        await m.createTable(criticStatements);
        await m.createTable(narratorLinks);
        await m.createIndex(criticStatementsTarget);
        await m.createIndex(narratorLinksPair);
      }
      if (from < 5) {
        await m.createTable(ayahHadithLinks);
        await m.createIndex(ayahHadithLinksAyah);
      }
      // v6: موسوعة المسائل الفقهية (إضافة)، ونوع «fiqh_issue» في المفضلة.
      // SQLite لا يغيّر قيد CHECK، فيُعاد بناء favorites بنقل صفوفه كما هي؛
      // الخطوة قابلة للتكرار بعد الرجوع إلى نسخة أقدم.
      if (from < 6) {
        for (final TableInfo<Table, Object?> table in [
          fiqhIssues,
          fiqhPositions,
          fiqhEvidences,
          fiqhEditorialNotes,
        ]) {
          await m.createTable(table);
        }
        for (final index in [
          fiqhIssuesChapter,
          fiqhPositionsIssue,
          fiqhEvidencesIssue,
          fiqhEditorialNotesIssue,
        ]) {
          await m.createIndex(index);
        }
        await m.alterTable(TableMigration(favorites));
        await m.createIndex(favoritesOwnerRef);
      }
    },
    beforeOpen: (details) async {
      await customStatement('PRAGMA foreign_keys = ON');
    },
  );
}
