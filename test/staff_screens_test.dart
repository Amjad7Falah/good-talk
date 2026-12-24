import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:good_talk/core/demo_accounts.dart';
import 'package:good_talk/core/israel_time.dart';
import 'package:good_talk/core/models.dart';

import 'helpers.dart';

void main() {
  Finder field(String label) => find.widgetWithText(TextFormField, label);

  testWidgets('BOARD-US-1: distress shows the name, room and sentence', (
    tester,
  ) async {
    final app = TestApp();
    await app.start(tester);
    await app.alerts.callForHelp(miriam, quote: 'כואב לי בחזה');
    await tester.signIn(DemoStaffAccounts.caregiver);
    expect(find.text('"כואב לי בחזה"'), findsOneWidget);
    // Once in the alert and once in the resident list.
    expect(find.text('מרים לוי'), findsNWidgets(2));
    expect(find.text('12'), findsNWidgets(2));
    expect(
      find.bySemanticsLabel(RegExp(he.roomNumber('12'))),
      findsNWidgets(2),
    );
  });

  testWidgets(
    'BOARD-US-2, BOARD-US-3: an alert is taken and closed in 2 taps',
    (tester) async {
      final app = TestApp();
      await app.start(tester);
      await app.alerts.callForHelp(miriam);
      await tester.signIn(DemoStaffAccounts.caregiver);
      await tester.tapText(he.onMyWay);
      expect(app.alerts.all.single.status, AlertStatus.acknowledged);
      await tester.tapText(he.handledAction);
      expect(find.text(he.noOpenAlerts), findsOneWidget);
      await tester.tapText(he.handledAlerts);
      expect(
        find.text(he.handledAt(IsraelTime.dateAndTime(morning))),
        findsOneWidget,
      );
    },
  );

  testWidgets('BOARD-US-4: shows who has not talked today, longest first', (
    tester,
  ) async {
    final app = TestApp();
    app.now = morning.subtract(const Duration(days: 2));
    await app.start(tester);
    await app.store.startConversation(samira, Topic.past);
    app.now = morning;
    await app.store.startConversation(miriam, Topic.past);
    await tester.signIn(DemoStaffAccounts.caregiver);

    expect(find.text(he.notToday), findsOneWidget);
    expect(find.text(he.neverTalked), findsOneWidget);
    expect(find.text(he.noConsent), findsOneWidget);
    expect(
      find.text(he.lastConversation(he.todayAt(IsraelTime.time(morning)))),
      findsOneWidget,
    );

    List<String> order() {
      final names = {
        for (final resident in app.store.residents)
          resident.id: tester
              .getTopLeft(find.textContaining(resident.fullName))
              .dy,
      };
      return names.keys.toList()
        ..sort((a, b) => names[a]!.compareTo(names[b]!));
    }

    expect(order(), [yosef, samira, miriam]);
    await tester.tapText(he.sortName);
    expect(order(), [yosef, miriam, samira]);
  });

  testWidgets('BOARD-US-5, PROF-US-5: staff can look but not change', (
    tester,
  ) async {
    await TestApp().start(tester);
    await tester.signIn(DemoStaffAccounts.caregiver);
    expect(find.text(he.addResident), findsNothing);
    await tester.tapText('מרים לוי');
    expect(find.text('חיפה'), findsOneWidget);
    expect(find.byType(TextFormField), findsNothing);
    expect(find.text(he.save), findsNothing);
    expect(find.text(he.withdrawConsent), findsNothing);
  });

  testWidgets('BOARD-13, BOARD-14: the coordinator sees consent at a glance', (
    tester,
  ) async {
    final app = TestApp();
    await app.start(tester);
    await app.store.startConversation(miriam, Topic.past);
    await tester.signIn(DemoStaffAccounts.coordinator);

    Finder count(String label, String number) => find.descendant(
      of: find.ancestor(
        of: find.text(label),
        matching: find.byType(MergeSemantics),
      ),
      matching: find.text(number),
    );
    expect(count(he.residents, '3'), findsOneWidget);
    expect(count(he.countNoConsent, '1'), findsOneWidget);
    expect(count(he.countNotToday, '2'), findsOneWidget);

    expect(find.text(he.noConsent), findsOneWidget);
    expect(find.text(he.consentValid), findsNWidgets(2));
    double top(String name) => tester.getTopLeft(find.textContaining(name)).dy;
    expect(top('יוסף'), lessThanOrEqualTo(top('מרים')));
    expect(top('יוסף'), lessThan(top('سميرة')));
  });

  testWidgets('BOARD-1, BOARD-3: the coordinator can answer alerts too', (
    tester,
  ) async {
    final app = TestApp();
    await app.start(tester);
    await app.alerts.callForHelp(miriam, quote: 'כואב לי בחזה');
    await tester.signIn(DemoStaffAccounts.coordinator);
    expect(
      tester.getTopLeft(find.text('"כואב לי בחזה"')).dy,
      lessThan(tester.getTopLeft(find.text(he.countNoConsent)).dy),
    );
    await tester.tapText(he.onMyWay);
    expect(app.alerts.all.single.status, AlertStatus.acknowledged);
  });

  testWidgets(
    'PROF-US-2, PROF-US-3: missing fields, then saved without consent',
    (tester) async {
      final app = TestApp();
      await app.start(tester);
      await tester.signIn(DemoStaffAccounts.coordinator);
      await tester.tapText(he.addResident);

      await tester.enterText(field('${he.firstName} *'), 'רחל');
      await tester.enterText(field('${he.lastName} *'), 'כהן');
      await tester.tapText(he.feminine);
      await tester.tapText(he.hebrew);
      await tester.tapText(he.save);
      expect(find.text(he.requiredField), findsOneWidget);
      expect(app.store.residents, hasLength(3));

      await tester.enterText(field('${he.room} *'), '15');
      await tester.enterText(field(he.hobbies), 'סריגה, קריאה');
      await tester.tapText(he.save);
      final added = app.store.residents.last;
      expect(added.fullName, 'רחל כהן');
      expect(added.hobbies, ['סריגה', 'קריאה']);
      expect(added.hasValidConsent, isFalse);
      expect(find.text(he.coordinatorBoard), findsOneWidget);
    },
  );

  testWidgets('PROF-US-1: with consent, a new resident can start talking', (
    tester,
  ) async {
    final app = TestApp();
    await app.start(tester);
    await tester.signIn(DemoStaffAccounts.coordinator);
    await tester.tapText(he.addResident);
    await tester.enterText(field('${he.firstName} *'), 'רחל');
    await tester.enterText(field('${he.lastName} *'), 'כהן');
    await tester.enterText(field('${he.room} *'), '15');
    await tester.tapText(he.feminine);
    await tester.tapText(he.hebrew);
    await tester.tapText(he.consentFormOnFile);
    await tester.tapText(he.save);
    // Everything about the consent is required, including the date.
    expect(find.text(he.requiredField), findsNWidgets(4));
    expect(app.store.residents, hasLength(3));

    await tester.enterText(field('${he.signedBy} *'), 'רחל כהן');
    await tester.enterText(field('${he.signerRelationship} *'), 'הדיירת עצמה');
    await tester.enterText(field('${he.recordedBy} *'), 'דנה');
    await tester.tapText('${he.signedOn} *');
    await tester.tap(find.byType(TextButton).last);
    await tester.pumpAndSettle();
    await tester.tapText(he.save);

    final added = app.store.residents.last;
    expect(added.hasValidConsent, isTrue);
    await app.store.startConversation(added.id, Topic.free);
    expect(app.store.conversations, hasLength(1));
  });

  testWidgets('PROF-7: the coordinator withdraws consent', (tester) async {
    final app = TestApp();
    await app.start(tester);
    await tester.signIn(DemoStaffAccounts.coordinator);
    await tester.tapText('מרים לוי');
    await tester.tapText(he.withdrawConsent);
    await tester.tap(
      find.descendant(
        of: find.byType(AlertDialog),
        matching: find.text(he.withdrawConsent),
      ),
    );
    await tester.pumpAndSettle();
    expect(app.store.residentById(miriam)!.hasValidConsent, isFalse);
    expect(
      find.text(he.consentWithdrawn(IsraelTime.dateAndTime(morning))),
      findsOneWidget,
    );
  });

  testWidgets('PROF-11: unsaved changes ask before leaving', (tester) async {
    final app = TestApp();
    await app.start(tester);
    await tester.signIn(DemoStaffAccounts.coordinator);
    await tester.tapText('מרים לוי');
    await tester.enterText(field('${he.room} *'), '99');
    await tester.tap(find.byType(BackButton));
    await tester.pumpAndSettle();
    expect(find.text(he.unsavedQuestion), findsOneWidget);
    await tester.tapText(he.cancel);
    expect(field('${he.room} *'), findsOneWidget);
    await tester.tap(find.byType(BackButton));
    await tester.pumpAndSettle();
    await tester.tapText(he.leave);
    expect(find.text(he.coordinatorBoard), findsOneWidget);
    expect(app.store.residentById(miriam)!.room, '12');
  });

  testWidgets('a failed save keeps the form open with what was typed', (
    tester,
  ) async {
    final app = TestApp();
    await app.start(tester);
    await tester.signIn(DemoStaffAccounts.coordinator);
    await tester.tapText('מרים לוי');
    await tester.enterText(field('${he.room} *'), '99');
    app.storage.failing = true;
    await tester.tapText(he.save);
    expect(find.text(he.saveFailed), findsOneWidget);
    expect(find.text('99'), findsOneWidget);
  });

  testWidgets('PROF-10: the demo data can be reset', (tester) async {
    final app = TestApp();
    await app.start(tester);
    await app.store.withdrawConsent(miriam);
    await app.alerts.callForHelp(miriam);
    await tester.tapText(he.resetData);
    await tester.tap(find.widgetWithText(FilledButton, he.resetData));
    await tester.pumpAndSettle();
    expect(app.store.residentById(miriam)!.hasValidConsent, isTrue);
    expect(app.alerts.all, isEmpty);
  });

  // BOARD, section 10: fits phones as well as tablets.
  testWidgets('the staff screens fit a phone', (tester) async {
    final app = TestApp();
    await app.start(tester, size: const Size(360, 740));
    await app.alerts.callForHelp(miriam, quote: 'כואב לי בחזה');
    await tester.signIn(DemoStaffAccounts.coordinator);
    await tester.tapText(he.addResident);
    expect(find.text(he.newResident), findsOneWidget);
  });
}
