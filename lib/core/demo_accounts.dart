import 'staff_auth.dart';

/// Fictional staff accounts for the demo only (GTAI-11).
///
/// **This is not security.** The accounts and the password are written in the
/// app and in the README, so anyone can read them. They stand in for Firebase
/// Authentication (email, password and a verification code, FR-34) until the
/// backend exists, and must never hold a real person's details or password.
class DemoStaffAccounts implements StaffAccounts {
  const DemoStaffAccounts();

  static const password = 'GoodTalk-Demo-2026';

  static const caregiver = StaffAccount(
    id: 'demo-caregiver',
    email: 'caregiver@goodtalk.example',
    role: StaffRole.caregiver,
  );

  static const coordinator = StaffAccount(
    id: 'demo-coordinator',
    email: 'coordinator@goodtalk.example',
    role: StaffRole.coordinator,
  );

  static const all = [caregiver, coordinator];

  @override
  Future<StaffAccount?> check(String email, String password) async {
    if (password != DemoStaffAccounts.password) return null;
    for (final account in all) {
      if (account.email == email) return account;
    }
    return null;
  }
}
