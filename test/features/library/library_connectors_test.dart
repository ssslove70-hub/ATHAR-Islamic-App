import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:athar/core/database/athar_database.dart';
import 'package:athar/features/isnad/data/isnad_repository.dart';
import 'package:athar/features/isnad/domain/isnad_chain.dart';
import 'package:athar/features/library/connectors/library_connector.dart';
import 'package:athar/features/library/connectors/local_isnad_connector.dart';
import 'package:athar/features/library/connectors/relay_connector.dart';
import 'package:athar/features/library/connectors/tanzil_connector.dart';
import 'package:athar/features/library/domain/library_registry.dart';
import 'package:athar/features/library/domain/library_search.dart';
import 'package:athar/features/library/domain/library_source.dart';
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:supabase/supabase.dart';

import '../../helpers/test_app.dart';

class _FakeRelay implements LibraryRelayClient {
  _FakeRelay(this.answer);
  final FutureOr<Map<String, Object?>> Function() answer;
  final calls = <(String, String)>[];

  @override
  Future<Map<String, Object?>> search(String provider, String query) async {
    calls.add((provider, query));
    return answer();
  }
}

class _Throws implements LibraryConnector {
  @override
  String get sourceId => 'shamela';
  @override
  Future<ConnectorOutcome> search(LibraryQuery query) =>
      Future.error(StateError('boom'));
}

class _Hangs implements LibraryConnector {
  @override
  String get sourceId => 'dorar';
  @override
  Future<ConnectorOutcome> search(LibraryQuery query) =>
      Completer<ConnectorOutcome>().future;
}

void main() {
  group('Tanzil connector (bundled text)', () {
    final quran = tanzilFromFiles();
    final c = TanzilConnector(() async => quran);

    test('finds ayahs and returns their text byte for byte', () async {
      final out = await c.search(const LibraryQuery('الرحمن الرحيم'));
      expect(out.state, SourceState.ok);
      expect(out.hits, isNotEmpty);
      for (final h in out.hits) {
        final p = h.position!.split(':').map(int.parse).toList();
        final ayah = quran.ayahs.firstWhere(
          (a) => a.surah == p[0] && a.number == p[1],
        );
        expect(h.excerpt, ayah.text, reason: 'verbatim Tanzil text');
        expect(h.provenance, HitProvenance.transmitted);
        expect(h.documentation, DocumentationLevel.verifiedText);
        expect(h.uri.toString(), 'https://tanzil.net');
      }
      expect(out.hits.map((h) => h.position), contains('1:3'));
    });

    test('an empty or unmatched query returns empty, not an error', () async {
      expect(
        (await c.search(const LibraryQuery('  '))).state,
        SourceState.empty,
      );
      expect(
        (await c.search(const LibraryQuery('zzzz'))).state,
        SourceState.empty,
      );
    });
  });

  group('Local isnad connector', () {
    late AtharDatabase db;
    late IsnadRepository repo;
    setUp(() {
      db = AtharDatabase(NativeDatabase.memory());
      repo = IsnadRepository(db, 'owner-lib');
    });
    tearDown(() => db.close());

    test(
      'matn, narrators and critic statements, each with its source',
      () async {
        final src = await repo.addSource(
          title: 'مصدر اختبار',
          edition: 'طبعة اختبار',
        );
        final n = await repo.addNarrator(
          name: 'راوي اختبار',
          bio: 'ترجمة اختبار',
          bioSource: Citation(src.id, volume: '2', page: '7'),
        );
        await repo.addCriticStatement(
          narratorId: n.id,
          critic: 'ناقد اختبار',
          statement: 'قول اختبار',
          citation: Citation(src.id, page: '9'),
        );
        final h = await repo.addHadith(
          title: 'حديث اختبار',
          matn: 'نص اختبار فريد',
        );
        await repo.addIsnad(
          hadithId: h.id,
          citation: Citation(src.id, page: '1'),
          rawText: 'حدثنا راوي اختبار',
          chain: [
            ChainLink(name: 'راوي اختبار', form: 'حدثنا', narratorId: n.id),
          ],
        );
        final c = LocalIsnadConnector(() async => repo);

        final byMatn = await c.search(const LibraryQuery('اختبار فريد'));
        expect(byMatn.hits.single.material, MaterialType.hadith);
        expect(byMatn.hits.single.excerpt, 'نص اختبار فريد');
        expect(byMatn.hits.single.documentation, DocumentationLevel.draft);

        final byName = await c.search(const LibraryQuery('راوي اختبار'));
        final narrator = byName.hits.firstWhere(
          (x) => x.material == MaterialType.narrator,
        );
        expect(
          (narrator.work, narrator.edition, narrator.position),
          ('مصدر اختبار', 'طبعة اختبار', '2/7'),
        );
        final critic = byName.hits.firstWhere(
          (x) => x.material == MaterialType.criticStatement,
        );
        expect(critic.excerpt, 'ناقد اختبار: قول اختبار');
        expect(critic.provenance, HitProvenance.transmitted);
        expect(critic.position, '9');
      },
    );
  });

  group('Relay connector (documented APIs through the server)', () {
    RelayConnector qf(LibraryRelayClient r) => RelayConnector(
      sourceId: 'quran-foundation',
      provider: 'quran-foundation',
      relay: r,
      work: 'Quran Foundation',
    );

    test('provider text is shown unchanged and attributed', () async {
      final relay = _FakeRelay(
        () => {
          'hits': [
            {
              'text': 'ٱلرَّحْمَـٰنِ ٱلرَّحِيمِ',
              'position': '1:3',
              'type': 'ayah',
              'url': 'https://quran.com/1/3',
            },
            {'text': ''},
          ],
        },
      );
      final out = await qf(relay).search(const LibraryQuery(' الرحمن '));
      expect(relay.calls.single, ('quran-foundation', 'الرحمن'));
      expect(out.state, SourceState.ok);
      expect(out.hits.single.excerpt, 'ٱلرَّحْمَـٰنِ ٱلرَّحِيمِ');
      expect(out.hits.single.documentation, DocumentationLevel.providerText);
      expect(out.hits.single.uri.toString(), 'https://quran.com/1/3');
    });

    test(
      'no server, no key, no account, offline and rejection each have a state',
      () async {
        for (final (f, s) in [
          (RelayFailure.notConfigured, SourceState.needsKey),
          (RelayFailure.needsKey, SourceState.needsKey),
          (RelayFailure.needsAccount, SourceState.needsAccount),
          (RelayFailure.offline, SourceState.offline),
          (RelayFailure.rejected, SourceState.failed),
        ]) {
          final out = await qf(_FakeRelay(() => throw RelayException(f)))
              .search(const LibraryQuery('a'));
          expect(out.state, s, reason: f.name);
          expect(out.hits, isEmpty);
        }
      },
    );

    test('the Supabase relay client: none configured, then a real HTTP 503 needs_key', () async {
      await expectLater(
        SupabaseLibraryRelay(null).search('quran-foundation', 'a'),
        throwsA(
          isA<RelayException>().having(
            (e) => e.failure,
            'f',
            RelayFailure.notConfigured,
          ),
        ),
      );
      final server = await HttpServer.bind(InternetAddress.loopbackIPv4, 0);
      addTearDown(() => server.close(force: true));
      server.listen((req) async {
        if (req.uri.path.endsWith('/functions/v1/library-relay')) {
          req.response
            ..statusCode = 503
            ..headers.contentType = ContentType.json
            ..write('{"code":"needs_key"}');
        } else {
          req.response.statusCode = 404;
        }
        await req.response.close();
      });
      final client = SupabaseClient(
        'http://127.0.0.1:${server.port}',
        'test-key',
      );
      await client.auth.setInitialSession(
        '{"access_token":"${_jwt()}","token_type":"bearer","expires_in":3600,'
        '"refresh_token":"r","user":{"id":"u","aud":"authenticated","app_metadata":{},'
        '"user_metadata":{},"created_at":"2027-01-01T00:00:00Z"}}',
      );
      await expectLater(
        SupabaseLibraryRelay(client).search('quran-foundation', 'a'),
        throwsA(
          isA<RelayException>().having(
            (e) => e.failure,
            'f',
            RelayFailure.needsKey,
          ),
        ),
      );
      await client.dispose();
    });
  });

  group('External links and the engine', () {
    test('verified templates carry the phrase; others open the official page', () async {
      final shamela = await ExternalLinkConnector(librarySource('shamela')!)
          .search(const LibraryQuery('إنما الأعمال'));
      expect(shamela.state, SourceState.externalOnly);
      expect(
        shamela.link.toString(),
        'https://shamela.ws/search?q=${Uri.encodeQueryComponent('إنما الأعمال')}',
      );
      final dorar = await ExternalLinkConnector(librarySource('dorar')!)
          .search(const LibraryQuery('إنما الأعمال'));
      expect(dorar.link.toString(), 'https://dorar.net');
      final alifta = await ExternalLinkConnector(
        librarySource('alifta-sunnah')!,
      ).search(const LibraryQuery('a'));
      expect(alifta.state, SourceState.needsRights);
      final hadith = await ExternalLinkConnector(
        librarySource('hadith-independent')!,
      ).search(const LibraryQuery('a'));
      expect((hadith.state, hadith.link), (SourceState.notLinked, null));
    });

    test('one failing and one hanging source do not stop the others', () async {
      final engine = LibrarySearchEngine([
        _Throws(),
        _Hangs(),
        TanzilConnector(() async => tanzilFromFiles()),
        ExternalLinkConnector(librarySource('turath')!),
      ], timeout: const Duration(milliseconds: 200));
      final out = {
        for (final o in await engine.search(const LibraryQuery('الرحمن')))
          o.sourceId: o,
      };
      expect(out['shamela']!.state, SourceState.failed);
      expect(out['dorar']!.state, SourceState.timedOut);
      expect(out['tanzil']!.state, SourceState.ok);
      expect(out['turath']!.state, SourceState.externalOnly);
    });

    test('a science filter limits the sources searched', () async {
      final engine = LibrarySearchEngine(connectorsFor(libraryRegistry, {}));
      final ids = (await engine.search(
        const LibraryQuery('a', categories: {LibraryCategory.fiqh}),
      )).map((o) => o.sourceId).toSet();
      expect(ids, containsAll(['dorar', 'islamweb', 'iifa']));
      expect(ids, isNot(contains('quran-com')));
      expect(ids, isNot(contains('tanzil')));
    });
  });
}

/// رمز JWT غير موقع يكفي ليقرأ العميل صلاحيته محليًا (للاختبار فقط).
String _jwt() {
  String b(String s) => base64Url.encode(utf8.encode(s)).replaceAll('=', '');
  final exp =
      DateTime.now().add(const Duration(hours: 1)).millisecondsSinceEpoch ~/
      1000;
  return '${b('{"alg":"HS256","typ":"JWT"}')}.${b('{"sub":"u","exp":$exp,"role":"authenticated"}')}.sig';
}
