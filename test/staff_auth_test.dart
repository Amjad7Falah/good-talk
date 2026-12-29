import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:good_talk/core/demo_accounts.dart';
import 'package:good_talk/core/staff_auth.dart';
import 'package:good_talk/core/staff_directory.dart';
import 'package:good_talk/staff/coordinator_board_screen.dart';
import 'package:good_talk/staff/resident_profile_screen.dart';
import 'package:good_talk/staff/staff_access.dart';

import 'helpers.dart';

/// An account check that can't be reached, as with no connection.
class _UnreachableAccounts implements StaffAccounts {
  @override
  Future<StaffAccount?> check(String email, String password) async =>
      throw Exception('no connection');
}

/// Sign-in against the demo accounts, saved in memory.
Future<AuthService> _demoAuth() async {
  final staff = StaffDirectory(MemoryStorage());
  await staff.load();
  return AuthService(staff);
}

void main() {
  const caregiver = DemoStaffAccounts.caregiver;
  const coordinator = DemoStaffAccounts.coordinator;
  const password = DemoStaffAccounts.password;

  group('AuthService', () {
    test('GTAI-11: each demo account signs in with its own role', () async {
      final auth = await _demoAuth();
      expect(
        await auth.signIn(caregiver.email, password),
        SignInResult.signedIn,
      );
      expect(auth.current?.role, StaffRole.caregiver);
      auth.signOut();
      expect(
        await auth.signIn(coordinator.email, password),
        SignInResult.signedIn,
      );
      expect(auth.current?.role, StaffRole.coordinator);
    });

    test('the email is read without case or surrounding spaces', () async {
      final auth = await _demoAuth();
      final result = await auth.signIn(
        '  ${caregiver.email.toUpperCase()} ',
        password,
      );
      expect(result, SignInResult.signedIn);
    });

    test('a wrong password or unknown email signs nobody in', () async {
      final auth = await _demoAuth();
      var changes = 0;
      auth.addListener(() => changes++);
      expect(
        await auth.signIn(caregiver.email, 'wrong-password'),
        SignInResult.wrongCredentials,
      );
      expect(
        await auth.signIn('nobody@goodtalk.example', password),
        SignInResult.wrongCredentials,
      );
      // The password is compared exactly, case included.
      expect(
        await auth.signIn(caregiver.email, password.toLowerCase()),
        SignInResult.wrongCredentials,
      );
      expect(auth.isSignedIn, isFalse);
      expect(changes, 0);
    });

    test('an unreachable account check is reported, not a crash', () async {
      final auth = AuthService(_UnreachableAccounts());
      expect(
        await auth.signIn(caregiver.email, password),
        SignInResult.unavailable,
      );
      expect(auth.isSignedIn, isFalse);
    });

    test('signing out clears the session and tells the screens', () async {
      final auth = await _demoAuth();
      await auth.signIn(coordinator.email, password);
      var changes = 0;
      auth.addListener(() => changes++);
      auth.signOut();
      expect(auth.current, isNull);
      expect(changes, 1);
      auth.signOut();
      expect(changes, 1);
    });

    test('only the coordinator may edit profiles', () {
      expect(StaffRole.coordinator.canEditProfiles, isTrue);
      expect(StaffRole.caregiver.canEditProfiles, isFalse);
    });
  });

  group('sign-in screen', () {
    testWidgets('empty fields are marked, and no board opens', (tester) async {
      final app = TestApp();
      await app.start(tester);
      await tester.tapText(he.staffSignIn);
      await tester.tap(find.widgetWithText(FilledButton, he.signIn));
      await tester.pumpAndSettle();
      expect(find.text(he.requiredField), findsNWidgets(2));
      expect(app.auth.isSignedIn, isFalse);
      expect(find.text(he.staffBoard), findsNothing);
    });

    testWidgets('an email without its shape is marked', (tester) async {
      await TestApp().start(tester);
      await tester.tapText(he.staffSignIn);
      await tester.enterSignIn('caregiver', password);
      expect(find.text(he.invalidEmail), findsOneWidget);
    });

    testWidgets('a wrong password shows one message, not which part failed', (
      tester,
    ) async {
      final app = TestApp();
      await app.start(tester);
      await tester.signIn(caregiver, password: 'not-the-password');
      expect(find.text(he.wrongCredentials), findsOneWidget);
      expect(app.auth.isSignedIn, isFalse);
      expect(find.text(he.staffBoard), findsNothing);
      // The wrong password is cleared; the email stays for another try.
      expect(find.text('not-the-password'), findsNothing);
      expect(find.text(caregiver.email), findsOneWidget);

      await tester.enterSignIn(caregiver.email, password);
      expect(find.text(he.wrongCredentials), findsNothing);
      expect(find.text(he.staffBoard), findsOneWidget);
    });

    testWidgets('the email and password read left to right in Hebrew', (
      tester,
    ) async {
      await TestApp().start(tester);
      await tester.tapText(he.staffSignIn);
      for (final label in [he.email, he.password]) {
        final field = find.descendant(
          of: find.widgetWithText(TextFormField, label),
          matching: find.byType(EditableText),
        );
        expect(
          tester.widget<EditableText>(field).textDirection,
          TextDirection.ltr,
        );
      }
    });
  });

  group('roles', () {
    testWidgets('a caregiver gets the staff board, without editing', (
      tester,
    ) async {
      await TestApp().start(tester);
      await tester.signIn(caregiver);
      expect(find.text(he.staffBoard), findsOneWidget);
      expect(find.text(he.coordinatorBoard), findsNothing);
      expect(find.text(he.addResident), findsNothing);
    });

    testWidgets('a coordinator gets the coordinator board', (tester) async {
      await TestApp().start(tester);
      await tester.signIn(coordinator);
      expect(find.text(he.coordinatorBoard), findsOneWidget);
      expect(find.text(he.addResident), findsOneWidget);
    });
  });

  group('opening a screen directly', () {
    NavigatorState navigator(WidgetTester tester) =>
        tester.state<NavigatorState>(find.byType(Navigator).first);

    Future<void> open(WidgetTester tester, Route<void> route) async {
      navigator(tester).push(route);
      await tester.pumpAndSettle();
    }

    Future<void> openNamed(WidgetTester tester, String name) async {
      navigator(tester).pushNamed(name);
      await tester.pumpAndSettle();
    }

    testWidgets('with nobody signed in, a staff address asks to sign in', (
      tester,
    ) async {
      final app = TestApp();
      await app.start(tester);
      await openNamed(tester, CoordinatorBoardScreen.route);
      expect(find.text(he.coordinatorBoard), findsNothing);
      expect(find.widgetWithText(FilledButton, he.signIn), findsOneWidget);

      // Signing in here opens the screen that was asked for.
      await tester.enterSignIn(coordinator.email, password);
      expect(find.text(he.coordinatorBoard), findsOneWidget);
    });

    testWidgets('a caregiver can\'t open the coordinator board', (
      tester,
    ) async {
      await TestApp().start(tester);
      await tester.signIn(caregiver);
      await openNamed(tester, CoordinatorBoardScreen.route);
      expect(find.text(he.noAccess), findsOneWidget);
      expect(find.text(he.coordinatorBoard), findsNothing);
      expect(find.text(he.addResident), findsNothing);
    });

    testWidgets('a caregiver can\'t edit a profile opened directly', (
      tester,
    ) async {
      await TestApp().start(tester);
      await tester.signIn(caregiver);
      await open(
        tester,
        MaterialPageRoute<void>(
          builder: (_) => const ResidentProfileScreen(residentId: miriam),
        ),
      );
      expect(find.text('חיפה'), findsOneWidget);
      expect(find.byType(TextFormField), findsNothing);
      expect(find.text(he.save), findsNothing);
    });

    testWidgets('a caregiver can\'t open the new resident form', (
      tester,
    ) async {
      final app = TestApp();
      await app.start(tester);
      await tester.signIn(caregiver);
      await open(
        tester,
        MaterialPageRoute<void>(builder: (_) => const ResidentProfileScreen()),
      );
      expect(find.text(he.noAccess), findsOneWidget);
      expect(find.text(he.newResident), findsNothing);
      expect(app.store.residents, hasLength(3));
    });

    testWidgets('with nobody signed in, a profile shows no details', (
      tester,
    ) async {
      await TestApp().start(tester);
      await open(
        tester,
        MaterialPageRoute<void>(
          builder: (_) => const ResidentProfileScreen(residentId: miriam),
        ),
      );
      expect(find.text('חיפה'), findsNothing);
      expect(find.widgetWithText(FilledButton, he.signIn), findsOneWidget);
    });

    testWidgets('an unknown address leads to the start screen', (tester) async {
      await TestApp().start(tester);
      await openNamed(tester, '/no-such-screen');
      expect(find.text(he.staffSignIn), findsOneWidget);
      expect(find.text(he.startResident), findsOneWidget);
    });
  });

  group('signing out', () {
    testWidgets('returns to the start screen and clears the session', (
      tester,
    ) async {
      final app = TestApp();
      await app.start(tester);
      await tester.signIn(coordinator);
      await tester.tapText(he.signOut);
      expect(app.auth.current, isNull);
      expect(find.text(he.startResident), findsOneWidget);

      // The boards need a new sign-in.
      await tester.tapText(he.staffSignIn);
      expect(find.text(he.coordinatorBoard), findsNothing);
      expect(find.widgetWithText(FilledButton, he.signIn), findsOneWidget);
    });

    testWidgets('a different account can sign in after sign-out', (
      tester,
    ) async {
      final app = TestApp();
      await app.start(tester);
      await tester.signIn(coordinator);
      await tester.tapText(he.signOut);
      await tester.signIn(caregiver);
      expect(app.auth.current?.role, StaffRole.caregiver);
      expect(find.text(he.staffBoard), findsOneWidget);
    });

    testWidgets('NFR-4: 15 minutes without a touch sign staff out', (
      tester,
    ) async {
      final app = TestApp();
      await app.start(tester);
      await tester.signIn(caregiver);
      await tester.pump(const Duration(minutes: 10));
      // A touch starts the 15 minutes again.
      await tester.tapText(he.sortName);
      await tester.pump(const Duration(minutes: 10));
      expect(app.auth.isSignedIn, isTrue);
      expect(find.text(he.staffBoard), findsOneWidget);

      await tester.pump(const Duration(minutes: 5));
      await tester.pumpAndSettle();
      expect(app.auth.isSignedIn, isFalse);
      expect(find.text(he.staffBoard), findsNothing);
      expect(find.widgetWithText(FilledButton, he.signIn), findsOneWidget);
    });
  });

  testWidgets('FR-3: the resident\'s device still opens with no sign-in', (
    tester,
  ) async {
    final app = TestApp();
    await app.start(tester);
    await tester.openResident('מרים לוי');
    expect(find.text(he.callCaregiver), findsOneWidget);
    expect(app.auth.isSignedIn, isFalse);
  });

  test('the guard lets both roles see the shared staff screens', () {
    expect(StaffOnly.anyRole, {StaffRole.caregiver, StaffRole.coordinator});
  });
}
