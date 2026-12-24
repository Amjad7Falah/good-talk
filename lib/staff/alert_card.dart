import 'package:flutter/material.dart';

import '../core/app_scope.dart';
import '../core/israel_time.dart';
import '../core/models.dart';
import '../core/theme.dart';
import '../l10n/gen/app_localizations.dart';
import 'door_sign.dart';
import 'staff_access.dart';

/// One alert, with the next step staff can take (BOARD-2 to BOARD-4).
class AlertCard extends StatelessWidget {
  const AlertCard({super.key, required this.alert});

  final Alert alert;

  @override
  Widget build(BuildContext context) {
    final texts = AppLocalizations.of(context);
    final scope = AppScope.of(context);
    final resident = scope.store.residentById(alert.residentId);
    final urgent = alert.isOpen && alert.isHelpCall;
    final (icon, type) = switch (alert.type) {
      AlertType.distress => (Icons.warning_rounded, texts.alertDistress),
      AlertType.button => (
        Icons.notifications_active_rounded,
        texts.alertButton,
      ),
      AlertType.setup => (Icons.mic_off_rounded, texts.alertSetup),
    };
    final handledAt = alert.handledAt;
    return Card(
      color: urgent ? AppColors.helpTint : AppColors.surface,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(14),
        side: BorderSide(
          color: urgent ? AppColors.help : AppColors.line,
          width: urgent ? 2 : 1,
        ),
      ),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: LayoutBuilder(
          builder: (context, size) {
            final wide = size.maxWidth >= 560;
            final action = switch (alert.status) {
              AlertStatus.sent => FilledButton.icon(
                onPressed: () => scope.alerts.acknowledge(alert.id),
                icon: const Icon(Icons.directions_walk_rounded),
                label: Text(texts.onMyWay),
              ),
              AlertStatus.acknowledged => FilledButton.icon(
                onPressed: () => scope.alerts.markHandled(alert.id),
                icon: const Icon(Icons.check_rounded),
                label: Text(texts.handledAction),
              ),
              AlertStatus.pending || AlertStatus.handled => null,
            };
            final status = Text(switch (alert.status) {
              AlertStatus.pending || AlertStatus.sent => texts.statusSent,
              AlertStatus.acknowledged => texts.statusAcknowledged,
              AlertStatus.handled when handledAt != null => texts.handledAt(
                IsraelTime.dateAndTime(handledAt),
              ),
              AlertStatus.handled => texts.statusHandled,
            }, style: const TextStyle(fontSize: 16, color: AppColors.softInk));
            return Row(
              crossAxisAlignment: wide
                  ? CrossAxisAlignment.center
                  : CrossAxisAlignment.start,
              spacing: 16,
              children: [
                if (resident != null)
                  DoorSign(
                    resident.room,
                    color: urgent ? AppColors.help : AppColors.primary,
                  ),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    spacing: 6,
                    children: [
                      if (resident != null)
                        Text(
                          resident.fullName,
                          style: const TextStyle(
                            fontSize: 21,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      Row(
                        spacing: 8,
                        children: [
                          Icon(
                            icon,
                            size: 22,
                            color: urgent ? AppColors.help : AppColors.softInk,
                          ),
                          Expanded(
                            child: Text(
                              '$type · ${IsraelTime.dateAndTime(alert.createdAt)}',
                              style: const TextStyle(fontSize: 17),
                            ),
                          ),
                        ],
                      ),
                      if (alert.quote case final quote?)
                        Text(
                          '"$quote"',
                          // The sentence may be in another language than the
                          // screen.
                          textDirection: TextDirection.rtl,
                          style: const TextStyle(
                            fontSize: 19,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      if (wide || action == null)
                        status
                      else
                        Wrap(
                          spacing: 16,
                          runSpacing: 8,
                          crossAxisAlignment: WrapCrossAlignment.center,
                          children: [status, action],
                        ),
                    ],
                  ),
                ),
                if (wide) ?action,
              ],
            );
          },
        ),
      ),
    );
  }
}

/// S-14: alerts that were already handled, newest first (BOARD-12).
class HandledAlertsScreen extends StatelessWidget {
  const HandledAlertsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final texts = AppLocalizations.of(context);
    final handled = AppScope.of(context).alerts.handled;
    return StaffOnly(
      allowed: StaffOnly.anyRole,
      child: Scaffold(
        appBar: AppBar(title: Text(texts.handledAlerts)),
        body: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 820),
            child: handled.isEmpty
                ? Text(
                    texts.noHandledAlerts,
                    style: const TextStyle(fontSize: 18),
                  )
                : ListView(
                    padding: const EdgeInsets.all(16),
                    children: [
                      for (final alert in handled)
                        Padding(
                          padding: const EdgeInsets.only(bottom: 12),
                          child: AlertCard(alert: alert),
                        ),
                    ],
                  ),
          ),
        ),
      ),
    );
  }
}
