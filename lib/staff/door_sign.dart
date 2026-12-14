import 'package:flutter/material.dart';

import '../core/theme.dart';
import '../l10n/gen/app_localizations.dart';

/// A resident's room number, like the sign beside their door. It starts every
/// row about a resident, so staff can find somebody by room.
class DoorSign extends StatelessWidget {
  const DoorSign(this.room, {super.key, this.color = AppColors.primary});

  final String room;
  final Color color;

  @override
  Widget build(BuildContext context) {
    final texts = AppLocalizations.of(context);
    return Semantics(
      label: texts.roomNumber(room),
      excludeSemantics: true,
      child: Container(
        width: 60,
        height: 60,
        padding: const EdgeInsets.all(3),
        decoration: BoxDecoration(
          color: color,
          borderRadius: BorderRadius.circular(12),
        ),
        child: DecoratedBox(
          decoration: BoxDecoration(
            border: Border.all(color: Colors.white54),
            borderRadius: BorderRadius.circular(9),
          ),
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 4),
            child: FittedBox(
              fit: BoxFit.scaleDown,
              child: Column(
                children: [
                  Text(
                    texts.room,
                    style: const TextStyle(
                      fontSize: 13,
                      height: 1.2,
                      color: Colors.white,
                    ),
                  ),
                  Text(
                    room,
                    style: const TextStyle(
                      fontSize: 25,
                      height: 1.1,
                      fontWeight: FontWeight.w600,
                      color: Colors.white,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// A short state with an icon, on a color that says whether it needs work.
class Mark extends StatelessWidget {
  const Mark(this.icon, this.text, {super.key, this.color = AppColors.todo});

  final IconData icon;
  final String text;
  final Color color;

  @override
  Widget build(BuildContext context) => Container(
    padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
    decoration: BoxDecoration(
      color: color,
      borderRadius: BorderRadius.circular(8),
    ),
    child: Row(
      mainAxisSize: MainAxisSize.min,
      spacing: 6,
      children: [
        Icon(icon, size: 18, color: AppColors.ink),
        Flexible(child: Text(text, style: const TextStyle(fontSize: 15))),
      ],
    ),
  );
}
