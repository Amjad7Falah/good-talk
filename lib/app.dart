import 'package:flutter/material.dart';

import 'core/alert_service.dart';
import 'core/app_scope.dart';
import 'core/app_store.dart';
import 'core/conversation/reply_source.dart';
import 'core/speech.dart';
import 'core/speech_in.dart';
import 'core/staff_auth.dart';
import 'core/staff_directory.dart';
import 'core/theme.dart';
import 'l10n/gen/app_localizations.dart';
import 'staff/coordinator_board_screen.dart';
import 'staff/deletion_record_screen.dart';
import 'staff/staff_access.dart';
import 'staff/staff_management_screen.dart';
import 'start/start_screen.dart';

/// Root widget. The start and staff screens use [locale]; a resident's screens
/// switch to that resident's language (see `ResidentLanguageScope`).
///
/// Named routes exist so that an address typed in the browser goes through the
/// same checks as a button: every staff screen guards itself (`StaffOnly`).
class GoodTalkApp extends StatelessWidget {
  const GoodTalkApp({
    super.key,
    required this.store,
    required this.alerts,
    required this.speechOut,
    required this.speechIn,
    required this.auth,
    required this.staff,
    this.replySource,
    this.locale = const Locale('he'),
  });

  final AppStore store;
  final AlertService alerts;
  final SpeechOut speechOut;
  final SpeechIn speechIn;
  final AuthService auth;
  final StaffDirectory staff;
  final ReplySource? replySource;
  final Locale locale;

  @override
  Widget build(BuildContext context) => AppScope(
    store: store,
    alerts: alerts,
    speechOut: speechOut,
    speechIn: speechIn,
    auth: auth,
    staff: staff,
    replySource: replySource,
    child: IdleSignOut(
      auth: auth,
      child: MaterialApp(
        onGenerateTitle: (context) => AppLocalizations.of(context).appTitle,
        locale: locale,
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        debugShowCheckedModeBanner: false,
        theme: buildTheme(),
        routes: {
          '/': (_) => const StartScreen(),
          StaffHomeScreen.route: (_) => const StaffHomeScreen(),
          CoordinatorBoardScreen.route: (_) => const CoordinatorBoardScreen(),
          StaffManagementScreen.route: (_) => const StaffManagementScreen(),
          DeletionRecordScreen.route: (_) => const DeletionRecordScreen(),
        },
        // An unknown address leads to the start screen, not to an error.
        onUnknownRoute: (_) =>
            MaterialPageRoute<void>(builder: (_) => const StartScreen()),
      ),
    ),
  );
}
