import 'dart:async';

import 'package:flutter/material.dart';

import '../core/app_scope.dart';
import '../core/staff_auth.dart';
import '../core/theme.dart';
import '../l10n/gen/app_localizations.dart';
import 'coordinator_board_screen.dart';
import 'login_screen.dart';
import 'staff_board_screen.dart';

/// Guards a staff screen (GTAI-11, FR-34). With nobody signed in it shows the
/// sign-in screen; with a role not in [allowed] it shows "no access".
///
/// Each staff screen wraps itself in this, so opening one directly (a pushed
/// route, a URL in the browser) is checked the same way as opening it from a
/// button. On this device only: the server must check again (NFR-4).
class StaffOnly extends StatelessWidget {
  const StaffOnly({super.key, required this.allowed, required this.child});

  /// Both roles: the screens every staff member may see.
  static const anyRole = {StaffRole.caregiver, StaffRole.coordinator};

  final Set<StaffRole> allowed;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final account = AppScope.of(context).auth.current;
    if (account == null) return const LoginScreen();
    if (!allowed.contains(account.role)) return const _NoAccessScreen();
    return child;
  }
}

/// Where "Staff sign-in" on the start screen leads: the board for the role
/// that signed in.
class StaffHomeScreen extends StatelessWidget {
  const StaffHomeScreen({super.key});

  static const route = '/staff';

  @override
  Widget build(BuildContext context) => StaffOnly(
    allowed: StaffOnly.anyRole,
    child: switch (AppScope.of(context).auth.current?.role) {
      StaffRole.coordinator => const CoordinatorBoardScreen(),
      _ => const StaffBoardScreen(),
    },
  );
}

class _NoAccessScreen extends StatelessWidget {
  const _NoAccessScreen();

  @override
  Widget build(BuildContext context) {
    final texts = AppLocalizations.of(context);
    return Scaffold(
      appBar: AppBar(actions: const [SignOutButton(), SizedBox(width: 8)]),
      body: Center(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            spacing: 12,
            children: [
              const Icon(
                Icons.lock_outline_rounded,
                size: 48,
                color: AppColors.softInk,
              ),
              Text(
                texts.noAccess,
                textAlign: TextAlign.center,
                style: const TextStyle(fontSize: 21),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// Ends the session and returns to the start screen.
class SignOutButton extends StatelessWidget {
  const SignOutButton({super.key, this.color = AppColors.softInk});

  final Color color;

  @override
  Widget build(BuildContext context) => TextButton.icon(
    style: TextButton.styleFrom(
      foregroundColor: color,
      visualDensity: VisualDensity.compact,
    ),
    onPressed: () {
      final scope = AppScope.read(context);
      scope.speechOut.stop();
      // Leave the staff screens first, so none of them is left showing the
      // sign-in screen behind the start screen.
      Navigator.of(context).popUntil((route) => route.isFirst);
      scope.auth.signOut();
    },
    icon: const Icon(Icons.logout_rounded, size: 18),
    label: Text(AppLocalizations.of(context).signOut),
  );
}

/// Signs staff out after [limit] without a touch (FR-34, NFR-4: 15 minutes).
/// The staff screens then show the sign-in screen in place of their data.
class IdleSignOut extends StatefulWidget {
  const IdleSignOut({
    super.key,
    required this.auth,
    required this.child,
    this.limit = const Duration(minutes: 15),
  });

  final AuthService auth;
  final Duration limit;
  final Widget child;

  @override
  State<IdleSignOut> createState() => _IdleSignOutState();
}

class _IdleSignOutState extends State<IdleSignOut> {
  Timer? _timer;

  @override
  void initState() {
    super.initState();
    widget.auth.addListener(_restart);
    _restart();
  }

  @override
  void didUpdateWidget(IdleSignOut old) {
    super.didUpdateWidget(old);
    if (old.auth != widget.auth) {
      old.auth.removeListener(_restart);
      widget.auth.addListener(_restart);
      _restart();
    }
  }

  @override
  void dispose() {
    widget.auth.removeListener(_restart);
    _timer?.cancel();
    super.dispose();
  }

  void _restart() {
    _timer?.cancel();
    _timer = widget.auth.isSignedIn
        ? Timer(widget.limit, widget.auth.signOut)
        : null;
  }

  @override
  Widget build(BuildContext context) => Listener(
    behavior: HitTestBehavior.translucent,
    onPointerDown: (_) => _restart(),
    child: widget.child,
  );
}
