import 'dart:convert';
import 'dart:io';

import 'package:athar/core/auth/auth_gateway.dart';
import 'package:athar/core/data/data_providers.dart';
import 'package:athar/core/data/guest_claim.dart';
import 'package:athar/core/data/ids.dart';
import 'package:athar/core/data/notes_repository.dart';
import 'package:athar/core/data/reading_position_repository.dart';
import 'package:athar/core/data/ref_collection_repository.dart';
import 'package:athar/core/data/user_data.dart';
import 'package:athar/core/data/user_plans_repository.dart';
import 'package:athar/core/database/athar_database.dart';
import 'package:athar/core/database/database_provider.dart';
import 'package:drift/drift.dart' hide isNull, isNotNull;
import 'package:drift/native.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

const _a = 'owner-a';
const _b = 'owner-b';
const _ayah = ContentRef(RefType.ayah, '2:255');
const _ayah2 = ContentRef(RefType.ayah, '1:1');

/// ساعة اختبار تتقدم يدويًا.
class _Clock {
  DateTime t = DateTime.utc(2026, 12, 28, 10);
  DateTime call() => t;
  void tick([Duration d = const Duration(minutes: 1)]) => t = t.add(d);
}

Future<List<SyncOutboxData>> _outbox(AtharDatabase db) =>
    (db.select(db.syncOutbox)..orderBy([(o) => OrderingTerm.asc(o.id)])).get();

void main() {
  late AtharDatabase db;
  late _Clock clock;

  setUp(() {
    db = AtharDatabase(NativeDatabase.memory());
    clock = _Clock();
  });
  tearDown(() => db.close());

  test('UUID v4 صالح وفريد', () {
    final ids = {for (var i = 0; i < 2000; i++) newUuidV4()};
    expect(ids, hasLength(2000));
    expect(ids.every(isUuidV4), isTrue);
    expect(isUuidV4('not-a-uuid'), isFalse);
  });

  group('العلامات والمفضلة', () {
    test('إضافة وحذف منطقي وإعادة إضافة، مع سجل واحد لكل تغيير', () async {
      final bm = RefCollectionRepository.bookmarks(db, _a, clock: clock.call);
      final first = await bm.add(_ayah);
      expect(await bm.contains(_ayah), isTrue);
      // إضافة المرجع نفسه لا تكرّره ولا تكتب سجلًا جديدًا.
      expect((await bm.add(_ayah)).id, first.id);
      expect(await _outbox(db), hasLength(1));

      clock.tick();
      expect(await bm.remove(_ayah), isTrue);
      expect(await bm.contains(_ayah), isFalse);
      expect(await bm.remove(_ayah), isFalse);

      clock.tick();
      final again = await bm.add(_ayah);
      expect(again.id, isNot(first.id));

      final rows = await db.select(db.bookmarks).get();
      expect(rows, hasLength(2), reason: 'الحذف منطقي، لا فعلي');
      final old = rows.firstWhere((r) => r.id == first.id);
      expect(old.deletedAt, isNotNull);
      expect(old.version, 2);

      final log = await _outbox(db);
      expect(log.map((o) => (o.op, o.rowId)), [
        (SyncOp.upsert, first.id),
        (SyncOp.delete, first.id),
        (SyncOp.upsert, again.id),
      ]);
      final payload = jsonDecode(log[1].payload) as Map<String, dynamic>;
      expect(payload['deletedAt'], isNotNull);
      expect(payload['version'], 2);
      expect(payload['ownerId'], _a);
    });

    test('toggle والبث والترتيب، والمفضلة منفصلة عن العلامات', () async {
      final bm = RefCollectionRepository.bookmarks(db, _a, clock: clock.call);
      final fav = RefCollectionRepository.favorites(db, _a, clock: clock.call);
      final seen = <List<String>>[];
      final sub = bm.watchAll().listen(
        (items) => seen.add(items.map((i) => i.ref.key).toList()),
      );
      expect(await bm.toggle(_ayah), isTrue);
      clock.tick();
      expect(await bm.toggle(_ayah2), isTrue);
      expect(await bm.toggle(_ayah), isFalse);
      await pumpEventQueue();
      await sub.cancel();
      expect(seen.last, ['1:1']);
      expect((await bm.all()).map((i) => i.ref), [_ayah2]);
      expect(await fav.all(), isEmpty);
      await fav.add(_ayah);
      expect(await fav.contains(_ayah), isTrue);
      expect(await bm.contains(_ayah), isFalse);
      expect(
        (await _outbox(db)).where((o) => o.entity == SyncEntity.favorites),
        hasLength(1),
      );
    });

    test(
      'القيد الفريد يمنع مرجعين حيين للمستخدم نفسه حتى بالكتابة المباشرة',
      () async {
        final bm = RefCollectionRepository.bookmarks(db, _a, clock: clock.call);
        await bm.add(_ayah);
        await expectLater(
          db
              .into(db.bookmarks)
              .insert(
                BookmarksCompanion.insert(
                  id: newUuidV4(),
                  ownerId: _a,
                  createdAt: clock.t,
                  updatedAt: clock.t,
                  refType: 'ayah',
                  refKey: '2:255',
                ),
              ),
          throwsA(isA<SqliteException>()),
        );
        await expectLater(
          db
              .into(db.bookmarks)
              .insert(
                BookmarksCompanion.insert(
                  id: newUuidV4(),
                  ownerId: _a,
                  createdAt: clock.t,
                  updatedAt: clock.t,
                  refType: 'unknown',
                  refKey: 'x',
                ),
              ),
          throwsA(isA<SqliteException>()),
          reason: 'نوع مرجع خارج القائمة',
        );
      },
    );

    test('مفتاح فارغ أو طويل يُرفض دون كتابة', () async {
      final bm = RefCollectionRepository.bookmarks(db, _a);
      expect(
        () => bm.add(const ContentRef(RefType.ayah, '  ')),
        throwsArgumentError,
      );
      expect(
        () => bm.add(ContentRef(RefType.ayah, 'x' * 201)),
        throwsArgumentError,
      );
      expect(await db.select(db.bookmarks).get(), isEmpty);
      expect(await _outbox(db), isEmpty);
    });
  });

  group('الملاحظات', () {
    test('إنشاء وتعديل وحذف منطقي مع الإصدار والسجل', () async {
      final notes = NotesRepository(db, _a, clock: clock.call);
      final n = await notes.create(_ayah, '  تدبر  ');
      expect(n.body, 'تدبر');
      clock.tick();
      final e = await notes.edit(n.id, 'تدبر ثانٍ');
      expect((e.body, e.version), ('تدبر ثانٍ', 2));
      expect(e.updatedAt.isAfter(n.updatedAt), isTrue);
      expect((await notes.forRef(_ayah)).single.body, 'تدبر ثانٍ');
      clock.tick();
      expect(await notes.delete(n.id), isTrue);
      expect(await notes.forRef(_ayah), isEmpty);
      expect(await notes.delete(n.id), isFalse);
      final row = await db.select(db.notes).getSingle();
      expect(
        (row.body, row.version, row.deletedAt != null),
        ('تدبر ثانٍ', 3, true),
      );
      expect((await _outbox(db)).map((o) => o.op), [
        SyncOp.upsert,
        SyncOp.upsert,
        SyncOp.delete,
      ]);
      expect(() => notes.edit(n.id, 'بعد الحذف'), throwsStateError);
    });

    test('نص فارغ أو أطول من الحد يُرفض', () async {
      final notes = NotesRepository(db, _a);
      expect(() => notes.create(_ayah, '   '), throwsArgumentError);
      expect(
        () => notes.create(_ayah, 'ب' * (NotesRepository.maxLength + 1)),
        throwsArgumentError,
      );
      expect(await db.select(db.notes).get(), isEmpty);
    });
  });

  group('موضع القراءة', () {
    test('صف حي واحد لكل نطاق، ولا كتابة إن لم يتغير', () async {
      final pos = ReadingPositionRepository(db, _a, clock: clock.call);
      expect(await pos.get('quran'), isNull);
      await pos.set('quran', '2:255');
      await pos.set('quran', '2:255');
      clock.tick();
      await pos.set('quran', '3:1');
      await pos.set('library', 'book-1:12');
      expect(await pos.get('quran'), '3:1');
      expect(await pos.get('library'), 'book-1:12');
      final rows = await db.select(db.readingPositions).get();
      expect(rows, hasLength(2));
      expect(rows.firstWhere((r) => r.scope == 'quran').version, 2);
      expect(await _outbox(db), hasLength(3));
      await pos.clear('quran');
      expect(await pos.get('quran'), isNull);
      await pos.set('quran', '4:1');
      expect(await pos.get('quran'), '4:1');
    });
  });

  group('الخطط', () {
    test('إنشاء وتحديث الحالة والمحتوى وحذف منطقي، وJSON صالح فقط', () async {
      final plans = UserPlansRepository(db, _a, clock: clock.call);
      final p = await plans.create(
        kind: 'memorization',
        title: 'جزء عم',
        payload: {
          'surahs': [78, 114],
          'daily': 5,
        },
      );
      expect((p.status, p.version), ('active', 1));
      clock.tick();
      final u = await plans.update(
        p.id,
        status: PlanStatus.paused,
        payload: {
          'surahs': [78, 114],
          'daily': 3,
        },
      );
      expect((u.status, u.version, u.title), ('paused', 2, 'جزء عم'));
      expect(jsonDecode(u.payload), {
        'surahs': [78, 114],
        'daily': 3,
      });
      expect(await plans.all(status: PlanStatus.active), isEmpty);
      expect(await plans.all(status: PlanStatus.paused), hasLength(1));
      expect(await plans.delete(p.id), isTrue);
      expect(await plans.all(), isEmpty);
      expect(() => plans.update(p.id, title: 'x'), throwsStateError);
      await expectLater(
        db.customStatement(
          "UPDATE user_plans SET payload = 'not json' WHERE id = ?",
          [p.id],
        ),
        throwsA(isA<SqliteException>()),
      );
      // مصفوفة JSON صالحة لكنها ليست كائنًا: مرفوضة كما في المخطط السحابي.
      await expectLater(
        db.customStatement(
          "UPDATE user_plans SET payload = '[1]' WHERE id = ?",
          [p.id],
        ),
        throwsA(isA<SqliteException>()),
      );
    });
  });

  group('سلامة المعاملة', () {
    test('فشل كتابة السجل يتراجع عن التغيير كله', () async {
      final bm = RefCollectionRepository.bookmarks(db, _a, clock: clock.call);
      // يجعل كل إدراج في sync_outbox يفشل.
      await db.customStatement(
        'CREATE TRIGGER fail_outbox BEFORE INSERT ON sync_outbox '
        "BEGIN SELECT RAISE(ABORT, 'outbox down'); END",
      );
      await expectLater(bm.add(_ayah), throwsA(isA<SqliteException>()));
      expect(await db.select(db.bookmarks).get(), isEmpty);
      final notes = NotesRepository(db, _a, clock: clock.call);
      await expectLater(
        notes.create(_ayah, 'نص'),
        throwsA(isA<SqliteException>()),
      );
      expect(await db.select(db.notes).get(), isEmpty);
    });
  });

  group('عزل المستخدمين', () {
    test('كل مستخدم يرى بياناته فقط ولا يعدّل بيانات غيره', () async {
      final bmA = RefCollectionRepository.bookmarks(db, _a, clock: clock.call);
      final bmB = RefCollectionRepository.bookmarks(db, _b, clock: clock.call);
      final notesA = NotesRepository(db, _a, clock: clock.call);
      final notesB = NotesRepository(db, _b, clock: clock.call);
      final posA = ReadingPositionRepository(db, _a, clock: clock.call);
      final posB = ReadingPositionRepository(db, _b, clock: clock.call);
      final plansA = UserPlansRepository(db, _a, clock: clock.call);
      final plansB = UserPlansRepository(db, _b, clock: clock.call);

      await bmA.add(_ayah);
      final note = await notesA.create(_ayah, 'خاصة بـ أ');
      await posA.set('quran', '2:255');
      final plan = await plansA.create(kind: 'k', title: 't', payload: {});

      expect(await bmB.all(), isEmpty);
      expect(await bmB.contains(_ayah), isFalse);
      // ب يضيف المرجع نفسه: مسموح، فالقيد لكل مستخدم.
      await bmB.add(_ayah);
      expect(await notesB.forRef(_ayah), isEmpty);
      expect(() => notesB.edit(note.id, 'اختراق'), throwsStateError);
      expect(await notesB.delete(note.id), isFalse);
      expect(await posB.get('quran'), isNull);
      expect(await plansB.all(), isEmpty);
      expect(() => plansB.update(plan.id, title: 'x'), throwsStateError);
      expect(await plansB.delete(plan.id), isFalse);
      expect(await bmB.remove(_ayah), isTrue);
      expect(await bmA.contains(_ayah), isTrue, reason: 'حذف ب لا يمس أ');
      expect((await notesA.forRef(_ayah)).single.body, 'خاصة بـ أ');
      final aLog = (await _outbox(db)).where((o) => o.ownerId == _a);
      expect(aLog, hasLength(4));
    });

    test('مستودع بلا صاحب يُرفض', () {
      expect(() => NotesRepository(db, ''), throwsArgumentError);
    });
  });

  group('الاستعادة من الملف', () {
    test('البيانات والسجل يبقيان بعد إغلاق القاعدة وفتحها', () async {
      final dir = await Directory.systemTemp.createTemp('athar_restore');
      addTearDown(() => dir.delete(recursive: true));
      final file = File('${dir.path}/athar.sqlite');

      var disk = AtharDatabase(NativeDatabase(file));
      await RefCollectionRepository.bookmarks(disk, _a).add(_ayah);
      await NotesRepository(disk, _a).create(_ayah, 'تبقى');
      await ReadingPositionRepository(disk, _a).set('quran', '18:10');
      await UserPlansRepository(
        disk,
        _a,
      ).create(kind: 'k', title: 'خطة', payload: {'n': 1});
      final guest = (await LocalGuestAuth.open(disk)).guest.id;
      await disk.close();

      disk = AtharDatabase(NativeDatabase(file));
      addTearDown(disk.close);
      expect(
        await RefCollectionRepository.bookmarks(disk, _a).contains(_ayah),
        isTrue,
      );
      expect(
        (await NotesRepository(disk, _a).forRef(_ayah)).single.body,
        'تبقى',
      );
      expect(await ReadingPositionRepository(disk, _a).get('quran'), '18:10');
      expect((await UserPlansRepository(disk, _a).all()).single.title, 'خطة');
      expect(await disk.select(disk.syncOutbox).get(), hasLength(4));
      expect((await LocalGuestAuth.open(disk)).guest.id, guest);
    });
  });

  group('الضيف المحلي', () {
    test('معرّف ثابت يُنشأ مرة واحدة ويُستبدل إن فسد', () async {
      final g1 = await LocalGuestAuth.open(db);
      final g2 = await LocalGuestAuth.open(db);
      expect(g1.currentUser, g2.currentUser);
      expect(g1.currentUser.isGuest, isTrue);
      expect(isUuidV4(g1.currentUser.id), isTrue);
      await (db.update(db.userSettings)
            ..where((t) => t.key.equals(LocalGuestAuth.guestIdKey)))
          .write(const UserSettingsCompanion(value: Value('corrupt')));
      final g3 = await LocalGuestAuth.open(db);
      expect(isUuidV4(g3.currentUser.id), isTrue);
      expect(g3.currentUser.id, isNot('corrupt'));
    });

    test('المزودات تبني المستودعات على معرّف الضيف', () async {
      final c = ProviderContainer(
        overrides: [atharDatabaseProvider.overrideWithValue(db)],
      );
      addTearDown(c.dispose);
      final owner = await c.read(currentOwnerIdProvider.future);
      final bm = await c.read(bookmarksRepositoryProvider.future);
      final notes = await c.read(notesRepositoryProvider.future);
      final pos = await c.read(readingPositionRepositoryProvider.future);
      final plans = await c.read(userPlansRepositoryProvider.future);
      final fav = await c.read(favoritesRepositoryProvider.future);
      expect([
        bm.ownerId,
        notes.ownerId,
        pos.ownerId,
        plans.ownerId,
        fav.ownerId,
      ], everyElement(owner));
      await bm.add(_ayah);
      expect((await db.select(db.bookmarks).getSingle()).ownerId, owner);
    });
  });

  group('نقل بيانات الضيف إلى حساب', () {
    const guest = 'guest-1';
    const account = 'account-1';

    test('ينقل الكل، ويدمج المكرر والموضع الأقدم دون فقد نص', () async {
      final gBm = RefCollectionRepository.bookmarks(
        db,
        guest,
        clock: clock.call,
      );
      final aBm = RefCollectionRepository.bookmarks(
        db,
        account,
        clock: clock.call,
      );
      final gFav = RefCollectionRepository.favorites(
        db,
        guest,
        clock: clock.call,
      );
      final gNotes = NotesRepository(db, guest, clock: clock.call);
      final gPos = ReadingPositionRepository(db, guest, clock: clock.call);
      final aPos = ReadingPositionRepository(db, account, clock: clock.call);
      final gPlans = UserPlansRepository(db, guest, clock: clock.call);

      await aBm.add(_ayah); // موجودة عند الحساب
      await aPos.set('quran', '1:1'); // موضع أقدم عند الحساب
      clock.tick();
      await gBm.add(_ayah); // مكرر
      await gBm.add(_ayah2); // جديد
      await gFav.add(_ayah);
      await gNotes.create(_ayah, 'ملاحظة الضيف');
      await gPos.set('quran', '36:1'); // الأحدث
      await gPlans.create(kind: 'k', title: 'خطة الضيف', payload: {});
      await gPos.set('library', 'b:1');

      clock.tick();
      final r = await claimGuestData(
        db,
        guestId: guest,
        accountId: account,
        clock: clock.call,
      );

      expect((await aBm.all()).map((i) => i.ref).toSet(), {_ayah, _ayah2});
      expect(
        await RefCollectionRepository.favorites(db, account).contains(_ayah),
        isTrue,
      );
      expect(
        (await NotesRepository(db, account).forRef(_ayah)).single.body,
        'ملاحظة الضيف',
      );
      expect(await aPos.get('quran'), '36:1');
      expect(await aPos.get('library'), 'b:1');
      expect(
        (await UserPlansRepository(db, account).all()).single.title,
        'خطة الضيف',
      );

      // لا يبقى للضيف شيء حي، ولا شيء محذوف فعليًا.
      expect(await gBm.all(), isEmpty);
      expect(await gNotes.forRef(_ayah), isEmpty);
      expect(await gPos.get('quran'), isNull);
      expect(await db.select(db.bookmarks).get(), hasLength(3));
      expect((r.moved, r.merged), (6, 2));

      // سجلات الضيف استُبدلت بسجل حالة كاملة لكل سجل منقول.
      final log = await _outbox(db);
      expect(log.where((o) => o.ownerId == guest), isEmpty);
      final claimed = log
          .where((o) => o.createdAt.isAtSameMomentAs(clock.t))
          .toList();
      expect(claimed, hasLength(8));
      for (final o in claimed) {
        expect(
          (jsonDecode(o.payload) as Map<String, dynamic>)['ownerId'],
          account,
        );
      }
    });

    test('الموضع الأحدث عند الحساب يبقى', () async {
      await ReadingPositionRepository(
        db,
        guest,
        clock: clock.call,
      ).set('quran', '2:1');
      clock.tick();
      await ReadingPositionRepository(
        db,
        account,
        clock: clock.call,
      ).set('quran', '5:5');
      await claimGuestData(db, guestId: guest, accountId: account);
      expect(await ReadingPositionRepository(db, account).get('quran'), '5:5');
    });

    test('فشل في منتصف النقل لا يغيّر صفًا واحدًا', () async {
      await NotesRepository(db, guest, clock: clock.call).create(_ayah, 'نص');
      await UserPlansRepository(
        db,
        guest,
        clock: clock.call,
      ).create(kind: 'k', title: 't', payload: {});
      await db.customStatement(
        'CREATE TRIGGER fail_plans BEFORE UPDATE ON user_plans '
        "BEGIN SELECT RAISE(ABORT, 'disk'); END",
      );
      await expectLater(
        claimGuestData(db, guestId: guest, accountId: account),
        throwsA(isA<SqliteException>()),
      );
      expect((await db.select(db.notes).getSingle()).ownerId, guest);
      expect((await _outbox(db)).every((o) => o.ownerId == guest), isTrue);
      expect(await _outbox(db), hasLength(2));
    });

    test('معرّفان متطابقان أو فارغان يُرفضان', () {
      expect(
        () => claimGuestData(db, guestId: 'x', accountId: 'x'),
        throwsArgumentError,
      );
      expect(
        () => claimGuestData(db, guestId: '', accountId: 'y'),
        throwsArgumentError,
      );
    });
  });
}
