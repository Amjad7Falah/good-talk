import 'package:flutter/material.dart';

import 'core/alert_service.dart';
import 'core/app_scope.dart';
import 'core/app_store.dart';
import 'core/conversation/reply_source.dart';
import 'core/speech.dart';
import 'core/speech_in.dart';
import 'core/theme.dart';
import 'l10n/gen/app_localizations.dart';
import 'start/start_screen.dart';

/// Root widget. The start and staff screens use [locale]; a resident's screens
/// switch to that resident's language (see `ResidentLanguageScope`).
class GoodTalkApp extends StatelessWidget {
  const GoodTalkApp({
    super.key,
    required this.store,
    required this.alerts,
    required this.speechOut,
    required this.speechIn,
    this.replySource,
    this.locale = const Locale('he'),
  });

  final AppStore store;
  final AlertService alerts;
  final SpeechOut speechOut;
  final SpeechIn speechIn;
  final ReplySource? replySource;
  final Locale locale;

  @override
  Widget build(BuildContext context) => AppScope(
    store: store,
    alerts: alerts,
    speechOut: speechOut,
    speechIn: speechIn,
    replySource: replySource,
    child: MaterialApp(
      onGenerateTitle: (context) => AppLocalizations.of(context).appTitle,
      locale: locale,
      localizationsDelegates: AppLocalizations.localizationsDelegates,
      supportedLocales: AppLocalizations.supportedLocales,
      debugShowCheckedModeBanner: false,
      theme: buildTheme(),
      home: const StartScreen(),
    ),
  );
}
