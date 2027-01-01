import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../auth/auth_gateway.dart';
import '../database/database_provider.dart';
import 'notes_repository.dart';
import 'reading_position_repository.dart';
import 'ref_collection_repository.dart';
import 'user_plans_repository.dart';

/// بوابة المصادقة. اليوم ضيف محلي فقط؛ تُستبدل بمحوّل مزود خارجي لاحقًا.
final authGatewayProvider = FutureProvider<AuthGateway>((ref) async {
  final auth = await LocalGuestAuth.open(ref.watch(atharDatabaseProvider));
  ref.onDispose(auth.dispose);
  return auth;
}, retry: (_, _) => null);

/// معرّف صاحب البيانات الحالي. كل مستودع يُبنى عليه، فيتغير بتغيره.
final currentOwnerIdProvider = FutureProvider<String>(
  (ref) async => (await ref.watch(authGatewayProvider.future)).currentUser.id,
  retry: (_, _) => null,
);

final bookmarksRepositoryProvider = FutureProvider<RefCollectionRepository>(
  (ref) async => RefCollectionRepository.bookmarks(
    ref.watch(atharDatabaseProvider),
    await ref.watch(currentOwnerIdProvider.future),
  ),
  retry: (_, _) => null,
);

final favoritesRepositoryProvider = FutureProvider<RefCollectionRepository>(
  (ref) async => RefCollectionRepository.favorites(
    ref.watch(atharDatabaseProvider),
    await ref.watch(currentOwnerIdProvider.future),
  ),
  retry: (_, _) => null,
);

final notesRepositoryProvider = FutureProvider<NotesRepository>(
  (ref) async => NotesRepository(
    ref.watch(atharDatabaseProvider),
    await ref.watch(currentOwnerIdProvider.future),
  ),
  retry: (_, _) => null,
);

final readingPositionRepositoryProvider =
    FutureProvider<ReadingPositionRepository>(
      (ref) async => ReadingPositionRepository(
        ref.watch(atharDatabaseProvider),
        await ref.watch(currentOwnerIdProvider.future),
      ),
      retry: (_, _) => null,
    );

final userPlansRepositoryProvider = FutureProvider<UserPlansRepository>(
  (ref) async => UserPlansRepository(
    ref.watch(atharDatabaseProvider),
    await ref.watch(currentOwnerIdProvider.future),
  ),
  retry: (_, _) => null,
);
