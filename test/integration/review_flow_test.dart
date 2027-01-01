import 'package:athar/core/cloud/cloud_auth.dart';
import 'package:athar/core/cloud/cloud_sync.dart';
import 'package:athar/core/data/user_data.dart';
import 'package:athar/core/database/athar_database.dart';
import 'package:athar/core/sync/outbox_processor.dart';
import 'package:athar/features/isnad/data/isnad_repository.dart';
import 'package:athar/features/review/data/review_gateway.dart';
import 'package:drift/drift.dart' show driftRuntimeOptions;
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:supabase/supabase.dart';

import '../core/cloud/fake_supabase.dart';

/// تكامل المراجعة عبر الطبقات: مستودع المؤلف ← المزامنة ← الخادم (RLS والحارس
/// في الخادم الوهمي) ← بوابة المراجعة ← القرار ← المزامنة ← جهاز قارئ آخر.
/// تسميات اختبار محايدة فقط.
class _Device {
  _Device(this.db, this.client, this.auth);

  final AtharDatabase db;
  final SupabaseClient client;
  final CloudAuth auth;

  String get id => auth.currentUser.id;
  ReviewGateway get gateway => SupabaseReviewGateway(client, id);
  Future<SyncReport> sync() => CloudSync(db, auth).runOnce();

  Future<void> close() async {
    await auth.dispose();
    await db.close();
  }
}

void main() {
  // أجهزة مستقلة، لكل منها قاعدة في الذاكرة.
  driftRuntimeOptions.dontWarnAboutMultipleDatabases = true;
  late FakeSupabase server;
  final devices = <_Device>[];

  setUp(() async {
    server = FakeSupabase();
    await server.start();
  });

  tearDown(() async {
    for (final d in devices) {
      await d.close();
    }
    devices.clear();
    await server.stop();
  });

  Future<_Device> device(String email, {Set<String> roles = const {}}) async {
    final db = AtharDatabase(NativeDatabase.memory());
    final client = SupabaseClient(
      server.url,
      'anon-test-key',
      authOptions: const AuthClientOptions(
        autoRefreshToken: false,
        authFlowType: AuthFlowType.implicit,
      ),
    );
    final auth = await CloudAuth.open(db, client);
    await auth.signUp(email, 'password-123');
    final d = _Device(db, client, auth);
    server.roles[d.id] = roles;
    devices.add(d);
    return d;
  }

  Future<({String source, String issue, String position})> authorSubmits(
    _Device author,
  ) async {
    final repo = FiqhRepository(author.db, author.id);
    final src = await repo.addSource(title: 'مصدر اختبار', edition: 'ط1');
    final issue = await repo.addIssue(
      title: 'مسألة اختبار',
      chapter: 'taharah',
    );
    final pos = await repo.addPosition(
      issueId: issue.id,
      school: FiqhSchool.hanafi,
      position: 'قول اختبار',
      quotedText: 'نص منقول اختبار',
      citation: Citation(src.id, volume: '1', page: '2'),
    );
    await repo.submitForReview(SyncEntity.scholarlySources, src.id);
    await repo.submitForReview(SyncEntity.fiqhIssues, issue.id);
    await repo.submitForReview(SyncEntity.fiqhPositions, pos.id);
    expect((await author.sync()).state, SyncState.done);
    return (source: src.id, issue: issue.id, position: pos.id);
  }

  test(
    'submit, review, approve, and another device reads it offline',
    () async {
      final author = await device('author@example.test');
      final approver = await device(
        'approver@example.test',
        roles: {'sharia_approver'},
      );
      final reviewer = await device(
        'reviewer@example.test',
        roles: {'sharia_reviewer'},
      );
      final reader = await device('reader@example.test');
      final ids = await authorSubmits(author);

      // قبل القرار: لا يرى القارئ شيئًا، ولا دور له.
      await reader.sync();
      expect(
        await FiqhRepository(reader.db, reader.id).issueView(ids.issue),
        isNull,
      );
      expect(await reader.gateway.myRoles(), isEmpty);

      // المراجع يرى ما في المراجعة، ولا يقرر.
      expect(await reviewer.gateway.myRoles(), {ReviewRole.reviewer});
      final seen = await reviewer.gateway.pending();
      expect(
        {for (final i in seen) i.id},
        {ids.source, ids.issue, ids.position},
      );
      await expectLater(
        reviewer.gateway.decide(seen.first, approve: true),
        throwsA(isA<SyncRejected>()),
      );
      expect(
        server.tables[seen.first.entity]![seen.first.id]!['status'],
        'in_review',
      );

      // المؤلف لا يرى عمله في قائمته، ولو كان له دور.
      server.roles[author.id] = {'sharia_approver'};
      expect(await author.gateway.pending(), isEmpty);
      server.roles[author.id] = {};

      // المعتمد يعتمد الثلاثة، فيُسجَّل كل قرار.
      expect(await approver.gateway.myRoles(), {ReviewRole.approver});
      final queue = await approver.gateway.pending();
      final position = queue.firstWhere((i) => i.id == ids.position);
      expect(position.fields['quoted_text'], 'نص منقول اختبار');
      for (final item in queue) {
        await approver.gateway.decide(item, approve: true);
      }
      expect(await approver.gateway.pending(), isEmpty);
      // السجل يضم ما زامنه المؤلف (إنشاء وإرسال) وقرارات المعتمد.
      final all = await approver.gateway.revisions(from: 0, to: 99);
      expect(all.map((r) => r.action).toSet(), {'create', 'submit', 'approve'});
      expect(all.first.action, 'approve', reason: 'newest first');
      final log = [
        for (final r in all)
          if (r.action == 'approve') r,
      ];
      expect(
        {for (final r in log) r.rowId},
        {ids.source, ids.issue, ids.position},
      );
      expect(log.map((r) => r.actor).toSet(), {approver.id});
      expect(
        log.firstWhere((r) => r.rowId == ids.position).sourceId,
        ids.source,
      );

      // القارئ يستلم المعتمد بالمزامنة، ثم يقرؤه دون اتصال بنصه كما هو.
      expect((await reader.sync()).state, SyncState.done);
      await server.stop();
      final view = await FiqhRepository(
        reader.db,
        reader.id,
      ).issueView(ids.issue);
      expect(view, isNotNull);
      expect(view!.positions.single.quotedText, 'نص منقول اختبار');
      expect(view.sources[ids.source]?.title, 'مصدر اختبار');
      await server.start();

      // والمؤلف يرى اعتماد سجلاته على جهازه.
      await author.sync();
      final mine = await FiqhRepository(author.db, author.id).issue(ids.issue);
      expect(mine!.status, 'approved');
    },
  );

  test('a rejection is logged and the record stays with its author', () async {
    final author = await device('author@example.test');
    final approver = await device(
      'approver@example.test',
      roles: {'sharia_approver'},
    );
    final ids = await authorSubmits(author);
    final item = (await approver.gateway.pending()).firstWhere(
      (i) => i.id == ids.issue,
    );
    await approver.gateway.decide(item, approve: false);
    expect(
      server.tables[SyncEntity.fiqhIssues]![ids.issue]!['status'],
      'rejected',
    );
    // لا يُقرر فيه مرة أخرى: لم يعد في المراجعة.
    await expectLater(
      approver.gateway.decide(item, approve: true),
      throwsA(isA<SyncRejected>()),
    );
    final log = await approver.gateway.revisions(from: 0, to: 99);
    expect(log.where((r) => r.action == 'reject').single.rowId, ids.issue);
    await author.sync();
    final mine = await FiqhRepository(author.db, author.id).issue(ids.issue);
    expect(mine!.status, 'rejected');
  });

  test('the queue pages 250 records over HTTP with nothing lost', () async {
    final approver = await device(
      'approver@example.test',
      roles: {'sharia_approver'},
    );
    for (var i = 0; i < 250; i++) {
      server.seed(SyncEntity.fiqhIssues, {
        'id': 'issue-${i.toString().padLeft(3, '0')}',
        'owner_id': 'someone-else',
        'status': 'in_review',
        'title': 'مسألة اختبار $i',
        'chapter': 'taharah',
        // أوقات متساوية في أزواج: الترتيب الثاني بالمعرّف يحسمها.
        'updated_at': DateTime.utc(2030, 1, 1, 0, i ~/ 2).toIso8601String(),
        'deleted_at': null,
      });
    }
    server.seed(SyncEntity.fiqhIssues, {
      'id': 'issue-deleted',
      'owner_id': 'someone-else',
      'status': 'in_review',
      'title': 'مسألة اختبار محذوفة',
      'chapter': 'taharah',
      'updated_at': DateTime.utc(2030).toIso8601String(),
      'deleted_at': DateTime.utc(2030).toIso8601String(),
    });
    final before = server.requests;
    final queue = await approver.gateway.pending();
    final issues = [
      for (final i in queue)
        if (i.entity == SyncEntity.fiqhIssues) i.id,
    ];
    expect(issues, hasLength(250));
    expect(issues.toSet(), hasLength(250));
    expect(issues, isNot(contains('issue-deleted')));
    expect(issues, [
      for (var i = 0; i < 250; i++) 'issue-${i.toString().padLeft(3, '0')}',
    ]);
    // 3 صفحات لهذا الجدول، وصفحة واحدة لكل جدول آخر.
    expect(server.requests - before, reviewEntities.length - 1 + 3);
  });
}
