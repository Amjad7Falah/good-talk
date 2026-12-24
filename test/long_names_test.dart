import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:good_talk/core/demo_accounts.dart';
import 'package:good_talk/core/models.dart';

import 'helpers.dart';

void main() {
  // An overflow fails the test.
  for (final size in const [Size(412, 860), Size(800, 1280), Size(1280, 800)]) {
    testWidgets('long names and rooms fit every screen at $size', (
      tester,
    ) async {
      final app = TestApp();
      await app.start(tester, size: size);
      final first = 'אלכסנדרה ' * 10;
      await app.store.saveResident(
        Resident(
          id: yosef,
          firstName: first.substring(0, Resident.maxNameLength).trim(),
          lastName: 'ב' * Resident.maxNameLength,
          addressForm: AddressForm.feminine,
          language: ResidentLanguage.hebrew,
          room: '1' * Resident.maxRoomLength,
        ),
      );
      await app.alerts.callForHelp(yosef, quote: 'כואב לי מאוד ' * 12);
      await tester.pumpAndSettle();
      for (final account in DemoStaffAccounts.all) {
        await tester.signIn(account);
        await tester.tapText(he.signOut);
      }
      await tester.tapText(he.startResident);
      await tester.tapText(app.store.residentById(yosef)!.fullName);
      expect(find.text(he.callCaregiver), findsOneWidget);
    });
  }
}
