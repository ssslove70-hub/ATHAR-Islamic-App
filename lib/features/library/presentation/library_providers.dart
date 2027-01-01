import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/cloud/cloud_auth.dart';
import '../../../core/data/data_providers.dart';
import '../../isnad/presentation/isnad_providers.dart';
import '../../quran/presentation/quran_providers.dart';
import '../connectors/fiqh_connector.dart';
import '../connectors/library_connector.dart';
import '../connectors/local_isnad_connector.dart';
import '../connectors/relay_connector.dart';
import '../connectors/tanzil_connector.dart';
import '../domain/library_registry.dart';

/// وسيط المكتبات: عميل Supabase عند إعداد الخادم، وإلا لا شيء (needsKey).
final libraryRelayProvider = FutureProvider<LibraryRelayClient>((ref) async {
  final auth = await ref.watch(authGatewayProvider.future);
  return SupabaseLibraryRelay(auth is CloudAuth ? auth.client : null);
}, retry: (_, _) => null);

/// محرك البحث بكل موصلات السجل. قابل للاستبدال في الاختبارات.
final librarySearchEngineProvider = FutureProvider<LibrarySearchEngine>((
  ref,
) async {
  final relay = await ref.watch(libraryRelayProvider.future);
  return LibrarySearchEngine(
    connectorsFor(libraryRegistry, {
      'tanzil': TanzilConnector(() => ref.read(quranTextProvider.future)),
      'local-isnad': LocalIsnadConnector(
        () => ref.read(isnadRepositoryProvider.future),
      ),
      'fiqh-local': FiqhConnector(
        () => ref.read(fiqhRepositoryProvider.future),
      ),
      'quran-foundation': RelayConnector(
        sourceId: 'quran-foundation',
        provider: 'quran-foundation',
        relay: relay,
        work: 'Quran Foundation',
      ),
      'sunnah-com': RelayConnector(
        sourceId: 'sunnah-com',
        provider: 'sunnah-com',
        relay: relay,
        work: 'Sunnah.com',
      ),
    }),
  );
}, retry: (_, _) => null);
