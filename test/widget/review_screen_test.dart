import 'package:athar/core/database/athar_database.dart';
import 'package:athar/core/database/database_provider.dart';
import 'package:athar/core/router/app_router.dart';
import 'package:athar/features/clock/data/time_zone_service.dart';
import 'package:athar/features/review/data/review_gateway.dart';
import 'package:athar/features/review/presentation/review_providers.dart';
import 'package:athar/features/settings/presentation/settings_controller.dart';
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import '../features/review/review_fake.dart';
import '../helpers/test_app.dart';
import 'isnad_screens_test.dart' show settle;

void main() {
  setUpAll(TimeZoneService.ensureInitialized);

  Future<void> open(
    WidgetTester tester, {
    ReviewGateway? gateway,
    String lang = 'ar',
    ThemeMode theme = ThemeMode.light,
  }) async {
    usePhoneSize(tester);
    final db = AtharDatabase(NativeDatabase.memory());
    addTearDown(() => tester.runAsync(db.close));
    var synced = 0;
    final c = makeContainer(
      overrides: [
        atharDatabaseProvider.overrideWithValue(db),
        reviewGatewayProvider.overrideWith((ref) async => gateway),
        reviewActionsProvider.overrideWith(
          (ref) async => gateway == null
              ? null
              : ReviewActions(gateway, () async => synced++),
        ),
      ],
    );
    c.read(settingsProvider.notifier)
      ..setLanguage(lang)
      ..setThemeMode(theme);
    await tester.pumpWidget(appFor(c));
    await settle(tester);
    c.read(appRouterProvider).push(AppRoutes.review);
    await settle(tester);
  }

  testWidgets('without a cloud account the queue explains why', (t) async {
    await open(t);
    expect(find.byKey(const Key('review-no-cloud')), findsOneWidget);
  });

  testWidgets('without a role nothing is listed', (t) async {
    await open(t, gateway: FakeReviewGateway(items: [testItem('1')]));
    expect(find.byKey(const Key('review-no-role')), findsOneWidget);
    expect(find.byKey(const Key('review-item-1')), findsNothing);
  });

  testWidgets('a reviewer reads the item verbatim and cannot decide', (
    t,
  ) async {
    await open(
      t,
      gateway: FakeReviewGateway(
        roles: {ReviewRole.reviewer},
        items: [testItem('1')],
      ),
    );
    expect(find.byKey(const Key('review-item-1')), findsOneWidget);
    expect(
      find.textContaining('مسألة اختبار 1', findRichText: true),
      findsOneWidget,
    );
    expect(find.text('مسألة فقهية'), findsOneWidget);
    expect(find.byKey(const Key('review-approve-1')), findsNothing);
    expect(find.byKey(const Key('review-reject-1')), findsNothing);
    expect(t.takeException(), isNull);
  });

  testWidgets(
    'an approver confirms, and the item leaves the queue (en, dark)',
    (t) async {
      final g = FakeReviewGateway(
        roles: {ReviewRole.approver},
        items: [
          testItem('1'),
          testItem('2', entity: 'hadiths'),
        ],
      );
      await open(t, gateway: g, lang: 'en', theme: ThemeMode.dark);
      expect(find.text('Hadith'), findsOneWidget);
      await t.tap(find.byKey(const Key('review-approve-1')));
      await settle(t);
      await t.tap(find.byKey(const Key('review-confirm')));
      await settle(t);
      expect(g.decisions, [('1', true)]);
      expect(find.byKey(const Key('review-item-1')), findsNothing);
      expect(find.byKey(const Key('review-item-2')), findsOneWidget);
      expect(t.takeException(), isNull);
    },
  );

  testWidgets('cancelling the dialog decides nothing', (t) async {
    final g = FakeReviewGateway(
      roles: {ReviewRole.approver},
      items: [testItem('1')],
    );
    await open(t, gateway: g);
    await t.tap(find.byKey(const Key('review-reject-1')));
    await settle(t);
    await t.tap(find.text('إلغاء'));
    await settle(t);
    expect(g.decisions, isEmpty);
    expect(find.byKey(const Key('review-item-1')), findsOneWidget);
  });

  testWidgets('a server refusal is shown and the item stays', (t) async {
    final g = FakeReviewGateway(
      roles: {ReviewRole.approver},
      items: [testItem('1')],
    )..refuseWith = '23514: a hadith is approved only with an approved route';
    await open(t, gateway: g);
    await t.tap(find.byKey(const Key('review-approve-1')));
    await settle(t);
    await t.tap(find.byKey(const Key('review-confirm')));
    await settle(t);
    expect(find.byKey(const Key('review-refused')), findsOneWidget);
    expect(find.textContaining('approved route'), findsOneWidget);
    expect(find.byKey(const Key('review-item-1')), findsOneWidget);
  });

  testWidgets('an empty queue says so', (t) async {
    await open(t, gateway: FakeReviewGateway(roles: {ReviewRole.approver}));
    expect(find.byKey(const Key('review-empty')), findsOneWidget);
  });
}
