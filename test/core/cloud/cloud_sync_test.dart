import 'dart:convert';
import 'dart:io';

import 'package:athar/core/auth/auth_gateway.dart';
import 'package:athar/core/cloud/cloud_auth.dart';
import 'package:athar/core/cloud/cloud_codec.dart';
import 'package:athar/core/cloud/cloud_errors.dart';
import 'package:athar/core/cloud/cloud_sync.dart';
import 'package:athar/core/data/notes_repository.dart';
import 'package:athar/core/data/user_data.dart';
import 'package:athar/core/database/athar_database.dart';
import 'package:athar/core/sync/outbox_processor.dart';
import 'package:athar/features/isnad/data/isnad_repository.dart';
import 'package:athar/features/isnad/domain/isnad_chain.dart';
import 'package:drift/drift.dart' hide isNotNull, isNull;
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:supabase/supabase.dart';

import 'fake_supabase.dart';

const _email = 'user@example.test';
const _password = 'password-123';

SupabaseClient _client(FakeSupabase s) => SupabaseClient(
  s.url,
  'anon-test-key',
  authOptions: const AuthClientOptions(
    autoRefreshToken: false,
    authFlowType: AuthFlowType.implicit,
  ),
);

Future<int> _outbox(AtharDatabase db, {String? owner}) async =>
    (await (db.select(db.syncOutbox)..where(
              (o) => owner == null
                  ? const Constant(true)
                  : o.ownerId.equals(owner),
            ))
            .get())
        .length;

void main() {
  group('CloudCodec', () {
    test('round-trips local rows through the server columns', () {
      final local = {
        'id': 'x',
        'ownerId': 'o',
        'createdAt': DateTime.utc(2030, 1, 2, 3, 4, 5).millisecondsSinceEpoch,
        'updatedAt': DateTime.utc(2030, 1, 2, 3, 4, 6).millisecondsSinceEpoch,
        'deletedAt': null,
        'version': 2,
        'chain': '[{"name":"راوي أ"}]',
        'rawText': 'نص',
      };
      final server = CloudCodec.toServer(SyncEntity.isnads, local);
      expect(server['created_at'], '2030-01-02T03:04:05.000Z');
      expect(server['chain'], [
        {'name': 'راوي أ'},
      ]);
      expect(server['raw_text'], 'نص');
      expect(server.containsKey('server_updated_at'), isFalse);
      final back = CloudCodec.fromServer(SyncEntity.isnads, {
        ...server,
        'created_at': '2030-01-02T03:04:05+00:00',
        'server_updated_at': '2030-01-01T00:00:00Z',
      });
      expect(back['createdAt'], local['createdAt']);
      expect(
        jsonDecode(back['chain'] as String),
        jsonDecode(local['chain'] as String),
      );
      expect(back.containsKey('serverUpdatedAt'), isFalse);
    });

    test('every local column exists in the cloud schema', () async {
      // أعمدة الخادم من ملفات الترحيل نفسها، فيفشل الاختبار إن افترق المخططان.
      final sql = Directory('supabase/migrations')
          .listSync()
          .whereType<File>()
          .where((f) => f.path.endsWith('.sql'))
          .map((f) => f.readAsStringSync())
          .join('\n');
      Set<String> columns(String table) {
        final m = RegExp(
          'create table public\\.$table \\((.*?)\\n\\);',
          dotAll: true,
        ).firstMatch(sql);
        if (m == null) return columns('bookmarks'); // favorites: like bookmarks
        return RegExp(
          r'^\s+([a-z_]+) ',
          multiLine: true,
        ).allMatches(m[1]!).map((c) => c[1]!).toSet();
      }

      final db = AtharDatabase(NativeDatabase.memory());
      addTearDown(db.close);
      final tables = <String, TableInfo<Table, dynamic>>{
        SyncEntity.bookmarks: db.bookmarks,
        SyncEntity.favorites: db.favorites,
        SyncEntity.notes: db.notes,
        SyncEntity.readingPositions: db.readingPositions,
        SyncEntity.userPlans: db.userPlans,
        SyncEntity.scholarlySources: db.scholarlySources,
        SyncEntity.narrators: db.narrators,
        SyncEntity.hadiths: db.hadiths,
        SyncEntity.isnads: db.isnads,
        SyncEntity.madars: db.madars,
        SyncEntity.hadithRelations: db.hadithRelations,
        SyncEntity.criticStatements: db.criticStatements,
        SyncEntity.narratorLinks: db.narratorLinks,
        SyncEntity.ayahHadithLinks: db.ayahHadithLinks,
        SyncEntity.fiqhIssues: db.fiqhIssues,
        SyncEntity.fiqhPositions: db.fiqhPositions,
        SyncEntity.fiqhEvidences: db.fiqhEvidences,
        SyncEntity.fiqhEditorialNotes: db.fiqhEditorialNotes,
        SyncEntity.scholarlyRevisions: db.scholarlyRevisions,
      };
      expect(tables.keys.toSet(), SyncEntity.all.toSet());
      for (final e in tables.entries) {
        final local = e.value.$columns.map((c) => c.name).toSet();
        expect(columns(e.key), containsAll(local), reason: e.key);
      }
    });

    test('server errors map to rejection or retry', () {
      expect(isTransientPostgrest('42501'), isFalse); // RLS
      expect(isTransientPostgrest('P0001'), isFalse); // حارس
      expect(isTransientPostgrest('23514'), isFalse); // CHECK
      expect(isTransientPostgrest('PGRST204'), isFalse);
      expect(isTransientPostgrest('503'), isTrue);
      expect(isTransientPostgrest('PGRST001'), isTrue);
      expect(isTransientPostgrest('40001'), isTrue);
      expect(isTransientPostgrest('57014'), isTrue);
      expect(isTransientPostgrest('400'), isFalse);
    });
  });

  group('Supabase end to end (fake server)', () {
    late FakeSupabase server;
    late AtharDatabase db;
    late CloudAuth auth;

    setUp(() async {
      server = FakeSupabase();
      await server.start();
      db = AtharDatabase(NativeDatabase.memory());
      auth = await CloudAuth.open(db, _client(server));
    });

    tearDown(() async {
      await auth.dispose();
      await db.close();
      await server.stop();
    });

    Future<({Note note, Hadith hadith, Isnad isnad})> guestData() async {
      final guest = auth.currentUser.id;
      final note = await NotesRepository(
        db,
        guest,
      ).create(const ContentRef(RefType.ayah, '1:1'), 'ملاحظة الضيف');
      final repo = IsnadRepository(db, guest);
      final source = await repo.addSource(title: 'مصدر اختبار');
      final hadith = await repo.addHadith(
        title: 'حديث اختبار',
        matn: 'نص اختبار',
      );
      final isnad = await repo.addIsnad(
        hadithId: hadith.id,
        citation: Citation(source.id, page: '1'),
        rawText: 'نص إسناد اختبار',
        chain: const [
          ChainLink(name: 'راوي أ'),
          ChainLink(name: 'راوي ب'),
        ],
      );
      return (note: note, hadith: hadith, isnad: isnad);
    }

    test('sign-up keeps guest data, then sync pushes it once', () async {
      expect(auth.currentUser.isGuest, isTrue);
      final guestId = auth.currentUser.id;
      final data = await guestData();

      expect(await auth.signUp(_email, _password), SignInOutcome.signedIn);
      final account = auth.currentUser;
      expect(account.isGuest, isFalse);
      expect(account.id, isNot(guestId));

      // بيانات الضيف صارت للحساب، بالنص نفسه.
      final note = await (db.select(
        db.notes,
      )..where((n) => n.id.equals(data.note.id))).getSingle();
      expect(note.ownerId, account.id);
      expect(note.body, 'ملاحظة الضيف');
      final isnad = await (db.select(
        db.isnads,
      )..where((n) => n.id.equals(data.isnad.id))).getSingle();
      expect(isnad.ownerId, account.id);
      expect(isnad.rawText, 'نص إسناد اختبار');
      expect(await _outbox(db, owner: guestId), 0);
      final positions = await (db.select(
        db.isnadPositions,
      )..where((p) => p.isnadId.equals(data.isnad.id))).get();
      expect(positions.map((p) => p.ownerId).toSet(), {account.id});

      final report = await CloudSync(db, auth).runOnce();
      expect(report.state, SyncState.done);
      expect(report.pending, 0);
      expect(server.tables['notes']![data.note.id]!['owner_id'], account.id);
      expect(
        (server.tables['isnads']![data.isnad.id]!['chain'] as List).map(
          (l) => (l as Map)['name'],
        ),
        ['راوي أ', 'راوي ب'],
      );
      expect(server.tables['hadiths']![data.hadith.id]!['status'], 'draft');

      // جولة ثانية لا تكرر شيئًا.
      final counts = {
        for (final t in server.tables.entries) t.key: t.value.length,
      };
      final again = await CloudSync(db, auth).runOnce();
      expect(again.state, SyncState.done);
      expect({
        for (final t in server.tables.entries) t.key: t.value.length,
      }, counts);
      expect(await db.select(db.notes).get(), hasLength(1));
    });

    test('offline keeps every change; reconnect sends it once', () async {
      await auth.signUp(_email, _password);
      final owner = auth.currentUser.id;
      final notes = NotesRepository(db, owner);
      await CloudSync(db, auth).runOnce();

      await server.stop();
      final n = await notes.create(
        const ContentRef(RefType.ayah, '2:255'),
        'دون اتصال',
      );
      final offline = await CloudSync(db, auth).runOnce();
      expect(offline.state, SyncState.offline);
      expect(offline.pending, 1);
      final waiting = await db.select(db.syncOutbox).getSingle();
      expect(
        waiting.attempts,
        0,
        reason: 'offline does not count as a failed attempt',
      );

      // الحساب يبقى داخلًا دون شبكة، بعد إعادة فتح التطبيق أيضًا.
      final reopened = await CloudAuth.open(db, _client(server));
      expect(reopened.currentUser, AppUser(id: owner, isGuest: false));
      await reopened.dispose();

      await server.start();
      final back = await CloudSync(db, auth).runOnce();
      expect(back.state, SyncState.done);
      expect(back.pending, 0);
      expect(server.tables['notes']![n.id]!['body'], 'دون اتصال');
      expect(server.tables['notes'], hasLength(1));
    });

    test(
      'a second device pulls the account data and rebuilds positions',
      () async {
        final data = await guestData();
        await auth.signUp(_email, _password);
        await CloudSync(db, auth).runOnce();

        final db2 = AtharDatabase(NativeDatabase.memory());
        final auth2 = await CloudAuth.open(db2, _client(server));
        addTearDown(() async {
          await auth2.dispose();
          await db2.close();
        });
        expect(await auth2.signIn(_email, _password), SignInOutcome.signedIn);
        final r = await CloudSync(db2, auth2).runOnce();
        expect(r.state, SyncState.done);
        final note = await (db2.select(
          db2.notes,
        )..where((x) => x.id.equals(data.note.id))).getSingle();
        expect(note.body, 'ملاحظة الضيف');
        final isnad = await (db2.select(
          db2.isnads,
        )..where((x) => x.id.equals(data.isnad.id))).getSingle();
        expect(isnad.rawText, 'نص إسناد اختبار');
        final pos =
            await (db2.select(db2.isnadPositions)
                  ..where((p) => p.isnadId.equals(data.isnad.id))
                  ..orderBy([(p) => OrderingTerm.asc(p.position)]))
                .get();
        expect(pos.map((p) => p.nameAsWritten), ['راوي أ', 'راوي ب']);
        // السحب من جديد لا يعيد إرسال ما وصل.
        expect(await _outbox(db2), 0);
        final again = await CloudSync(db2, auth2).runOnce();
        expect(again.pushed, 0);
        expect(await db2.select(db2.isnads).get(), hasLength(1));
      },
    );

    test(
      'approved content of others arrives read-only and leaves when withdrawn',
      () async {
        await auth.signUp(_email, _password);
        const other = '00000000-0000-4000-8000-0000000000bb';
        const id = '75000000-0000-4000-8000-000000000001';
        server.seed(SyncEntity.isnads, {
          'id': id,
          'owner_id': other,
          'created_at': '2030-01-01T00:00:00Z',
          'updated_at': '2030-01-01T00:00:00Z',
          'deleted_at': null,
          'version': 3,
          'hadith_id': '72000000-0000-4000-8000-000000000001',
          'source_id': '70000000-0000-4000-8000-000000000001',
          'volume': null,
          'page': '5',
          'number': null,
          'raw_text': 'نص إسناد معتمد للاختبار',
          'matn_text': null,
          'chain': [
            {'name': 'راوي ج'},
          ],
          'provenance': 'transmitted',
          'status': 'approved',
        }, approved: true);

        final r1 = await CloudSync(db, auth).runOnce();
        expect(r1.state, SyncState.done);
        final row = await (db.select(
          db.isnads,
        )..where((x) => x.id.equals(id))).getSingle();
        expect(row.ownerId, other);
        expect(
          await _outbox(db),
          0,
          reason: 'shared content is never pushed back',
        );
        expect(
          await (db.select(
            db.isnadPositions,
          )..where((p) => p.isnadId.equals(id))).get(),
          hasLength(1),
        );

        server.setStatus(SyncEntity.isnads, id, 'in_review');
        final r2 = await CloudSync(db, auth).runOnce();
        expect(r2.withdrawn, 1);
        expect(
          await (db.select(db.isnads)..where((x) => x.id.equals(id))).get(),
          isEmpty,
        );
        expect(
          await (db.select(
            db.isnadPositions,
          )..where((p) => p.isnadId.equals(id))).get(),
          isEmpty,
        );
      },
    );

    test('a server rejection keeps the change and backs off', () async {
      await auth.signUp(_email, _password);
      final owner = auth.currentUser.id;
      server.rejectTables.add(SyncEntity.hadiths);
      await IsnadRepository(
        db,
        owner,
      ).addHadith(title: 'حديث', matn: 'نص اختبار');
      final r = await CloudSync(db, auth).runOnce();
      expect(r.state, SyncState.done);
      expect(r.failed, 1);
      final kept = await db.select(db.syncOutbox).getSingle();
      expect(kept.attempts, 1);
      expect(kept.lastError, contains('P0001'));
      expect(await db.select(db.hadiths).get(), hasLength(1));
    });

    test(
      'wrong password is a rejection; confirmation leaves the guest',
      () async {
        await auth.signUp(_email, _password);
        await auth.signOut();
        expect(auth.currentUser.isGuest, isTrue);
        await expectLater(
          auth.signIn(_email, 'wrong-pass'),
          throwsA(isA<SyncRejected>()),
        );
        expect(auth.currentUser.isGuest, isTrue);

        server.confirmEmail = true;
        expect(
          await auth.signUp('new@example.test', _password),
          SignInOutcome.confirmEmail,
        );
        expect(auth.currentUser.isGuest, isTrue);
      },
    );

    test('sign-out isolates account data from the guest', () async {
      final guest = auth.currentUser.id;
      await auth.signUp(_email, _password);
      final owner = auth.currentUser.id;
      await NotesRepository(
        db,
        owner,
      ).create(const ContentRef(RefType.ayah, '1:2'), 'للحساب');
      await auth.signOut();
      expect(auth.currentUser.id, guest);
      expect(await NotesRepository(db, guest).watchAll().first, isEmpty);
      expect(
        await (db.select(
          db.userSettings,
        )..where((t) => t.key.equals(CloudAuth.sessionKey))).get(),
        isEmpty,
        reason: 'the session is removed from the device',
      );
      // الدخول ثانية يعيد بيانات الحساب كما هي.
      await auth.signIn(_email, _password);
      expect(auth.currentUser.id, owner);
      expect(await db.select(db.notes).get(), hasLength(1));
    });

    test('sync while signed out does nothing', () async {
      final r = await CloudSync(db, auth).runOnce();
      expect(r.state, SyncState.signedOut);
      expect(server.requests, 0);
    });

    test('offline sign-in reports offline and changes nothing', () async {
      await server.stop();
      await expectLater(
        auth.signIn(_email, _password),
        throwsA(isA<SyncOffline>()),
      );
      expect(auth.currentUser.isGuest, isTrue);
      await server.start();
    });
  });
}
