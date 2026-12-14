import 'package:flutter/material.dart';

import '../core/app_scope.dart';
import '../core/theme.dart';
import '../l10n/gen/app_localizations.dart';

/// Returns to the start screen (HOME-12). It exists only while the app has no
/// login or device pairing, and is not part of the resident's design.
class DemoButton extends StatelessWidget {
  const DemoButton({super.key, this.color = AppColors.softInk});

  final Color color;

  @override
  Widget build(BuildContext context) => TextButton.icon(
    style: TextButton.styleFrom(
      foregroundColor: color,
      visualDensity: VisualDensity.compact,
    ),
    onPressed: () {
      AppScope.read(context).speechOut.stop();
      Navigator.of(context).popUntil((route) => route.isFirst);
    },
    icon: const Icon(Icons.logout_rounded, size: 18),
    label: Text(AppLocalizations.of(context).demo),
  );
}
