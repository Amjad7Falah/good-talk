import 'package:flutter/material.dart';

import '../core/app_scope.dart';
import '../core/key_button.dart';
import '../core/theme.dart';
import '../l10n/gen/app_localizations.dart';
import '../resident/companion.dart';
import '../resident/resident_home_screen.dart';
import '../staff/coordinator_board_screen.dart';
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
    return Scaffold(
      body: SafeArea(
        child: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(24),
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 460),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                spacing: 16,
                children: [
                  const SizedBox(
                    height: 190,
                    child: Center(child: Companion(mood: CompanionMood.idle)),
                  ),
                  Text(
                    texts.appTitle,
                    textAlign: TextAlign.center,
                    style: const TextStyle(
                      fontSize: 54,
                      height: 1.1,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  Text(
                    texts.demoNotice,
                    textAlign: TextAlign.center,
                    style: const TextStyle(
                      fontSize: 17,
                      color: AppColors.softInk,
                    ),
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
        ),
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
                child: ListTile(
                  contentPadding: const EdgeInsets.symmetric(
                    horizontal: 20,
                    vertical: 10,
                  ),
                  title: Text(
                    resident.fullName,
                    style: const TextStyle(
                      fontSize: 21,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  subtitle: Text(
                    [
                      texts.roomNumber(resident.room),
                      if (!resident.hasValidConsent) texts.noConsent,
                    ].join(' · '),
                  ),
                  onTap: () =>
                      Navigator.of(context)
                          .push(ResidentHomeScreen.open(resident.id)),
                ),
              );
            },
          ),
        ),
      ),
    );
  }
}
