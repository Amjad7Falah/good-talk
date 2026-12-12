import 'package:flutter/material.dart';

import 'l10n/gen/app_localizations.dart';

/// Root widget. Text direction follows [locale]: Hebrew and Arabic are
/// right-to-left, Russian is left-to-right.
class GoodTalkApp extends StatelessWidget {
  const GoodTalkApp({super.key, this.locale = const Locale('he')});

  final Locale locale;

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      onGenerateTitle: (context) => AppLocalizations.of(context).appTitle,
      locale: locale,
      localizationsDelegates: AppLocalizations.localizationsDelegates,
      supportedLocales: AppLocalizations.supportedLocales,
      debugShowCheckedModeBanner: false,
      home: const _PlaceholderScreen(),
    );
  }
}

/// Shows only the app name. Replaced by the resident home screen (S-1).
class _PlaceholderScreen extends StatelessWidget {
  const _PlaceholderScreen();

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      body: SafeArea(
        child: Center(
          child: Text(
            AppLocalizations.of(context).appTitle,
            textAlign: TextAlign.center,
            style: const TextStyle(fontSize: 56, color: Colors.black),
          ),
        ),
      ),
    );
  }
}
