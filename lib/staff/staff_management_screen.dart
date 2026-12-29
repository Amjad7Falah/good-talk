import 'package:flutter/material.dart';

import '../core/app_scope.dart';
import '../core/staff_auth.dart';
import '../core/staff_directory.dart';
import '../core/theme.dart';
import '../l10n/gen/app_localizations.dart';
import 'staff_access.dart';

String roleLabel(AppLocalizations texts, StaffRole role) => switch (role) {
  StaffRole.caregiver => texts.roleCaregiver,
  StaffRole.coordinator => texts.roleCoordinator,
};

/// S-15 Staff management (FR-26): the coordinator adds and removes staff users
/// and sets their role. Coordinators only.
class StaffManagementScreen extends StatelessWidget {
  const StaffManagementScreen({super.key});

  static const route = '/staff-users';

  @override
  Widget build(BuildContext context) {
    final texts = AppLocalizations.of(context);
    final scope = AppScope.of(context);
    final me = scope.auth.current;
    final users = scope.staff.users;
    return StaffOnly(
      allowed: const {StaffRole.coordinator},
      child: Scaffold(
        appBar: AppBar(title: Text(texts.staffUsers)),
        body: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 820),
            child: ListView(
              padding: const EdgeInsetsDirectional.fromSTEB(16, 16, 16, 32),
              children: [
                Align(
                  alignment: AlignmentDirectional.centerStart,
                  child: FilledButton.icon(
                    onPressed: () => Navigator.of(context).push(
                      MaterialPageRoute<void>(
                        builder: (_) => const AddStaffUserScreen(),
                      ),
                    ),
                    icon: const Icon(Icons.person_add_alt_1_rounded),
                    label: Text(texts.addStaffUser),
                  ),
                ),
                const SizedBox(height: 16),
                for (final user in users)
                  Padding(
                    padding: const EdgeInsets.only(bottom: 12),
                    child: _UserCard(user: user, isMe: user.id == me?.id),
                  ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _UserCard extends StatelessWidget {
  const _UserCard({required this.user, required this.isMe});

  final StaffUser user;
  final bool isMe;

  Future<void> _change(
    BuildContext context,
    Future<void> Function(StaffDirectory staff, StaffAccount by) change,
    String done,
  ) async {
    final texts = AppLocalizations.of(context);
    final scope = AppScope.read(context);
    final messenger = ScaffoldMessenger.of(context);
    final me = scope.auth.current;
    if (me == null) return;
    String message;
    try {
      await change(scope.staff, me);
      message = done;
    } on LastCoordinatorException {
      message = texts.lastCoordinator;
    } on Object catch (error) {
      debugPrint('Staff change not saved: ${error.runtimeType}');
      message = texts.saveFailed;
    }
    messenger.showSnackBar(SnackBar(content: Text(message)));
  }

  Future<void> _remove(BuildContext context) async {
    final texts = AppLocalizations.of(context);
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        content: Text(texts.removeUserQuestion(user.name)),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: Text(texts.cancel),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(context, true),
            child: Text(texts.removeUser),
          ),
        ],
      ),
    );
    if (confirmed != true || !context.mounted) return;
    await _change(
      context,
      (staff, by) => staff.removeUser(by: by, userId: user.id),
      texts.userRemoved,
    );
  }

  @override
  Widget build(BuildContext context) {
    final texts = AppLocalizations.of(context);
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Wrap(
          alignment: WrapAlignment.spaceBetween,
          crossAxisAlignment: WrapCrossAlignment.center,
          spacing: 16,
          runSpacing: 12,
          children: [
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              spacing: 4,
              children: [
                Text(
                  user.name,
                  style: const TextStyle(
                    fontSize: 20,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                Text(
                  user.email,
                  textDirection: TextDirection.ltr,
                  style: const TextStyle(
                    fontSize: 16,
                    color: AppColors.softInk,
                  ),
                ),
                if (isMe)
                  Text(
                    '${roleLabel(texts, user.role)} · ${texts.yourAccount}',
                    style: const TextStyle(fontSize: 16),
                  ),
              ],
            ),
            // Nobody changes or removes their own account here.
            if (!isMe)
              Wrap(
                spacing: 8,
                runSpacing: 8,
                crossAxisAlignment: WrapCrossAlignment.center,
                children: [
                  SegmentedButton<StaffRole>(
                    segments: [
                      for (final role in StaffRole.values)
                        ButtonSegment(
                          value: role,
                          label: Text(roleLabel(texts, role)),
                        ),
                    ],
                    selected: {user.role},
                    onSelectionChanged: (choice) => _change(
                      context,
                      (staff, by) => staff.changeRole(
                        by: by,
                        userId: user.id,
                        role: choice.single,
                      ),
                      texts.roleChanged,
                    ),
                  ),
                  TextButton.icon(
                    style: TextButton.styleFrom(
                      foregroundColor: AppColors.help,
                    ),
                    onPressed: () => _remove(context),
                    icon: const Icon(Icons.person_remove_rounded),
                    label: Text(texts.removeUser),
                  ),
                ],
              ),
          ],
        ),
      ),
    );
  }
}

/// Adds a staff user with a first password, which the coordinator passes on.
class AddStaffUserScreen extends StatefulWidget {
  const AddStaffUserScreen({super.key});

  @override
  State<AddStaffUserScreen> createState() => _AddStaffUserScreenState();
}

class _AddStaffUserScreenState extends State<AddStaffUserScreen> {
  final _form = GlobalKey<FormState>();
  final _name = TextEditingController();
  final _email = TextEditingController();
  final _password = TextEditingController();
  var _role = StaffRole.caregiver;
  String? _emailError;
  var _busy = false;

  @override
  void dispose() {
    _name.dispose();
    _email.dispose();
    _password.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    setState(() => _emailError = null);
    if (_busy || !_form.currentState!.validate()) return;
    final texts = AppLocalizations.of(context);
    final scope = AppScope.read(context);
    final me = scope.auth.current;
    final navigator = Navigator.of(context);
    final messenger = ScaffoldMessenger.of(context);
    if (me == null) return;
    setState(() => _busy = true);
    try {
      await scope.staff.addUser(
        by: me,
        name: _name.text,
        email: _email.text,
        role: _role,
        password: _password.text,
      );
      messenger.showSnackBar(SnackBar(content: Text(texts.userAdded)));
      navigator.pop();
    } on EmailTakenException {
      if (mounted) setState(() => _emailError = texts.emailTaken);
    } on Object catch (error) {
      debugPrint('Staff user not added: ${error.runtimeType}');
      messenger.showSnackBar(SnackBar(content: Text(texts.saveFailed)));
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final texts = AppLocalizations.of(context);
    return StaffOnly(
      allowed: const {StaffRole.coordinator},
      child: Scaffold(
        appBar: AppBar(title: Text(texts.addStaffUser)),
        body: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 20),
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 520),
              child: Form(
                key: _form,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  spacing: 16,
                  children: [
                    TextFormField(
                      controller: _name,
                      maxLength: StaffUser.maxNameLength,
                      textInputAction: TextInputAction.next,
                      decoration: InputDecoration(
                        labelText: '${texts.staffName} *',
                      ),
                      validator: (value) => (value ?? '').trim().isEmpty
                          ? texts.requiredField
                          : null,
                    ),
                    TextFormField(
                      controller: _email,
                      textDirection: TextDirection.ltr,
                      keyboardType: TextInputType.emailAddress,
                      autocorrect: false,
                      enableSuggestions: false,
                      textInputAction: TextInputAction.next,
                      decoration: InputDecoration(
                        labelText: '${texts.email} *',
                        errorText: _emailError,
                      ),
                      validator: (value) {
                        final email = value?.trim() ?? '';
                        if (email.isEmpty) return texts.requiredField;
                        if (!StaffUser.emailShape.hasMatch(email)) {
                          return texts.invalidEmail;
                        }
                        return null;
                      },
                    ),
                    Text(
                      texts.role,
                      style: const TextStyle(
                        fontSize: 16,
                        color: AppColors.softInk,
                      ),
                    ),
                    SegmentedButton<StaffRole>(
                      segments: [
                        for (final role in StaffRole.values)
                          ButtonSegment(
                            value: role,
                            label: Text(roleLabel(texts, role)),
                          ),
                      ],
                      selected: {_role},
                      onSelectionChanged: (choice) =>
                          setState(() => _role = choice.single),
                    ),
                    TextFormField(
                      controller: _password,
                      textDirection: TextDirection.ltr,
                      obscureText: true,
                      autocorrect: false,
                      enableSuggestions: false,
                      decoration: InputDecoration(
                        labelText: '${texts.firstPassword} *',
                        helperText: texts.passwordRule,
                      ),
                      validator: (value) {
                        final password = value ?? '';
                        if (password.isEmpty) return texts.requiredField;
                        if (password.length < StaffUser.minPasswordLength) {
                          return texts.passwordRule;
                        }
                        return null;
                      },
                      onFieldSubmitted: (_) => _save(),
                    ),
                    FilledButton.icon(
                      onPressed: _busy ? null : _save,
                      icon: const Icon(Icons.check_rounded),
                      label: Text(texts.save),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
