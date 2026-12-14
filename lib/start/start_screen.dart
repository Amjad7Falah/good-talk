import 'package:flutter/material.dart';

import '../core/app_scope.dart';
import '../core/israel_time.dart';
import '../core/key_button.dart';
import '../core/theme.dart';
import '../l10n/gen/app_localizations.dart';
import '../resident/companion.dart';
import '../resident/resident_home_screen.dart';
import '../resident/room.dart';
import '../staff/coordinator_board_screen.dart';
import '../staff/door_sign.dart';
import '../staff/staff_board_screen.dart';

/// The first screen of the demo (HOME-11). It stands in for device pairing and
/// staff login, and is not a security measure.
class StartScreen extends StatelessWidget {
  const StartScreen({super.key});

  Future<void> _reset(BuildContext context) async {
    final texts = AppLocalizations.of(context);
    final scope = AppScope.read(context);
    final messenger = ScaffoldMessenger.of(context);
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        content: Text(texts.resetQuestion),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: Text(texts.cancel),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(context, true),
            child: Text(texts.resetData),
          ),
        ],
      ),
    );
    if (confirmed != true) return;
    String message;
    try {
      await scope.store.reset();
      await scope.alerts.reset();
      message = texts.resetDone;
    } on Object {
      message = texts.saveFailed;
    }
    messenger.showSnackBar(SnackBar(content: Text(message)));
  }

  @override
  Widget build(BuildContext context) {
    final texts = AppLocalizations.of(context);
    void openBoard(Widget board) =>
        Navigator.of(context)
            .push(MaterialPageRoute<void>(builder: (_) => board));
    final room = Room(
      dayPart: IsraelTime.dayPart(AppScope.of(context).store.now()),
      companion: const Companion(mood: CompanionMood.idle),
      companionShare: 0.68,
    );
    final choices = Center(
      child: SingleChildScrollView(
        padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 20),
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 460),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            spacing: 16,
            children: [
              Text(
                texts.appTitle,
                textAlign: TextAlign.center,
                style: const TextStyle(
                  fontSize: 58,
                  height: 1.1,
                  fontWeight: FontWeight.w700,
                ),
              ),
              Text(
                texts.demoNotice,
                textAlign: TextAlign.center,
                style: const TextStyle(fontSize: 17, color: AppColors.softInk),
              ),
              const SizedBox(height: 8),
              _Choice(
                icon: Icons.tablet_mac_rounded,
                label: texts.startResident,
                color: AppColors.marigold,
                onTap: () => Navigator.of(context).push(
                  MaterialPageRoute<void>(
                    builder: (_) => const ChooseResidentScreen(),
                  ),
                ),
              ),
              _Choice(
                icon: Icons.medical_services_rounded,
                label: texts.startStaff,
                onTap: () => openBoard(const StaffBoardScreen()),
              ),
              _Choice(
                icon: Icons.assignment_ind_rounded,
                label: texts.startCoordinator,
                onTap: () => openBoard(const CoordinatorBoardScreen()),
              ),
              TextButton.icon(
                onPressed: () => _reset(context),
                icon: const Icon(Icons.restart_alt_rounded),
                label: Text(texts.resetData),
              ),
            ],
          ),
        ),
      ),
    );
    return RoomScaffold(
      child: LayoutBuilder(
        builder: (context, size) {
          if (size.maxWidth > size.maxHeight * 1.2) {
            return Row(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Expanded(
                  child: Padding(
                    padding: EdgeInsetsDirectional.fromSTEB(
                      40,
                      size.maxHeight * 0.08,
                      24,
                      size.maxHeight * 0.13,
                    ),
                    child: room,
                  ),
                ),
                Expanded(
                  // Above the sill.
                  child: Padding(
                    padding: EdgeInsets.only(bottom: size.maxHeight * 0.2),
                    child: choices,
                  ),
                ),
              ],
            );
          }
          return Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              SizedBox(
                height: size.maxHeight * 0.42,
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(20, 20, 20, 0),
                  child: room,
                ),
              ),
              const SizedBox(height: 16),
              Expanded(child: choices),
            ],
          );
        },
      ),
    );
  }
}

class _Choice extends StatelessWidget {
  const _Choice({
    required this.icon,
    required this.label,
    required this.onTap,
    this.color = AppColors.surface,
  });

  final IconData icon;
  final String label;
  final VoidCallback onTap;
  final Color color;

  @override
  Widget build(BuildContext context) => KeyButton(
    color: color,
    depth: 6,
    onTap: onTap,
    child: Padding(
      padding: const EdgeInsets.symmetric(horizontal: 22, vertical: 20),
      child: Row(
        spacing: 18,
        children: [
          Icon(icon, size: 34, color: AppColors.primary),
          Expanded(
            child: Text(
              label,
              style: const TextStyle(fontSize: 23, fontWeight: FontWeight.w600),
            ),
          ),
        ],
      ),
    ),
  );
}

/// Chooses whose device this is, instead of device pairing.
class ChooseResidentScreen extends StatelessWidget {
  const ChooseResidentScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final texts = AppLocalizations.of(context);
    final residents = AppScope.of(context).store.residents;
    return Scaffold(
      appBar: AppBar(title: Text(texts.chooseResident)),
      body: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 560),
          child: ListView.separated(
            padding: const EdgeInsets.all(20),
            itemCount: residents.length,
            separatorBuilder: (_, _) => const SizedBox(height: 12),
            itemBuilder: (context, index) {
              final resident = residents[index];
              return Card(
                clipBehavior: Clip.antiAlias,
                child: InkWell(
                  onTap: () =>
                      Navigator.of(context)
                          .push(ResidentHomeScreen.open(resident.id)),
                  child: Padding(
                    padding: const EdgeInsetsDirectional.fromSTEB(
                      16,
                      12,
                      12,
                      12,
                    ),
                    child: Row(
                      spacing: 16,
                      children: [
                        DoorSign(resident.room),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                resident.fullName,
                                style: const TextStyle(
                                  fontSize: 21,
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                              if (!resident.hasValidConsent)
                                Text(
                                  texts.noConsent,
                                  style: const TextStyle(
                                    fontSize: 16,
                                    color: AppColors.softInk,
                                  ),
                                ),
                            ],
                          ),
                        ),
                        const Icon(
                          Icons.chevron_right_rounded,
                          color: AppColors.softInk,
                        ),
                      ],
                    ),
                  ),
                ),
              );
            },
          ),
        ),
      ),
    );
  }
}
