import 'dart:async';

import 'package:flutter/material.dart';

import '../core/app_scope.dart';
import '../core/models.dart';
import '../core/theme.dart';
import '../l10n/gen/app_localizations.dart';
import '../start/demo_button.dart';
import 'resident_home_screen.dart';
import 'resident_widgets.dart';

/// Calls for help and opens S-3. Completes when the resident leaves S-3. Give
/// the [call] if it was already made, as it is after distress.
///
/// It waits a moment for the first save, so that S-3 doesn't announce a problem
/// that lasts a few milliseconds. If saving takes longer, S-3 opens anyway and
/// says that the call hasn't gone through yet.
Future<void> openCaregiverCalled(
  BuildContext context,
  Resident resident, {
  Future<Alert>? call,
}) async {
  final alerts = AppScope.read(context).alerts;
  final navigator = Navigator.of(context);
  final from = ModalRoute.of(context);
  call ??= alerts.callForHelp(resident.id);
  await Future.any([
    call,
    Future<void>.delayed(const Duration(milliseconds: 700)),
  ]);
  final alert = alerts.all.lastWhere(
    (alert) =>
        alert.residentId == resident.id && alert.isOpen && alert.isHelpCall,
    orElse: () => alerts.all.last,
  );
  // Another call may have opened S-3 in the meantime.
  if (!navigator.mounted || !(from?.isCurrent ?? true)) return;
  await navigator.push(
    MaterialPageRoute<void>(
      builder: (_) =>
          CaregiverCalledScreen(resident: resident, alertId: alert.id),
    ),
  );
}

/// S-3: what is really happening with the resident's call (PRD 3).
class CaregiverCalledScreen extends StatefulWidget {
  const CaregiverCalledScreen({
    super.key,
    required this.resident,
    required this.alertId,
  });

  /// After this time without a tap, the home screen returns (CALL-10).
  static const timeout = Duration(seconds: 60);

  final Resident resident;
  final String alertId;

  @override
  State<CaregiverCalledScreen> createState() => _CaregiverCalledScreenState();
}

class _CaregiverCalledScreenState extends State<CaregiverCalledScreen> {
  late final Timer _timeout;
  AlertStatus? _spoken;

  @override
  void initState() {
    super.initState();
    _timeout = Timer(
      CaregiverCalledScreen.timeout,
      () => Navigator.of(context)
          .popUntil((route) => route.settings.name == ResidentHomeScreen.route),
    );
  }

  @override
  void dispose() {
    _timeout.cancel();
    super.dispose();
  }

  /// Reads each new status aloud once (CALL-9).
  void _speakOnce(AppScope scope, AlertStatus status, String message) {
    if (_spoken == status) return;
    _spoken = status;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      scope.speechOut.speak(
        message,
        language: widget.resident.language,
        volume: scope.store.volume,
        urgent: true,
      );
    });
  }

  @override
  Widget build(BuildContext context) => PopScope(
    // Stops when S-3 starts to close, not after: by then the conversation may
    // already be speaking again.
    onPopInvokedWithResult: (didPop, _) {
      if (didPop) AppScope.read(context).speechOut.stop();
    },
    child: ResidentLanguageScope(
      language: widget.resident.language,
      builder: (context) {
        final texts = AppLocalizations.of(context);
        final scope = AppScope.of(context);
        final form = widget.resident.addressForm.name;
        final status =
            scope.alerts.byId(widget.alertId)?.status ?? AlertStatus.handled;
        final (icon, message) = switch (status) {
          AlertStatus.pending => (
            Icons.touch_app_rounded,
            texts.alertPendingResident(form),
          ),
          AlertStatus.sent => (
            Icons.mark_email_read_rounded,
            texts.alertSentResident,
          ),
          AlertStatus.acknowledged => (
            Icons.directions_walk_rounded,
            texts.alertAcknowledgedResident(form),
          ),
          AlertStatus.handled => (
            Icons.check_circle_rounded,
            texts.alertHandledResident,
          ),
        };
        _speakOnce(scope, status, message);
        return Scaffold(
          backgroundColor: AppColors.helpTint,
          body: SafeArea(
            child: Padding(
              padding: const EdgeInsetsDirectional.fromSTEB(20, 4, 20, 20),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  const Align(
                    alignment: AlignmentDirectional.topEnd,
                    child: DemoButton(),
                  ),
                  Expanded(
                    child: Center(
                      child: FittedBox(
                        fit: BoxFit.scaleDown,
                        child: SizedBox(
                          width: 640,
                          child: Column(
                            mainAxisSize: MainAxisSize.min,
                            spacing: 28,
                            children: [
                              Container(
                                width: 190,
                                height: 190,
                                decoration: const BoxDecoration(
                                  color: AppColors.help,
                                  shape: BoxShape.circle,
                                ),
                                child: Icon(
                                  icon,
                                  size: 110,
                                  color: Colors.white,
                                ),
                              ),
                              Semantics(
                                liveRegion: true,
                                child: Text(
                                  message,
                                  textAlign: TextAlign.center,
                                  style: const TextStyle(
                                    fontSize: 44,
                                    height: 1.3,
                                    fontWeight: FontWeight.w600,
                                    color: AppColors.ink,
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ),
                  ),
                  SizedBox(
                    height: residentButtonHeightOf(context),
                    child: ResidentButton(
                      icon: Icons.arrow_back_rounded,
                      label: texts.back,
                      onTap: () => Navigator.of(context).pop(),
                    ),
                  ),
                ],
              ),
            ),
          ),
        );
      },
    ),
  );
}
