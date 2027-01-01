import 'package:athar/core/cloud/cloud_auth.dart';
import 'package:athar/core/cloud/cloud_config.dart';
import 'package:athar/core/cloud/cloud_providers.dart';
import 'package:athar/core/cloud/cloud_sync.dart';
import 'package:athar/core/data/data_providers.dart';
import 'package:athar/core/data/notes_repository.dart';
import 'package:athar/core/data/user_data.dart';
import 'package:athar/core/database/athar_database.dart';
import 'package:athar/core/database/database_provider.dart';
import 'package:athar/features/review/data/review_gateway.dart';
import 'package:athar/features/review/presentation/review_providers.dart';
import 'package:drift/drift.dart' show driftRuntimeOptions;
import 'package:drift/native.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

import '../core/cloud/fake_supabase.dart';

/// تكامل المزودات كما يبنيها التطبيق: الإعداد ← البوابة ← المزامنة والمراجعة،
/// على قاعدة حقيقية في الذاكرة وخادم وهمي. لا شبكة خارجية.
const _issue = '7a000000-0000-4000-8000-000000000001';

void main() {
  driftRuntimeOptions.dontWarnAboutMultipleDatabases = true;
  late FakeSupabase server;
  late AtharDatabase db;

  setUp(() async {
    server = FakeSupabase();
    await server.start();
    db = AtharDatabase(NativeDatabase.memory());
  });
  tearDown(() async {
    await db.close();
    await server.stop();
  });

  ProviderContainer container({bool cloud = true}) {
    final c = ProviderContainer(
      overrides: [
        atharDatabaseProvider.overrideWithValue(db),
        cloudConfigProvider.overrideWithValue(
          cloud
              ? CloudConfig(url: server.url, anonKey: 'anon-test-key')
              : const CloudConfig(url: '', anonKey: ''),
        ),
      ],
    );
    addTearDown(c.dispose);
    return c;
  }

  Future<String> signUp(ProviderContainer c) async {
    final auth = await c.read(authGatewayProvider.future) as CloudAuth;
    await auth.signUp('user@example.test', 'password-123');
    return c.read(currentOwnerIdProvider.future);
  }

  test('a local-only build has no sync and no review', () async {
    final c = container(cloud: false);
    expect(await c.read(cloudSyncProvider.future), isNull);
    expect(await c.read(syncStatusProvider.notifier).run(), isNull);
    expect(await c.read(reviewGatewayProvider.future), isNull);
    expect(await c.read(reviewRolesProvider.future), isEmpty);
    expect(await c.read(reviewQueueProvider.future), isEmpty);
    expect(await c.read(reviewActionsProvider.future), isNull);
    expect(server.requests, 0);
  });

  test('250 offline changes go up in one sync, in rounds, none lost', () async {
    final c = container();
    final owner = await signUp(c);
    final notes = NotesRepository(db, owner);
    for (var i = 0; i < 250; i++) {
      await notes.create(ContentRef(RefType.ayah, '2:${i + 1}'), 'ملاحظة $i');
    }
    final status = c.read(syncStatusProvider.notifier);
    // جولتان متزامنتان تشتركان في تشغيل واحد.
    final a = status.run();
    final b = status.run();
    expect(identical(await a, await b), isTrue);
    final report = (await a)!;
    expect(report.state, SyncState.done);
    expect(report.pushed, 250);
    expect(report.pending, 0);
    expect(server.tables['notes'], hasLength(250));
    expect(c.read(syncStatusProvider)?.state, SyncState.done);
  });

  test(
    'a server failure keeps every change, and the next sync sends them',
    () async {
      final c = container();
      final owner = await signUp(c);
      await NotesRepository(
        db,
        owner,
      ).create(const ContentRef(RefType.ayah, '1:1'), 'ملاحظة اختبار');
      server.failAll = true;
      final failed = (await c.read(syncStatusProvider.notifier).run())!;
      expect(failed.state, isNot(SyncState.done));
      expect(failed.pending, 1);
      expect(await db.select(db.notes).get(), hasLength(1));
      expect(server.tables['notes'] ?? const {}, isEmpty);

      server.failAll = false;
      // المحاولة بعد مهلة الإعادة: يُقدَّم الموعد في الاختبار دون انتظار.
      await db.customStatement('UPDATE sync_outbox SET next_attempt_at = 0');
      final done = (await c.read(syncStatusProvider.notifier).run())!;
      expect(done.state, SyncState.done);
      expect(done.pending, 0);
      expect(server.tables['notes'], hasLength(1));
    },
  );

  test(
    'review providers follow the server roles and sync after a decision',
    () async {
      final c = container();
      final me = await signUp(c);
      expect(await c.read(reviewGatewayProvider.future), isNotNull);
      expect(await c.read(reviewRolesProvider.future), isEmpty);

      server.roles[me] = {'sharia_approver'};
      c.invalidate(reviewRolesProvider);
      expect(await c.read(reviewRolesProvider.future), {ReviewRole.approver});

      server.seed(SyncEntity.fiqhIssues, {
        'id': _issue,
        'owner_id': '00000000-0000-4000-8000-00000000eeee',
        'status': 'in_review',
        'title': 'مسألة اختبار',
        'chapter': 'taharah',
        'created_at': DateTime.utc(2030).toIso8601String(),
        'updated_at': DateTime.utc(2030).toIso8601String(),
        'deleted_at': null,
        'version': 1,
        'search_text': 'مسالة اختبار',
      });
      c.invalidate(reviewQueueProvider);
      final queue = await c.read(reviewQueueProvider.future);
      expect(queue.single.id, _issue);
      final actions = (await c.read(reviewActionsProvider.future))!;
      expect(await actions.decide(queue.single, approve: true), isNull);
      expect(
        server.tables[SyncEntity.fiqhIssues]![_issue]!['status'],
        'approved',
      );
      // المزامنة بعد القرار أنزلت المعتمد إلى الجهاز.
      final local = await db.select(db.fiqhIssues).get();
      expect(local.single.status, 'approved');

      // دون اتصال: لا يظهر مدخل المراجعة بدل خطأ.
      await server.stop();
      c.invalidate(reviewRolesProvider);
      expect(await c.read(reviewRolesProvider.future), isEmpty);
      expect(await actions.decide(queue.single, approve: false), 'offline');
      await server.start();
    },
  );
}
