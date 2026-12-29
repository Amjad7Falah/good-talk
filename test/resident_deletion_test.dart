import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:good_talk/core/alert_service.dart';
import 'package:good_talk/core/app_store.dart';
import 'package:good_talk/core/demo_accounts.dart';
import 'package:good_talk/core/models.dart';
import 'package:good_talk/core/resident_deletion.dart';
import 'package:good_talk/core/staff_auth.dart';
import 'package:good_talk/core/staff_directory.dart';

import 'helpers.dart';

/// Fails only when [failKey] is written.
class OneKeyFailing extends MemoryStorage {
  String? failKey;

  @override
  Future<void> write(String key, String value) async {
    if (key == failKey) throw Exception('$key is failing');
    return super.write(key, value);
  }
}

void main() {
  const caregiver = DemoStaffAccounts.caregiver;
  const coordinator = DemoStaffAccounts.coordinator;

  group('deleteResident', () {
    late OneKeyFailing storage;
    late AppStore store;
    late AlertService alerts;
    late StaffDirectory staff;

    setUp(() async {
      storage = OneKeyFailing();
      store = AppStore(storage, clock: () => morning);
      alerts = AlertService(storage, clock: () => morning);
      staff = StaffDirectory(storage);
      await store.load();
      await alerts.load();
      await staff.load();
      final talk = await store.startConversation(miriam, Topic.past);
      await store.endConversation(talk.id, EndReason.goodbye);
      await store.startConversation(samira, Topic.past);
      // A distress alert keeps what the resident said.
      final alert = await alerts.callForHelp(miriam, quote: 'כואב לי בגב');
      await alerts.acknowledge(alert.id);
      await alerts.markHandled(alert.id);
      await alerts.callForHelp(miriam);
      await alerts.callForHelp(samira);
    });

    tearDown(() => alerts.dispose());

    Future<void> delete({StaffAccount by = coordinator, String id = miriam}) =>
        deleteResident(
          store: store,
          alerts: alerts,
          staff: staff,
          by: by,
          residentId: id,
        );

    test('FR-27: deletes the profile, conversations and alerts', () async {
      await delete();

      expect(store.residentById(miriam), isNull);
      expect(
        store.residents.map((r) => r.id),
        unorderedEquals([samira, yosef]),
      );
      expect(store.conversations.map((c) => c.residentId), [samira]);
      expect(alerts.all.map((a) => a.residentId), [samira]);
    });

    test('FR-27: keeps who deleted and when, and nothing else', () async {
      await delete();

      final entry = store.auditLog.single;
      expect(entry.action, AuditAction.residentDeleted);
      expect(entry.residentId, miriam);
      expect(entry.byUserId, coordinator.id);
      expect(entry.byName, DemoStaffAccounts.coordinatorName);
      expect(entry.at, morning);
    });

    test(
      'US-10: nothing saved names the resident or keeps her words',
      () async {
        await delete();

        for (final MapEntry(:key, :value) in storage.values.entries) {
          expect(value, isNot(contains('מרים')), reason: key);
          expect(value, isNot(contains('לוי')), reason: key);
          expect(value, isNot(contains('כואב לי')), reason: key);
          if (key != 'auditLog') {
            expect(value, isNot(contains(miriam)), reason: key);
          }
        }
      },
    );

    test('the deletion survives a restart', () async {
      await delete();

      final again = AppStore(storage);
      final againAlerts = AlertService(storage);
      addTearDown(againAlerts.dispose);
      await again.load();
      await againAlerts.load();
      expect(again.residentById(miriam), isNull);
      expect(again.auditLog, hasLength(1));
      expect(againAlerts.all.where((a) => a.residentId == miriam), isEmpty);
    });

    test('a caregiver can\'t delete, and nothing changes', () async {
      await expectLater(
        delete(by: caregiver),
        throwsA(isA<StaffNotAllowedException>()),
      );

      expect(store.residentById(miriam), isNotNull);
      expect(store.auditLog, isEmpty);
      expect(alerts.all.where((a) => a.residentId == miriam), hasLength(2));
    });

    test('the saved role decides, not the session', () async {
      const claimsCoordinator = StaffAccount(
        id: 'demo-caregiver',
        email: 'caregiver@goodtalk.example',
        role: StaffRole.coordinator,
      );
      await expectLater(
        delete(by: claimsCoordinator),
        throwsA(isA<StaffNotAllowedException>()),
      );

      const removed = StaffAccount(
        id: 'no-longer-staff',
        email: 'gone@goodtalk.example',
        role: StaffRole.coordinator,
      );
      await expectLater(
        delete(by: removed),
        throwsA(isA<StaffNotAllowedException>()),
      );
      expect(store.residentById(miriam), isNotNull);
    });

    test('if the record can\'t be written, nothing is deleted', () async {
      storage.failKey = 'auditLog';

      await expectLater(delete(), throwsException);

      expect(store.residentById(miriam), isNotNull);
      expect(
        store.conversations.where((c) => c.residentId == miriam),
        hasLength(1),
      );
      expect(alerts.all.where((a) => a.residentId == miriam), hasLength(2));
    });

    test('a deletion that failed halfway finishes when tried again', () async {
      storage.failKey = 'residents';
      await expectLater(delete(), throwsException);
      // The resident is still listed, so the coordinator can try again.
      expect(store.residentById(miriam), isNotNull);

      storage.failKey = null;
      await delete();

      expect(store.residentById(miriam), isNull);
      expect(store.auditLog, hasLength(1));
    });

    test(
      'DEL-8: after the alerts fail to save, trying again finishes',
      () async {
        storage.failKey = 'alerts';
        await expectLater(delete(), throwsA(isA<StateError>()));
        expect(store.residentById(miriam), isNotNull);

        storage.failKey = null;
        await delete();

        expect(store.residentById(miriam), isNull);
        expect(storage.values['alerts'], isNot(contains(miriam)));
        expect(store.auditLog, hasLength(1));
      },
    );

    test('an unknown id deletes nothing and leaves no record', () async {
      await delete(id: 'no-such-resident');

      expect(store.residents, hasLength(3));
      expect(store.auditLog, isEmpty);
    });

    test('"Reset demo data" clears the record too', () async {
      await delete();
      await store.reset();

      expect(store.auditLog, isEmpty);
      expect(store.residentById(miriam), isNotNull);
    });
  });

  group('S-12 delete a resident', () {
    Future<TestApp> openMiriam(WidgetTester tester) async {
      final app = TestApp();
      await app.start(tester);
      await tester.signIn(coordinator);
      await tester.tapText('מרים לוי');
      // After opening: the alert card on the board also shows her name.
      await app.alerts.callForHelp(miriam);
      await tester.pumpAndSettle();
      return app;
    }

    testWidgets('FR-27: the coordinator deletes after a question', (
      tester,
    ) async {
      final app = await openMiriam(tester);

      await tester.tapText(he.deleteResident);
      expect(find.text(he.deleteResidentQuestion('מרים לוי')), findsOneWidget);
      await tester.tap(find.widgetWithText(FilledButton, he.deleteForever));
      await tester.pumpAndSettle();

      expect(find.text(he.coordinatorBoard), findsOneWidget);
      expect(find.text(he.residentDeleted), findsOneWidget);
      expect(find.text('מרים לוי'), findsNothing);
      expect(app.store.residentById(miriam), isNull);
      expect(app.alerts.all, isEmpty);
    });

    testWidgets('cancelling keeps everything', (tester) async {
      final app = await openMiriam(tester);

      await tester.tapText(he.deleteResident);
      await tester.tap(find.widgetWithText(TextButton, he.cancel));
      await tester.pumpAndSettle();

      expect(find.text(he.residentProfile), findsOneWidget);
      expect(app.store.residentById(miriam), isNotNull);
      expect(app.store.auditLog, isEmpty);
    });

    testWidgets('the deletion record says who and when, without the name', (
      tester,
    ) async {
      await openMiriam(tester);
      await tester.tapText(he.deleteResident);
      await tester.tap(find.widgetWithText(FilledButton, he.deleteForever));
      await tester.pumpAndSettle();

      await tester.tapText(he.deletionRecord);

      expect(
        find.text(he.deletionEntry(DemoStaffAccounts.coordinatorName)),
        findsOneWidget,
      );
      expect(find.textContaining('מרים'), findsNothing);
    });

    testWidgets('the deletion record starts empty', (tester) async {
      final app = TestApp();
      await app.start(tester);
      await tester.signIn(coordinator);

      await tester.tapText(he.deletionRecord);

      expect(find.text(he.noDeletions), findsOneWidget);
    });

    testWidgets('a caregiver sees no way to delete', (tester) async {
      final app = TestApp();
      await app.start(tester);
      await tester.signIn(caregiver);

      await tester.tapText('מרים לוי');

      expect(find.text(he.deleteResident), findsNothing);
      expect(find.text(he.deletionRecord), findsNothing);
    });

    testWidgets('a caregiver can\'t open the deletion record directly', (
      tester,
    ) async {
      final app = TestApp();
      await app.start(tester);
      await tester.signIn(caregiver);

      final navigator = tester.state<NavigatorState>(find.byType(Navigator));
      navigator.pushNamed('/deletion-record');
      await tester.pumpAndSettle();

      expect(find.text(he.noAccess), findsOneWidget);
    });
  });
}
