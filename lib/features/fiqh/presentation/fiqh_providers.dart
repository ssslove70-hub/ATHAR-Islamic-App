import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/data/data_providers.dart';
import '../../../core/data/user_data.dart';
import '../../../core/database/athar_database.dart';
import '../../isnad/data/isnad_repository.dart';
import '../../isnad/presentation/isnad_providers.dart';

// كل قراءة تتبع isnadRefreshProvider: محررات الموسوعة تزيده بعد كل حفظ.

final fiqhChaptersProvider = FutureProvider<Map<String, int>>((ref) async {
  ref.watch(isnadRefreshProvider);
  return (await ref.watch(fiqhRepositoryProvider.future)).chapters();
}, retry: (_, _) => null);

typedef FiqhIssueQuery = ({String? chapter, String query});

final fiqhIssuesProvider =
    FutureProvider.family<List<FiqhIssue>, FiqhIssueQuery>((ref, q) async {
      ref.watch(isnadRefreshProvider);
      final repo = await ref.watch(fiqhRepositoryProvider.future);
      return repo.issues(chapter: q.chapter, query: q.query);
    }, retry: (_, _) => null);

/// نتيجة البحث في الأقوال، مع عنوان مسألة كل قول.
typedef FiqhPositionHit = ({FiqhPosition position, FiqhIssue issue});

final fiqhPositionSearchProvider =
    FutureProvider.family<List<FiqhPositionHit>, String>((ref, q) async {
      ref.watch(isnadRefreshProvider);
      if (q.trim().isEmpty) return const [];
      final repo = await ref.watch(fiqhRepositoryProvider.future);
      return [
        for (final p in await repo.searchPositions(q))
          if (await repo.issue(p.issueId) case final i?)
            (position: p, issue: i),
      ];
    }, retry: (_, _) => null);

final fiqhIssueViewProvider = FutureProvider.family<FiqhIssueView?, String>((
  ref,
  id,
) async {
  ref.watch(isnadRefreshProvider);
  return (await ref.watch(fiqhRepositoryProvider.future)).issueView(id);
}, retry: (_, _) => null);

final fiqhPendingTarjihProvider = FutureProvider.family<int, String>((
  ref,
  id,
) async {
  ref.watch(isnadRefreshProvider);
  final repo = await ref.watch(fiqhRepositoryProvider.future);
  return (await repo.myPendingTarjih(id)).length;
}, retry: (_, _) => null);

/// الأحاديث الظاهرة للمستخدم في شجرة الأسانيد، لاختيار دليل حديثي.
final fiqhHadithChoicesProvider = FutureProvider<List<Hadith>>((ref) async {
  ref.watch(isnadRefreshProvider);
  return (await ref.watch(fiqhRepositoryProvider.future)).allHadiths();
}, retry: (_, _) => null);

/// المسائل التي يُستدل فيها بآية أو بحديث (الربط العكسي من القرآن والحديث).
final fiqhIssuesCitingProvider =
    FutureProvider.family<
      List<FiqhIssue>,
      ({String? ayahKey, String? hadithId})
    >((ref, q) async {
      ref.watch(isnadRefreshProvider);
      final repo = await ref.watch(fiqhRepositoryProvider.future);
      return repo.issuesCiting(ayahKey: q.ayahKey, hadithId: q.hadithId);
    }, retry: (_, _) => null);

ContentRef fiqhIssueRef(String id) => ContentRef(RefType.fiqhIssue, id);

final fiqhFavoriteProvider = FutureProvider.family<bool, String>((
  ref,
  id,
) async {
  ref.watch(isnadRefreshProvider);
  final favs = await ref.watch(favoritesRepositoryProvider.future);
  return favs.contains(fiqhIssueRef(id));
}, retry: (_, _) => null);
