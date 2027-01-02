import 'package:athar/core/router/app_routes.dart';
import 'package:athar/features/isnad/presentation/isnad_providers.dart';
import 'package:athar/features/library/connectors/fiqh_connector.dart';
import 'package:athar/features/library/connectors/library_connector.dart';
import 'package:athar/features/library/connectors/tanzil_connector.dart';
import 'package:athar/features/library/domain/library_registry.dart';
import 'package:athar/features/library/domain/library_search.dart';
import 'package:athar/features/library/presentation/library_providers.dart';
import 'package:athar/features/quran/presentation/quran_providers.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:integration_test/integration_test.dart';

import 'helpers/fiqh_ui.dart';
import 'helpers/harness.dart';

/// موصل يفشل دائمًا: لاختبار أن فشل مصدر لا يعطل غيره.
class _Broken implements LibraryConnector {
  const _Broken(this.sourceId);
  @override
  final String sourceId;
  @override
  Future<ConnectorOutcome> search(LibraryQuery query) =>
      Future.error(StateError('connector down (test)'));
}

void main() {
  IntegrationTestWidgetsFlutterBinding.ensureInitialized();

  Finder inSource(String id, Finder f) =>
      find.descendant(of: AppHarness.k('library-source-$id'), matching: f);

  Future<void> search(AppHarness app, String q) async {
    if (find.byKey(const Key('library-query')).evaluate().isEmpty) {
      await app.go(AppRoutes.library);
    }
    await app.enter('library-query', q);
    await app.tester.testTextInput.receiveAction(TextInputAction.search);
    await app.frames();
  }

  testWidgets('search from the UI: grouped by source, then no results', (
    tester,
  ) async {
    final app = AppHarness(tester);
    await app.start();
    await app.addSourceUi('مصدر اختبار');
    await app.addIssueUi('مسألة اختبار للمكتبة');

    await search(app, 'اختبار للمكتبة');
    // المسألة تظهر تحت مصدرها المحلي وحده، لا تحت مصدر آخر.
    await app.until(
      inSource('fiqh-local', find.textContaining('مسألة اختبار')),
    );
    await app.until(inSource('tanzil', find.text('لا نتائج')));
    expect(
      inSource('local-isnad', find.textContaining('مسألة اختبار')),
      findsNothing,
    );
    app.expectHealthy();

    await search(app, 'zzqx-لا-نتيجة');
    await app.until(inSource('fiqh-local', find.text('لا نتائج')));
    await app.until(inSource('tanzil', find.text('لا نتائج')));
    app.expectHealthy();
  });

  testWidgets('one failing connector does not block the others', (
    tester,
  ) async {
    final app = AppHarness(
      tester,
      overrides: [
        librarySearchEngineProvider.overrideWith(
          (ref) async => LibrarySearchEngine(
            connectorsFor(libraryRegistry, {
              'tanzil': TanzilConnector(
                () => ref.read(quranTextProvider.future),
              ),
              'local-isnad': const _Broken('local-isnad'),
              'fiqh-local': FiqhConnector(
                () => ref.read(fiqhRepositoryProvider.future),
              ),
            }),
          ),
        ),
      ],
    );
    await app.start();
    await app.addSourceUi('مصدر اختبار');
    await app.addIssueUi('مسألة اختبار للمكتبة');

    await search(app, 'اختبار للمكتبة');
    await app.until(inSource('local-isnad', find.text('تعذر البحث')));
    await app.until(
      inSource('fiqh-local', find.textContaining('مسألة اختبار')),
    );
    await app.until(inSource('tanzil', find.text('لا نتائج')));
    app.expectHealthy();
  });
}
