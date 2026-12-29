import 'staff_auth.dart';

/// The fictional staff accounts the demo starts with (GTAI-11). They are the
/// first two users of `StaffDirectory`, and come back with "Reset demo data".
///
/// **This is not security.** The accounts and the password are written in the
/// app and in the README, so anyone can read them. They stand in for Firebase
/// Authentication (email, password and a verification code, FR-34) until the
/// backend exists, and must never hold a real person's details or password.
abstract final class DemoStaffAccounts {
  static const password = 'GoodTalk-Demo-2026';

  static const caregiver = StaffAccount(
    id: 'demo-caregiver',
    email: 'caregiver@goodtalk.example',
    role: StaffRole.caregiver,
  );
  static const caregiverName = 'דנה כהן';

  static const coordinator = StaffAccount(
    id: 'demo-coordinator',
    email: 'coordinator@goodtalk.example',
    role: StaffRole.coordinator,
  );
  static const coordinatorName = 'רונית אברהם';

  static const all = [caregiver, coordinator];
}
