import 'package:athar/core/auth/auth_gateway.dart';
import 'package:athar/core/cloud/cloud_auth.dart';
import 'package:athar/core/cloud/cloud_sync.dart';
import 'package:athar/core/database/athar_database.dart';
import 'package:athar/core/sync/outbox_processor.dart';
import 'package:drift/drift.dart' show driftRuntimeOptions;
import 'package:drift/native.dart';
import 'package:drift_dev/api/migrations_native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:supabase/supabase.dart';

import '../core/cloud/fake_supabase.dart';
import '../generated_migrations/schema.dart';
import '../generated_migrations/schema_v2.dart' as v2;

/// تكامل الترقية والمزامنة: جهاز قديم (مخطط v2) فيه بيانات ضيف، يُرقّى إلى
/// المخطط الحالي، ثم يُنشأ حساب فتُنقل البيانات وتُدفع، ويستلمها جهاز ثانٍ.
void main() {
  driftRuntimeOptions.dontWarnAboutMultipleDatabases = true;
  late FakeSupabase server;
  late SchemaVerifier verifier;

  setUpAll(() => verifier = SchemaVerifier(GeneratedHelper()));
  setUp(() async {
    server = FakeSupabase();
    await server.start();
  });
  tearDown(() => server.stop());

  SupabaseClient client() => SupabaseClient(
    server.url,
    'anon-test-key',
    authOptions: const AuthClientOptions(
      autoRefreshToken: false,
      authFlowType: AuthFlowType.implicit,
    ),
  );

  test(
    'v2 guest data survives the upgrade, then syncs to a new device',
    () async {
      const guest = '0b7f2a1c-3d4e-4f5a-8b6c-7d8e9f0a1b2c';
      const noteId = '1c8f3b2d-4e5f-4a6b-9c7d-8e9f0a1b2c3d';
      final schema = await verifier.schemaAt(2);
      final old = v2.DatabaseAtV2(schema.newConnection());
      final t0 = DateTime.utc(2026, 12, 28, 10).millisecondsSinceEpoch ~/ 1000;
      await old
          .into(old.userSettings)
          .insert(
            v2.UserSettingsCompanion.insert(
              key: LocalGuestAuth.guestIdKey,
              value: guest,
            ),
          );
      await old
          .into(old.notes)
          .insert(
            v2.NotesCompanion.insert(
              id: noteId,
              ownerId: guest,
              createdAt: t0,
              updatedAt: t0,
              refType: 'ayah',
              refKey: '2:255',
              body: 'ملاحظة اختبار قديمة',
            ),
          );
      await old.close();

      final db = AtharDatabase(schema.newConnection());
      await verifier.migrateAndValidate(db, db.schemaVersion);
      final auth = await CloudAuth.open(db, client());
      expect(auth.currentUser, const AppUser(id: guest, isGuest: true));

      expect(
        await auth.signUp('old-device@example.test', 'password-123'),
        SignInOutcome.signedIn,
      );
      final account = auth.currentUser.id;
      final report = await CloudSync(db, auth).runOnce();
      expect(report.state, SyncState.done);
      expect(report.pending, 0);
      final onServer = server.tables['notes']![noteId]!;
      expect(onServer['owner_id'], account);
      expect(onServer['body'], 'ملاحظة اختبار قديمة');
      expect(onServer['ref_key'], '2:255');

      // جهاز جديد للحساب نفسه يستلم الملاحظة كما هي.
      final db2 = AtharDatabase(NativeDatabase.memory());
      final auth2 = await CloudAuth.open(db2, client());
      expect(
        await auth2.signIn('old-device@example.test', 'password-123'),
        SignInOutcome.signedIn,
      );
      expect((await CloudSync(db2, auth2).runOnce()).state, SyncState.done);
      final pulled = await db2.select(db2.notes).getSingle();
      expect(
        (pulled.id, pulled.body, pulled.ownerId),
        (noteId, 'ملاحظة اختبار قديمة', account),
      );

      await auth2.dispose();
      await db2.close();
      await auth.dispose();
      await db.close();
    },
  );
}
