import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:supabase/supabase.dart';

import '../auth/auth_gateway.dart';
import '../cloud/cloud_auth.dart';
import '../cloud/cloud_config.dart';
import '../database/database_provider.dart';
import 'notes_repository.dart';
import 'reading_position_repository.dart';
import 'ref_collection_repository.dart';
import 'user_plans_repository.dart';

/// إعداد Supabase من `--dart-define`. يُستبدل في الاختبارات.
final cloudConfigProvider = Provider<CloudConfig>(
  (_) => CloudConfig.fromEnvironment,
);

/// بوابة المصادقة: حساب Supabase فوق الضيف المحلي إن أُعد المشروع عند البناء،
/// وإلا الضيف المحلي وحده (التطبيق محلي بالكامل).
final authGatewayProvider = FutureProvider<AuthGateway>((ref) async {
  final db = ref.watch(atharDatabaseProvider);
  final config = ref.watch(cloudConfigProvider);
  if (config.isConfigured) {
    final client = SupabaseClient(
      config.url,
      config.anonKey,
      // التجديد عند المزامنة فقط (CloudAuth.ensureFreshSession)، لا بمؤقت.
      authOptions: const AuthClientOptions(
        autoRefreshToken: false,
        authFlowType: AuthFlowType.implicit,
      ),
    );
    final auth = await CloudAuth.open(db, client);
    ref.onDispose(auth.dispose);
    return auth;
  }
  final auth = await LocalGuestAuth.open(db);
  ref.onDispose(auth.dispose);
  return auth;
}, retry: (_, _) => null);

/// معرّف صاحب البيانات الحالي. كل مستودع يُبنى عليه، فيتغير بتغيره: الدخول
/// والخروج يعيدان بناء المستودعات على صاحبها الجديد.
final currentOwnerIdProvider = FutureProvider<String>((ref) async {
  final auth = await ref.watch(authGatewayProvider.future);
  final sub = auth.userChanges.listen((_) => ref.invalidateSelf());
  ref.onDispose(sub.cancel);
  return auth.currentUser.id;
}, retry: (_, _) => null);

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
