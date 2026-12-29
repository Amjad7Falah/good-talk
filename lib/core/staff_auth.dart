import 'package:flutter/foundation.dart';

/// What a signed-in staff member may do (PRD section 4, FR-34).
///
/// The role comes from the account that signed in, never from the screen that
/// was opened. In this demo the check runs on the device only; the PRD needs
/// it on the server too (see `HANDOFF.md`, Staff login).
enum StaffRole {
  /// Staff on the ward: sees the board and alerts, answers alerts, and reads
  /// profiles without changing them.
  caregiver,

  /// Everything a caregiver does, plus creating and editing profiles and
  /// recording consent.
  coordinator;

  bool get canEditProfiles => this == coordinator;
}

/// A staff member who has signed in. Holds no password.
@immutable
class StaffAccount {
  const StaffAccount({
    required this.id,
    required this.email,
    required this.role,
  });

  final String id;
  final String email;
  final StaffRole role;
}

/// Checks an email and password. The demo has `StaffDirectory`, saved on the
/// device; a real provider (Firebase Authentication) takes its place later.
abstract interface class StaffAccounts {
  /// The account, or null when the email or password is wrong.
  Future<StaffAccount?> check(String email, String password);
}

enum SignInResult {
  signedIn,

  /// Wrong email or password. The screen doesn't say which, so it can't be
  /// used to find out which emails have accounts.
  wrongCredentials,

  /// The check itself failed, for example with no connection.
  unavailable,
}

/// Who is signed in on this device. Kept in memory only: closing or reloading
/// the app signs the user out.
class AuthService extends ChangeNotifier {
  AuthService(this._accounts);

  final StaffAccounts _accounts;
  StaffAccount? _current;

  StaffAccount? get current => _current;
  bool get isSignedIn => _current != null;

  /// Emails are compared without case or surrounding spaces.
  static String normalizeEmail(String email) => email.trim().toLowerCase();

  Future<SignInResult> signIn(String email, String password) async {
    StaffAccount? account;
    try {
      account = await _accounts.check(normalizeEmail(email), password);
    } on Object {
      return SignInResult.unavailable;
    }
    if (account == null) return SignInResult.wrongCredentials;
    _current = account;
    notifyListeners();
    return SignInResult.signedIn;
  }

  void signOut() {
    if (_current == null) return;
    _current = null;
    notifyListeners();
  }
}
