import 'dart:convert';
import 'dart:math';

import 'package:crypto/crypto.dart';
import 'package:flutter/foundation.dart';

import 'app_store.dart' show newId;
import 'demo_accounts.dart';
import 'staff_auth.dart';
import 'storage.dart';

/// Thrown when the person making a change may not make it: not a coordinator,
/// or no longer a staff user.
class StaffNotAllowedException implements Exception {}

/// Thrown when a coordinator tries to remove or change their own account.
class OwnAccountException implements Exception {}

/// Thrown when a change would leave nobody who can manage staff.
class LastCoordinatorException implements Exception {}

/// Thrown when another user already has the email.
class EmailTakenException implements Exception {}

/// Thrown when a name, email or password breaks the rules in PRD 8.
class InvalidStaffUserException implements Exception {}

/// A staff member who can sign in (main PRD: StaffUser, FR-26).
///
/// The password is kept as a salted SHA-256 hash, never as typed. That is still
/// a demo: a real provider (Firebase Authentication) keeps passwords, not the
/// app (see `HANDOFF.md`, Staff login).
@immutable
class StaffUser {
  const StaffUser({
    required this.id,
    required this.name,
    required this.email,
    required this.role,
    required this.salt,
    required this.passwordHash,
  });

  factory StaffUser.create({
    required String name,
    required String email,
    required StaffRole role,
    required String password,
    String? id,
  }) {
    final salt = _newSalt();
    return StaffUser(
      id: id ?? newId(),
      name: name.trim(),
      email: AuthService.normalizeEmail(email),
      role: role,
      salt: salt,
      passwordHash: _hash(salt, password),
    );
  }

  factory StaffUser.fromJson(Map<String, dynamic> json) => StaffUser(
    id: json['id'] as String,
    name: json['name'] as String,
    email: json['email'] as String,
    role: StaffRole.values.byName(json['role'] as String),
    salt: json['salt'] as String,
    passwordHash: json['passwordHash'] as String,
  );

  static const maxNameLength = 60;
  static const minPasswordLength = 8;
  static final emailShape = RegExp(r'^[^@\s]+@[^@\s]+\.[^@\s]+$');

  final String id;
  final String name;
  final String email;
  final StaffRole role;
  final String salt;
  final String passwordHash;

  StaffAccount get account => StaffAccount(id: id, email: email, role: role);

  bool hasPassword(String password) => _hash(salt, password) == passwordHash;

  StaffUser withRole(StaffRole role) => StaffUser(
    id: id,
    name: name,
    email: email,
    role: role,
    salt: salt,
    passwordHash: passwordHash,
  );

  Map<String, dynamic> toJson() => {
    'id': id,
    'name': name,
    'email': email,
    'role': role.name,
    'salt': salt,
    'passwordHash': passwordHash,
  };

  static String _newSalt() {
    final random = Random.secure();
    return base64Url.encode([for (var i = 0; i < 16; i++) random.nextInt(256)]);
  }

  static String _hash(String salt, String password) =>
      sha256.convert(utf8.encode('$salt:$password')).toString();
}

/// The staff users, saved on the device (FR-26, S-15). It is also where
/// sign-in checks a password.
///
/// Every change is checked here, not only on the screen: only a coordinator
/// who is still a staff user may change anything, never their own account,
/// and there is always at least one coordinator. The server must check the same
/// once it exists.
class StaffDirectory extends ChangeNotifier implements StaffAccounts {
  StaffDirectory(this._storage);

  static const _key = 'staffUsers';

  final KeyValueStorage _storage;
  List<StaffUser> _users = const [];

  /// Coordinators first, then by name.
  List<StaffUser> get users => List.unmodifiable(
    [..._users]..sort((a, b) {
      if (a.role != b.role) return a.role == StaffRole.coordinator ? -1 : 1;
      return a.name.compareTo(b.name);
    }),
  );

  Future<void> load() async {
    final saved = await _storage.read(_key);
    if (saved == null) return reset();
    _users = [
      for (final item in jsonDecode(saved) as List)
        StaffUser.fromJson(item as Map<String, dynamic>),
    ];
    notifyListeners();
  }

  /// Back to the two fictional demo accounts (PROF-10, "Reset demo data").
  Future<void> reset() => _save([
    for (final (account, name) in [
      (DemoStaffAccounts.caregiver, DemoStaffAccounts.caregiverName),
      (DemoStaffAccounts.coordinator, DemoStaffAccounts.coordinatorName),
    ])
      StaffUser.create(
        id: account.id,
        name: name,
        email: account.email,
        role: account.role,
        password: DemoStaffAccounts.password,
      ),
  ]);

  StaffUser? userById(String id) => _users.where((u) => u.id == id).firstOrNull;

  bool emailTaken(String email) {
    final normalized = AuthService.normalizeEmail(email);
    return _users.any((user) => user.email == normalized);
  }

  @override
  Future<StaffAccount?> check(String email, String password) async {
    final normalized = AuthService.normalizeEmail(email);
    final user = _users.where((u) => u.email == normalized).firstOrNull;
    if (user == null || !user.hasPassword(password)) return null;
    return user.account;
  }

  /// Adds a staff user who can then sign in with [password]. Nothing changes
  /// if saving fails.
  Future<StaffUser> addUser({
    required StaffAccount by,
    required String name,
    required String email,
    required StaffRole role,
    required String password,
  }) async {
    _checkCoordinator(by);
    final trimmed = name.trim();
    final normalized = AuthService.normalizeEmail(email);
    if (trimmed.isEmpty ||
        trimmed.length > StaffUser.maxNameLength ||
        !StaffUser.emailShape.hasMatch(normalized) ||
        password.length < StaffUser.minPasswordLength) {
      throw InvalidStaffUserException();
    }
    if (emailTaken(normalized)) throw EmailTakenException();
    final user = StaffUser.create(
      name: trimmed,
      email: normalized,
      role: role,
      password: password,
    );
    await _save([..._users, user]);
    return user;
  }

  Future<void> changeRole({
    required StaffAccount by,
    required String userId,
    required StaffRole role,
  }) async {
    final user = _changeable(by, userId);
    if (user.role == role) return;
    if (user.role == StaffRole.coordinator) _keepOneCoordinator(without: user);
    await _save([
      for (final u in _users) u.id == userId ? u.withRole(role) : u,
    ]);
  }

  /// The removed user can no longer sign in.
  Future<void> removeUser({
    required StaffAccount by,
    required String userId,
  }) async {
    final user = _changeable(by, userId);
    if (user.role == StaffRole.coordinator) _keepOneCoordinator(without: user);
    await _save([
      for (final u in _users)
        if (u.id != userId) u,
    ]);
  }

  StaffUser _changeable(StaffAccount by, String userId) {
    _checkCoordinator(by);
    if (by.id == userId) throw OwnAccountException();
    final user = userById(userId);
    if (user == null) throw InvalidStaffUserException();
    return user;
  }

  void _checkCoordinator(StaffAccount by) {
    // The saved user decides, not the session: a removed or demoted account
    // may still be signed in somewhere.
    if (userById(by.id)?.role != StaffRole.coordinator) {
      throw StaffNotAllowedException();
    }
  }

  void _keepOneCoordinator({required StaffUser without}) {
    final others = _users.where(
      (u) => u.id != without.id && u.role == StaffRole.coordinator,
    );
    if (others.isEmpty) throw LastCoordinatorException();
  }

  Future<void> _save(List<StaffUser> users) async {
    await _storage.write(
      _key,
      jsonEncode([for (final user in users) user.toJson()]),
    );
    _users = users;
    notifyListeners();
  }
}
