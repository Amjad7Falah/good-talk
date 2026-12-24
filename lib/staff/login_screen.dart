import 'package:flutter/material.dart';

import '../core/app_scope.dart';
import '../core/staff_auth.dart';
import '../core/theme.dart';
import '../l10n/gen/app_localizations.dart';

/// Staff sign-in (FR-34, GTAI-11). Shown by `StaffOnly` whenever a staff screen
/// is opened with nobody signed in; once sign-in succeeds, that screen appears
/// in its place.
///
/// Demo only: the accounts are fictional and checked on the device. See
/// `DemoStaffAccounts`.
class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  static final _emailShape = RegExp(r'^[^@\s]+@[^@\s]+\.[^@\s]+$');

  final _form = GlobalKey<FormState>();
  final _email = TextEditingController();
  final _password = TextEditingController();
  String? _error;
  var _busy = false;

  @override
  void dispose() {
    _email.dispose();
    _password.dispose();
    super.dispose();
  }

  Future<void> _signIn() async {
    if (_busy || !_form.currentState!.validate()) return;
    final texts = AppLocalizations.of(context);
    final auth = AppScope.read(context).auth;
    setState(() {
      _busy = true;
      _error = null;
    });
    final result = await auth.signIn(_email.text, _password.text);
    if (!mounted) return;
    setState(() {
      _busy = false;
      _error = switch (result) {
        SignInResult.signedIn => null,
        SignInResult.wrongCredentials => texts.wrongCredentials,
        SignInResult.unavailable => texts.signInFailed,
      };
      if (result == SignInResult.wrongCredentials) _password.clear();
    });
  }

  @override
  Widget build(BuildContext context) {
    final texts = AppLocalizations.of(context);
    final error = _error;
    return Scaffold(
      appBar: AppBar(title: Text(texts.staffSignIn)),
      body: Center(
        child: SingleChildScrollView(
          padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 20),
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 460),
            child: Form(
              key: _form,
              child: AutofillGroup(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  spacing: 16,
                  children: [
                    Text(
                      texts.demoSignInNotice,
                      style: const TextStyle(
                        fontSize: 16,
                        color: AppColors.softInk,
                      ),
                    ),
                    TextFormField(
                      controller: _email,
                      // Emails and passwords read left to right in every
                      // language.
                      textDirection: TextDirection.ltr,
                      keyboardType: TextInputType.emailAddress,
                      autocorrect: false,
                      enableSuggestions: false,
                      textInputAction: TextInputAction.next,
                      autofillHints: const [AutofillHints.email],
                      decoration: InputDecoration(labelText: texts.email),
                      validator: (value) {
                        final email = value?.trim() ?? '';
                        if (email.isEmpty) return texts.requiredField;
                        if (!_emailShape.hasMatch(email)) {
                          return texts.invalidEmail;
                        }
                        return null;
                      },
                    ),
                    TextFormField(
                      controller: _password,
                      textDirection: TextDirection.ltr,
                      obscureText: true,
                      autocorrect: false,
                      enableSuggestions: false,
                      textInputAction: TextInputAction.done,
                      autofillHints: const [AutofillHints.password],
                      decoration: InputDecoration(labelText: texts.password),
                      validator: (value) =>
                          (value ?? '').isEmpty ? texts.requiredField : null,
                      onFieldSubmitted: (_) => _signIn(),
                    ),
                    if (error != null)
                      Semantics(
                        liveRegion: true,
                        // On white: 8.3:1, where the page's green is under 7:1.
                        child: Container(
                          padding: const EdgeInsetsDirectional.symmetric(
                            horizontal: 14,
                            vertical: 10,
                          ),
                          decoration: BoxDecoration(
                            color: AppColors.surface,
                            borderRadius: BorderRadius.circular(10),
                          ),
                          child: Text(
                            error,
                            style: const TextStyle(
                              fontSize: 17,
                              color: AppColors.help,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ),
                      ),
                    FilledButton.icon(
                      onPressed: _busy ? null : _signIn,
                      icon: const Icon(Icons.login_rounded),
                      label: Text(texts.signIn),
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
