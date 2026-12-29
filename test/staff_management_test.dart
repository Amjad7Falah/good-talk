import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:good_talk/core/demo_accounts.dart';
import 'package:good_talk/core/staff_auth.dart';
import 'package:good_talk/core/staff_directory.dart';
import 'package:good_talk/staff/staff_management_screen.dart';

import 'helpers.dart';

void main() {
  const caregiver = DemoStaffAccounts.caregiver;
  const coordinator = DemoStaffAccounts.coordinator;
  const demoPassword = DemoStaffAccounts.password;

  Future<StaffDirectory> directory([MemoryStorage? storage]) async {
    final staff = StaffDirectory(storage ?? MemoryStorage());
    await staff.load();
    return staff;
  }

  Future<StaffUser> addNoa(StaffDirectory staff, {StaffRole? role}) =>
      staff.addUser(
        by: coordinator,
        name: 'נועה ישראלי',
        email: 'noa@goodtalk.example',
        role: role ?? StaffRole.caregiver,
        password: 'noa-password-1',
      );

  group('StaffDirectory', () {
    test('starts with the two demo accounts, who can sign in', () async {
      final staff = await directory();
      expect(staff.users.map((u) => u.id), [coordinator.id, caregiver.id]);
      expect(
        (await staff.check(caregiver.email, demoPassword))?.id,
        caregiver.id,
      );
      expect(await staff.check(caregiver.email, 'wrong'), isNull);
    });

    test('FR-26: a coordinator adds a user who can then sign in', () async {
      final staff = await directory();
      final noa = await addNoa(staff);
      final account = await staff.check(
        'NOA@goodtalk.example ',
        'noa-password-1',
      );
      expect(account?.id, noa.id);
      expect(account?.role, StaffRole.caregiver);
      expect(staff.users, hasLength(3));
    });

    test('passwords are saved hashed, never as typed', () async {
      final storage = MemoryStorage();
      final staff = await directory(storage);
      await addNoa(staff);
      final saved = storage.values.values.join();
      expect(saved, isNot(contains('noa-password-1')));
      expect(saved, isNot(contains(demoPassword)));
    });

    test('users and roles survive restarting the app', () async {
      final storage = MemoryStorage();
      final noa = await addNoa(await directory(storage));
      final again = await directory(storage);
      expect(again.userById(noa.id)?.name, 'נועה ישראלי');
      expect((await again.check(noa.email, 'noa-password-1'))?.id, noa.id);
    });

    test('an email can belong to one user only, whatever its case', () async {
      final staff = await directory();
      await expectLater(
        staff.addUser(
          by: coordinator,
          name: 'Other',
          email: ' Caregiver@GoodTalk.example',
          role: StaffRole.caregiver,
          password: 'long-enough',
        ),
        throwsA(isA<EmailTakenException>()),
      );
    });

    test(
      'a missing name, a malformed email or a short password is refused',
      () async {
        final staff = await directory();
        for (final (name, email, password) in [
          ('  ', 'a@goodtalk.example', 'long-enough'),
          (
            'א' * (StaffUser.maxNameLength + 1),
            'a@goodtalk.example',
            'long-enough',
          ),
          ('Ana', 'not-an-email', 'long-enough'),
          ('Ana', 'a@goodtalk.example', 'short'),
        ]) {
          await expectLater(
            staff.addUser(
              by: coordinator,
              name: name,
              email: email,
              role: StaffRole.caregiver,
              password: password,
            ),
            throwsA(isA<InvalidStaffUserException>()),
          );
        }
        expect(staff.users, hasLength(2));
      },
    );

    test(
      'FR-26: a coordinator changes a role, and it applies at sign-in',
      () async {
        final staff = await directory();
        await staff.changeRole(
          by: coordinator,
          userId: caregiver.id,
          role: StaffRole.coordinator,
        );
        final account = await staff.check(caregiver.email, demoPassword);
        expect(account?.role, StaffRole.coordinator);
      },
    );

    test('FR-26: a removed user can no longer sign in', () async {
      final staff = await directory();
      await staff.removeUser(by: coordinator, userId: caregiver.id);
      expect(await staff.check(caregiver.email, demoPassword), isNull);
      expect(staff.users, hasLength(1));
    });

    test('a caregiver may not change anything', () async {
      final staff = await directory();
      await expectLater(
        staff.addUser(
          by: caregiver,
          name: 'Ana',
          email: 'ana@goodtalk.example',
          role: StaffRole.coordinator,
          password: 'long-enough',
        ),
        throwsA(isA<StaffNotAllowedException>()),
      );
      await expectLater(
        staff.removeUser(by: caregiver, userId: coordinator.id),
        throwsA(isA<StaffNotAllowedException>()),
      );
    });

    test('the saved role decides, not the session', () async {
      final staff = await directory();
      final noa = await addNoa(staff, role: StaffRole.coordinator);
      await staff.changeRole(
        by: noa.account,
        userId: coordinator.id,
        role: StaffRole.caregiver,
      );
      // The old coordinator session is still around, but no longer counts.
      await expectLater(
        staff.removeUser(by: coordinator, userId: noa.id),
        throwsA(isA<StaffNotAllowedException>()),
      );
    });

    test('nobody removes or changes their own account', () async {
      final staff = await directory();
      await expectLater(
        staff.removeUser(by: coordinator, userId: coordinator.id),
        throwsA(isA<OwnAccountException>()),
      );
      await expectLater(
        staff.changeRole(
          by: coordinator,
          userId: coordinator.id,
          role: StaffRole.caregiver,
        ),
        throwsA(isA<OwnAccountException>()),
      );
    });

    test('a failed save changes nothing', () async {
      final storage = MemoryStorage();
      final staff = await directory(storage);
      storage.failing = true;
      await expectLater(addNoa(staff), throwsException);
      await expectLater(
        staff.removeUser(by: coordinator, userId: caregiver.id),
        throwsException,
      );
      expect(staff.users, hasLength(2));
    });

    test('reset brings back the demo accounts only', () async {
      final staff = await directory();
      await addNoa(staff);
      await staff.removeUser(by: coordinator, userId: caregiver.id);
      await staff.reset();
      expect(staff.users.map((u) => u.id), [coordinator.id, caregiver.id]);
    });
  });

  group('S-15 staff management', () {
    Future<TestApp> openStaffUsers(WidgetTester tester) async {
      final app = TestApp();
      await app.start(tester);
      await tester.signIn(coordinator);
      await tester.tapText(he.staffUsers);
      return app;
    }

    Finder field(String label) => find.widgetWithText(TextFormField, label);

    testWidgets('lists every user, with no actions on the coordinator\'s own', (
      tester,
    ) async {
      await openStaffUsers(tester);
      expect(find.text(DemoStaffAccounts.coordinatorName), findsOneWidget);
      expect(find.text(DemoStaffAccounts.caregiverName), findsOneWidget);
      expect(find.text(caregiver.email), findsOneWidget);
      expect(find.textContaining(he.yourAccount), findsOneWidget);
      // One remove button: the caregiver's, not the coordinator's own.
      expect(find.text(he.removeUser), findsOneWidget);
    });

    testWidgets('FR-26: an added user signs in with the right board', (
      tester,
    ) async {
      final app = await openStaffUsers(tester);
      await tester.tapText(he.addStaffUser);
      await tester.enterText(field('${he.staffName} *'), 'נועה ישראלי');
      await tester.enterText(field('${he.email} *'), 'noa@goodtalk.example');
      await tester.tapText(he.roleCoordinator);
      await tester.enterText(field('${he.firstPassword} *'), 'noa-password-1');
      await tester.tapText(he.save);
      expect(find.text(he.userAdded), findsOneWidget);
      expect(find.text('נועה ישראלי'), findsOneWidget);
      expect(app.staff.users, hasLength(3));

      // Back to the board, sign out, and sign in as Noa.
      await tester.tap(find.byType(BackButton));
      await tester.pumpAndSettle();
      await tester.tapText(he.signOut);
      await tester.tapText(he.staffSignIn);
      await tester.enterSignIn('noa@goodtalk.example', 'noa-password-1');
      expect(find.text(he.coordinatorBoard), findsOneWidget);
    });

    testWidgets(
      'missing details, a taken email and a short password are marked',
      (tester) async {
        final app = await openStaffUsers(tester);
        await tester.tapText(he.addStaffUser);
        await tester.tapText(he.save);
        expect(find.text(he.requiredField), findsNWidgets(3));

        await tester.enterText(field('${he.staffName} *'), 'Ana');
        await tester.enterText(field('${he.email} *'), caregiver.email);
        await tester.enterText(field('${he.firstPassword} *'), 'short');
        await tester.tapText(he.save);
        // The rule is shown as a hint, and again as the error.
        expect(find.text(he.passwordRule), findsOneWidget);
        expect(app.staff.users, hasLength(2));

        await tester.enterText(field('${he.firstPassword} *'), 'long-enough');
        await tester.tapText(he.save);
        expect(find.text(he.emailTaken), findsOneWidget);
        expect(app.staff.users, hasLength(2));
      },
    );

    testWidgets('FR-26: changing a role takes effect at the next sign-in', (
      tester,
    ) async {
      final app = await openStaffUsers(tester);
      await tester.tapText(he.roleCoordinator);
      expect(find.text(he.roleChanged), findsOneWidget);
      expect(app.staff.userById(caregiver.id)?.role, StaffRole.coordinator);
    });

    testWidgets(
      'FR-26: a removed user is asked about first, then can\'t sign in',
      (tester) async {
        final app = await openStaffUsers(tester);
        await tester.tapText(he.removeUser);
        expect(
          find.text(he.removeUserQuestion(DemoStaffAccounts.caregiverName)),
          findsOneWidget,
        );
        await tester.tap(
          find.descendant(
            of: find.byType(AlertDialog),
            matching: find.text(he.removeUser),
          ),
        );
        await tester.pumpAndSettle();
        expect(find.text(he.userRemoved), findsOneWidget);
        expect(app.staff.userById(caregiver.id), isNull);
        expect(
          await app.auth.signIn(caregiver.email, demoPassword),
          SignInResult.wrongCredentials,
        );
      },
    );

    testWidgets('a caregiver can\'t open staff management directly', (
      tester,
    ) async {
      await TestApp().start(tester);
      await tester.signIn(caregiver);
      tester
          .state<NavigatorState>(find.byType(Navigator).first)
          .pushNamed(StaffManagementScreen.route);
      await tester.pumpAndSettle();
      expect(find.text(he.noAccess), findsOneWidget);
      expect(find.text(he.addStaffUser), findsNothing);
    });

    testWidgets('a caregiver\'s board has no way to staff management', (
      tester,
    ) async {
      await TestApp().start(tester);
      await tester.signIn(caregiver);
      expect(find.text(he.staffUsers), findsNothing);
    });

    testWidgets('"Reset demo data" brings back the demo accounts', (
      tester,
    ) async {
      final app = await openStaffUsers(tester);
      await app.staff.removeUser(by: coordinator, userId: caregiver.id);
      await tester.pumpAndSettle();
      await tester.tap(find.byType(BackButton));
      await tester.pumpAndSettle();
      await tester.tapText(he.signOut);
      await tester.tapText(he.resetData);
      await tester.tap(find.widgetWithText(FilledButton, he.resetData));
      await tester.pumpAndSettle();
      expect(app.staff.userById(caregiver.id), isNotNull);
    });

    testWidgets('S-15 fits a phone', (tester) async {
      final app = TestApp();
      await app.start(tester, size: const Size(360, 740));
      await tester.signIn(coordinator);
      await tester.tap(find.byTooltip(he.staffUsers));
      await tester.pumpAndSettle();
      await tester.tapText(he.addStaffUser);
      expect(find.text('${he.firstPassword} *'), findsOneWidget);
    });
  });
}
