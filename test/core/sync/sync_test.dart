import 'dart:convert';

import 'package:athar/core/data/ids.dart';
import 'package:athar/core/data/notes_repository.dart';
import 'package:athar/core/data/reading_position_repository.dart';
import 'package:athar/core/data/ref_collection_repository.dart';
import 'package:athar/core/data/user_data.dart';
import 'package:athar/core/database/athar_database.dart';
import 'package:athar/core/sync/conflict_resolver.dart';
import 'package:athar/core/sync/outbox_processor.dart';
import 'package:athar/core/sync/remote_applier.dart';
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';

const _owner = 'owner-a';
const _ayah = ContentRef(RefType.ayah, '2:255');

class _Clock {
  DateTime t = DateTime.utc(2026, 12, 28, 10);
  DateTime call() => t;
  void tick([Duration d = const Duration(minutes: 1)]) => t = t.add(d);
}

/// خادم وهمي: يسجل ما يصله ويفشل حسب الطلب.
class _FakeTransport implements SyncTransport {
  final received = <OutboxEntry>[];
  Object? Function(OutboxEntry)? failWith;

  @override
  Future<void> push(OutboxEntry entry) async {
    final f = failWith?.call(entry);
    if (f != null) throw f;
    received.add(entry);
  }
}

Map<String, dynamic> _remoteNote(
  Note base, {
  required String body,
  required int version,
  required DateTime updatedAt,
  DateTime? deletedAt,
}) => {
  ...base.toJson(),
  'body': body,
  'version': version,
  'updatedAt': updatedAt.millisecondsSinceEpoch,
  'deletedAt': deletedAt?.millisecondsSinceEpoch,
};

void main() {
  group('حسم التعارض', () {
    final t = DateTime.utc(2026, 12, 28);
    SyncStamp s(int v, int minute) => SyncStamp(
      version: v,
      updatedAt: t.add(Duration(minutes: minute)),
    );

    test('الإصدار الأعلى يفوز ولو كانت ساعته أقدم', () {
      expect(
        resolveConflict(local: s(3, 0), remote: s(2, 50)),
        SyncWinner.local,
      );
      expect(
        resolveConflict(local: s(2, 50), remote: s(3, 0)),
        SyncWinner.remote,
      );
    });

    test('عند تساوي الإصدار يفوز الأحدث، وعند التساوي التام الخادم', () {
      expect(
        resolveConflict(local: s(2, 5), remote: s(2, 4)),
        SyncWinner.local,
      );
      expect(
        resolveConflict(local: s(2, 4), remote: s(2, 5)),
        SyncWinner.remote,
      );
      expect(
        resolveConflict(local: s(2, 4), remote: s(2, 4)),
        SyncWinner.remote,
      );
    });
  });

  group('تطبيق سجلات الخادم', () {
    late AtharDatabase db;
    late _Clock clock;
    late RemoteApplier applier;

    setUp(() {
      db = AtharDatabase(NativeDatabase.memory());
      clock = _Clock();
      applier = RemoteApplier(db, _owner, clock: clock.call);
    });
    tearDown(() => db.close());

    Future<List<SyncOutboxData>> outbox() => db.select(db.syncOutbox).get();

    test('سجل جديد يُدرج دون أن يُسجَّل للدفع', () async {
      final t = clock.t;
      final remote = Bookmark(
        id: newUuidV4(),
        ownerId: _owner,
        createdAt: t,
        updatedAt: t,
        version: 1,
        refType: 'ayah',
        refKey: '3:7',
      ).toJson();
      expect(
        await applier.apply(SyncEntity.bookmarks, remote),
        RemoteOutcome.inserted,
      );
      expect(
        await RefCollectionRepository.bookmarks(
          db,
          _owner,
        ).contains(const ContentRef(RefType.ayah, '3:7')),
        isTrue,
      );
      expect(await outbox(), isEmpty);
    });

    test('سجل مستخدم آخر يُرفض دون كتابة', () async {
      final remote = Bookmark(
        id: newUuidV4(),
        ownerId: 'owner-b',
        createdAt: clock.t,
        updatedAt: clock.t,
        version: 1,
        refType: 'ayah',
        refKey: '3:7',
      ).toJson();
      expect(
        () => applier.apply(SyncEntity.bookmarks, remote),
        throwsStateError,
      );
      expect(await db.select(db.bookmarks).get(), isEmpty);
      expect(() => applier.apply('unknown', remote), throwsArgumentError);
    });

    test('النسخة المحلية الأحدث تبقى، وتغييرها المعلّق باقٍ للدفع', () async {
      final notes = NotesRepository(db, _owner, clock: clock.call);
      final n = await notes.create(_ayah, 'أول');
      clock.tick();
      await notes.edit(n.id, 'محلي v2');
      final remote = _remoteNote(
        n,
        body: 'قديم من الخادم',
        version: 1,
        updatedAt: clock.t.add(const Duration(hours: 5)),
      );
      expect(
        await applier.apply(SyncEntity.notes, remote),
        RemoteOutcome.keptLocal,
      );
      expect((await notes.forRef(_ayah)).single.body, 'محلي v2');
      expect(await outbox(), hasLength(2));
    });

    test('ملاحظة عُدّلت على الجهازين: تُحفظ نسختان ولا يضيع نص', () async {
      final notes = NotesRepository(db, _owner, clock: clock.call);
      final n = await notes.create(_ayah, 'الأصل');
      clock.tick();
      await notes.edit(n.id, 'تعديل هذا الجهاز');
      final remote = _remoteNote(
        n,
        body: 'تعديل الجهاز الآخر',
        version: 3,
        updatedAt: clock.t,
      );
      expect(
        await applier.apply(SyncEntity.notes, remote),
        RemoteOutcome.keptBothNotes,
      );
      final live = await notes.forRef(_ayah);
      expect(live.map((x) => x.body).toSet(), {
        'تعديل الجهاز الآخر',
        'تعديل هذا الجهاز',
      });
      final copy = live.firstWhere((x) => x.id != n.id);
      expect(copy.conflictOf, n.id);
      // السجل المعلّق للأصل أُسقط (حُسم للخادم)، ونسخة التعارض تُدفع.
      final log = await outbox();
      expect(log.map((o) => o.rowId), [copy.id]);
    });

    test(
      'بلا تعديل محلي معلّق: نسخة الخادم تحل محلها دون نسخة ثانية',
      () async {
        final notes = NotesRepository(db, _owner, clock: clock.call);
        final n = await notes.create(_ayah, 'الأصل');
        await db.delete(db.syncOutbox).go(); // كأنها دُفعت
        final remote = _remoteNote(
          n,
          body: 'من الخادم',
          version: 2,
          updatedAt: clock.t,
        );
        expect(
          await applier.apply(SyncEntity.notes, remote),
          RemoteOutcome.replaced,
        );
        expect((await notes.forRef(_ayah)).single.body, 'من الخادم');
        expect(await outbox(), isEmpty);
      },
    );

    test('حذف من الخادم يُطبَّق حذفًا منطقيًا', () async {
      final notes = NotesRepository(db, _owner, clock: clock.call);
      final n = await notes.create(_ayah, 'نص');
      await db.delete(db.syncOutbox).go();
      await applier.apply(
        SyncEntity.notes,
        _remoteNote(
          n,
          body: 'نص',
          version: 2,
          updatedAt: clock.t,
          deletedAt: clock.t,
        ),
      );
      expect(await notes.forRef(_ayah), isEmpty);
      expect((await db.select(db.notes).getSingle()).body, 'نص');
    });

    test('علامة أُضيفت على جهازين بمعرّفين: يبقى مرجع حي واحد', () async {
      final bm = RefCollectionRepository.bookmarks(
        db,
        _owner,
        clock: clock.call,
      );
      final mine = await bm.add(_ayah);
      clock.tick();
      final remote = Bookmark(
        id: newUuidV4(),
        ownerId: _owner,
        createdAt: clock.t,
        updatedAt: clock.t,
        version: 1,
        refType: 'ayah',
        refKey: '2:255',
      ).toJson();
      expect(
        await applier.apply(SyncEntity.bookmarks, remote),
        RemoteOutcome.inserted,
      );
      final all = await bm.all();
      expect(all.single.id, remote['id']);
      final local = await (db.select(
        db.bookmarks,
      )..where((t) => t.id.equals(mine.id))).getSingle();
      expect(local.deletedAt, isNotNull);
      expect(
        (await outbox()).where((o) => o.rowId == mine.id).map((o) => o.op),
        [SyncOp.upsert, SyncOp.delete],
      );
    });

    test(
      'سجل أعاده الخادم حيًا وعند الجهاز علامة حية أخرى بالمرجع نفسه',
      () async {
        final bm = RefCollectionRepository.bookmarks(
          db,
          _owner,
          clock: clock.call,
        );
        final x = await bm.add(_ayah);
        clock.tick();
        await bm.remove(_ayah);
        clock.tick();
        final y = await bm.add(_ayah);
        await db.delete(db.syncOutbox).go(); // كأنها دُفعت
        final xRow = await (db.select(
          db.bookmarks,
        )..where((t) => t.id.equals(x.id))).getSingle();
        clock.tick();
        // جهاز آخر أعاد X حيًا بإصدار أعلى.
        final remote = {
          ...xRow.toJson(),
          'deletedAt': null,
          'version': xRow.version + 1,
          'updatedAt': clock.t.millisecondsSinceEpoch,
        };
        expect(
          await applier.apply(SyncEntity.bookmarks, remote),
          RemoteOutcome.replaced,
        );
        expect((await bm.all()).single.id, x.id);
        final yRow = await (db.select(
          db.bookmarks,
        )..where((t) => t.id.equals(y.id))).getSingle();
        expect(yRow.deletedAt, isNotNull);
        final log = await outbox();
        expect(log.map((o) => (o.rowId, o.op)), [(y.id, SyncOp.delete)]);
      },
    );

    test('تحديث من الخادم لسجل حي لا يحذفه هو نفسه', () async {
      final bm = RefCollectionRepository.bookmarks(
        db,
        _owner,
        clock: clock.call,
      );
      final x = await bm.add(_ayah);
      await db.delete(db.syncOutbox).go();
      final row = await (db.select(
        db.bookmarks,
      )..where((t) => t.id.equals(x.id))).getSingle();
      clock.tick();
      await applier.apply(SyncEntity.bookmarks, {
        ...row.toJson(),
        'version': 2,
        'updatedAt': clock.t.millisecondsSinceEpoch,
      });
      final after = await (db.select(
        db.bookmarks,
      )..where((t) => t.id.equals(x.id))).getSingle();
      expect((after.deletedAt, after.version), (null, 2));
      expect(await outbox(), isEmpty);
    });

    test(
      'موضع أعاده الخادم حيًا وعند الجهاز موضع حي آخر للنطاق نفسه',
      () async {
        final pos = ReadingPositionRepository(db, _owner, clock: clock.call);
        await pos.set('quran', '1:1');
        final old = await db.select(db.readingPositions).getSingle();
        clock.tick();
        await pos.clear('quran');
        clock.tick();
        await pos.set('quran', '2:1');
        await db.delete(db.syncOutbox).go();
        clock.tick();
        await applier.apply(SyncEntity.readingPositions, {
          ...old.toJson(),
          'refKey': '18:1',
          'deletedAt': null,
          'version': old.version + 5,
          'updatedAt': clock.t.millisecondsSinceEpoch,
        });
        expect(await pos.get('quran'), '18:1');
        final live = await (db.select(
          db.readingPositions,
        )..where((t) => t.deletedAt.isNull())).get();
        expect(live.single.id, old.id);
      },
    );

    test('موضع قراءة من جهاز آخر يحل محل الموضع الحي المحلي', () async {
      final pos = ReadingPositionRepository(db, _owner, clock: clock.call);
      await pos.set('quran', '1:1');
      clock.tick();
      final remote = ReadingPosition(
        id: newUuidV4(),
        ownerId: _owner,
        createdAt: clock.t,
        updatedAt: clock.t,
        version: 1,
        scope: 'quran',
        refKey: '67:1',
      ).toJson();
      await applier.apply(SyncEntity.readingPositions, remote);
      expect(await pos.get('quran'), '67:1');
    });
  });

  group('معالج سجل التغييرات', () {
    late AtharDatabase db;
    late _Clock clock;
    late _FakeTransport server;
    late OutboxProcessor processor;

    setUp(() {
      db = AtharDatabase(NativeDatabase.memory());
      clock = _Clock();
      server = _FakeTransport();
      processor = OutboxProcessor(db, server, clock: clock.call);
    });
    tearDown(() => db.close());

    test('يدفع بالترتيب ويحذف السجل بعد النجاح فقط', () async {
      final bm = RefCollectionRepository.bookmarks(
        db,
        _owner,
        clock: clock.call,
      );
      final item = await bm.add(_ayah);
      await bm.remove(_ayah);
      await NotesRepository(db, _owner, clock: clock.call).create(_ayah, 'ن');
      final r = await processor.runOnce(_owner);
      expect((r.pushed, r.failed, r.offline), (3, 0, false));
      expect(server.received.map((e) => (e.entity, e.op)), [
        (SyncEntity.bookmarks, SyncOp.upsert),
        (SyncEntity.bookmarks, SyncOp.delete),
        (SyncEntity.notes, SyncOp.upsert),
      ]);
      expect(server.received.first.rowId, item.id);
      expect(server.received.first.payload['refKey'], '2:255');
      expect(await processor.pendingCount(), 0);
      // البيانات نفسها لم تُمس.
      expect(await db.select(db.bookmarks).get(), hasLength(1));
    });

    test('دون شبكة: لا يُدفع شيء ولا تُحتسب محاولة', () async {
      await NotesRepository(db, _owner, clock: clock.call).create(_ayah, 'ن');
      server.failWith = (_) => const SyncOffline();
      final r = await processor.runOnce(_owner);
      expect((r.pushed, r.offline), (0, true));
      final row = await db.select(db.syncOutbox).getSingle();
      expect((row.attempts, row.nextAttemptAt), (0, null));
      // التطبيق يعمل كله دون شبكة.
      await NotesRepository(
        db,
        _owner,
        clock: clock.call,
      ).create(_ayah, 'ثانية');
      expect(await processor.pendingCount(), 2);
    });

    test('إعادة المحاولة بمهلة متزايدة حتى الحد، ثم النجاح', () async {
      expect(processor.backoff(1), const Duration(seconds: 30));
      expect(processor.backoff(2), const Duration(seconds: 60));
      expect(processor.backoff(4), const Duration(minutes: 4));
      expect(processor.backoff(20), const Duration(hours: 1));
      expect(processor.backoff(200), const Duration(hours: 1));

      await NotesRepository(db, _owner, clock: clock.call).create(_ayah, 'ن');
      server.failWith = (_) => Exception('HTTP 503');
      await processor.runOnce(_owner);
      var row = await db.select(db.syncOutbox).getSingle();
      expect(row.attempts, 1);
      expect(row.lastError, contains('503'));
      expect(
        row.nextAttemptAt!.isAtSameMomentAs(
          clock.t.add(const Duration(seconds: 30)),
        ),
        isTrue,
      );

      // قبل المهلة: لا محاولة.
      clock.tick(const Duration(seconds: 10));
      expect((await processor.runOnce(_owner)).failed, 0);
      expect((await db.select(db.syncOutbox).getSingle()).attempts, 1);

      clock.tick(const Duration(seconds: 25));
      await processor.runOnce(_owner);
      row = await db.select(db.syncOutbox).getSingle();
      expect(row.attempts, 2);
      expect(
        row.nextAttemptAt!.isAtSameMomentAs(
          clock.t.add(const Duration(seconds: 60)),
        ),
        isTrue,
      );

      server.failWith = null;
      clock.tick(const Duration(minutes: 2));
      expect((await processor.runOnce(_owner)).pushed, 1);
      expect(await processor.pendingCount(), 0);
    });

    test('رفض نهائي: يبقى السجل ويُعاد بأطول مهلة', () async {
      await NotesRepository(db, _owner, clock: clock.call).create(_ayah, 'ن');
      server.failWith = (_) => const SyncRejected('RLS');
      await processor.runOnce(_owner);
      final row = await db.select(db.syncOutbox).getSingle();
      expect(row.lastError, contains('RLS'));
      expect(
        row.nextAttemptAt!.isAtSameMomentAs(
          clock.t.add(const Duration(hours: 1)),
        ),
        isTrue,
      );
    });

    test(
      'فشل تغيير لصف يؤجل تغييراته اللاحقة، ولا يعطّل صفوفًا أخرى',
      () async {
        final notes = NotesRepository(db, _owner, clock: clock.call);
        final a = await notes.create(_ayah, 'أ');
        await notes.edit(a.id, 'أ2');
        final b = await notes.create(
          const ContentRef(RefType.ayah, '1:1'),
          'ب',
        );
        var failA = true;
        server.failWith = (e) =>
            failA && e.rowId == a.id ? Exception('x') : null;
        final r = await processor.runOnce(_owner);
        expect((r.pushed, r.failed), (1, 1));
        expect(server.received.single.rowId, b.id);
        expect(await processor.pendingCount(), 2, reason: 'تعديلا أ باقيان');

        // جولة قبل المهلة: التعديل الثاني لـ أ لا يسبق الأول.
        failA = false;
        await processor.runOnce(_owner);
        expect(server.received, hasLength(1));

        clock.tick(const Duration(minutes: 1));
        await processor.runOnce(_owner);
        expect(server.received.map((e) => e.payload['body']), ['ب', 'أ', 'أ2']);
      },
    );

    test('يدفع سجلات المستخدم الحالي فقط', () async {
      await NotesRepository(db, _owner, clock: clock.call).create(_ayah, 'أ');
      await NotesRepository(
        db,
        'owner-b',
        clock: clock.call,
      ).create(_ayah, 'ب');
      await processor.runOnce(_owner);
      expect(server.received.single.ownerId, _owner);
      final left = await db.select(db.syncOutbox).getSingle();
      expect(left.ownerId, 'owner-b');
      expect(jsonDecode(left.payload)['body'], 'ب');
    });
  });
}
