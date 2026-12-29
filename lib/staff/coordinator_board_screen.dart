import 'package:flutter/material.dart';

import '../core/app_scope.dart';
import '../core/israel_time.dart';
import '../core/models.dart';
import '../core/staff_auth.dart';
import '../core/theme.dart';
import '../l10n/gen/app_localizations.dart';
import 'alert_card.dart';
import 'deletion_record_screen.dart';
import 'door_sign.dart';
import 'resident_profile_screen.dart';
import 'staff_access.dart';
import 'staff_management_screen.dart';

/// S-11 for the coordinator: managing residents and their consent (BOARD-10,
/// BOARD-13, BOARD-14). Open alerts stay first, as on the staff board.
class CoordinatorBoardScreen extends StatelessWidget {
  const CoordinatorBoardScreen({super.key});

  static const route = '/coordinator';

  static void openStaffUsers(BuildContext context) =>
      Navigator.of(context).pushNamed(StaffManagementScreen.route);

  static void _openProfile(BuildContext context, [String? residentId]) =>
      Navigator.of(context).push(
        MaterialPageRoute<void>(
          builder: (_) => ResidentProfileScreen(residentId: residentId),
        ),
      );

  @override
  Widget build(BuildContext context) {
    final texts = AppLocalizations.of(context);
    final AppScope(:store, :alerts) = AppScope.of(context);
    final openAlerts = alerts.openForStaff;
    final now = store.now();
    bool talkedToday(Resident resident) {
      final last = store.lastConversationAt(resident.id);
      return last != null && IsraelTime.isSameDay(last, now);
    }

    final residents = [...store.residents]
      ..sort((a, b) {
        if (a.hasValidConsent != b.hasValidConsent) {
          return a.hasValidConsent ? 1 : -1;
        }
        return a.fullName.compareTo(b.fullName);
      });

    return StaffOnly(
      allowed: const {StaffRole.coordinator},
      child: Scaffold(
        appBar: AppBar(
          automaticallyImplyLeading: false,
          backgroundColor: AppColors.primary,
          foregroundColor: Colors.white,
          // The scroll tint would lower the contrast of the title.
          scrolledUnderElevation: 0,
          title: Text(
            texts.coordinatorBoard,
            style: const TextStyle(color: Colors.white),
          ),
          actions: [
            // On a phone the words don't fit next to "Sign out".
            if (MediaQuery.sizeOf(context).width < 600)
              IconButton(
                color: Colors.white,
                tooltip: texts.staffUsers,
                onPressed: () => openStaffUsers(context),
                icon: const Icon(Icons.manage_accounts_rounded),
              )
            else
              TextButton.icon(
                style: TextButton.styleFrom(
                  foregroundColor: Colors.white,
                  visualDensity: VisualDensity.compact,
                ),
                onPressed: () => openStaffUsers(context),
                icon: const Icon(Icons.manage_accounts_rounded, size: 20),
                label: Text(texts.staffUsers),
              ),
            const SignOutButton(color: Colors.white),
            const SizedBox(width: 8),
          ],
        ),
        body: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 1080),
            child: ListView(
              padding: const EdgeInsetsDirectional.fromSTEB(16, 16, 16, 32),
              children: [
                for (final alert in openAlerts)
                  Padding(
                    padding: const EdgeInsets.only(bottom: 12),
                    child: AlertCard(alert: alert),
                  ),
                Card(
                  child: IntrinsicHeight(
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        _Count(count: residents.length, label: texts.residents),
                        const VerticalDivider(width: 1),
                        _Count(
                          count: residents
                              .where((r) => !r.hasValidConsent)
                              .length,
                          label: texts.countNoConsent,
                          toDo: true,
                        ),
                        const VerticalDivider(width: 1),
                        _Count(
                          count: residents.where((r) => !talkedToday(r)).length,
                          label: texts.countNotToday,
                        ),
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: 20),
                Wrap(
                  alignment: WrapAlignment.spaceBetween,
                  crossAxisAlignment: WrapCrossAlignment.center,
                  spacing: 12,
                  runSpacing: 8,
                  children: [
                    Text(
                      texts.profilesAndConsent,
                      style: const TextStyle(
                        fontSize: 21,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    FilledButton.icon(
                      onPressed: () => _openProfile(context),
                      icon: const Icon(Icons.person_add_alt_1_rounded),
                      label: Text(texts.addResident),
                    ),
                  ],
                ),
                const SizedBox(height: 14),
                if (residents.isEmpty) Text(texts.noResidents),
                LayoutBuilder(
                  builder: (context, constraints) {
                    const gap = 12.0;
                    final columns = constraints.maxWidth >= 640 ? 2 : 1;
                    final width =
                        (constraints.maxWidth - gap * (columns - 1)) / columns;
                    return Wrap(
                      spacing: gap,
                      runSpacing: gap,
                      children: [
                        for (final resident in residents)
                          SizedBox(
                            width: width,
                            child: _ProfileCard(
                              resident: resident,
                              lastConversation: store.lastConversationAt(
                                resident.id,
                              ),
                              talkedToday: talkedToday(resident),
                              onTap: () => _openProfile(context, resident.id),
                            ),
                          ),
                      ],
                    );
                  },
                ),
                const SizedBox(height: 16),
                Wrap(
                  spacing: 8,
                  children: [
                    TextButton.icon(
                      onPressed: () => Navigator.of(context).push(
                        MaterialPageRoute<void>(
                          builder: (_) => const HandledAlertsScreen(),
                        ),
                      ),
                      icon: const Icon(Icons.history_rounded),
                      label: Text(texts.handledAlerts),
                    ),
                    TextButton.icon(
                      onPressed: () =>
                          Navigator.of(context)
                              .pushNamed(DeletionRecordScreen.route),
                      icon: const Icon(Icons.delete_sweep_rounded),
                      label: Text(texts.deletionRecord),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _Count extends StatelessWidget {
  const _Count({required this.count, required this.label, this.toDo = false});

  final int count;
  final String label;

  /// Marks the number when somebody has to do something about it.
  final bool toDo;

  @override
  Widget build(BuildContext context) => Expanded(
    child: MergeSemantics(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          spacing: 2,
          children: [
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 8),
              decoration: BoxDecoration(
                color: toDo && count > 0 ? AppColors.todo : null,
                borderRadius: BorderRadius.circular(8),
              ),
              child: Text(
                '$count',
                style: const TextStyle(
                  fontSize: 34,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 8),
              child: Text(label, style: const TextStyle(fontSize: 15)),
            ),
          ],
        ),
      ),
    ),
  );
}

class _ProfileCard extends StatelessWidget {
  const _ProfileCard({
    required this.resident,
    required this.lastConversation,
    required this.talkedToday,
    required this.onTap,
  });

  final Resident resident;
  final DateTime? lastConversation;
  final bool talkedToday;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final texts = AppLocalizations.of(context);
    final last = lastConversation;
    final hasConsent = resident.hasValidConsent;
    return Card(
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            spacing: 16,
            children: [
              DoorSign(resident.room),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  spacing: 8,
                  children: [
                    Text(
                      resident.fullName,
                      style: const TextStyle(
                        fontSize: 20,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    Mark(
                      hasConsent ? Icons.verified_rounded : Icons.block_rounded,
                      hasConsent ? texts.consentValid : texts.noConsent,
                      color: hasConsent ? AppColors.done : AppColors.todo,
                    ),
                    Text(
                      last == null
                          ? texts.neverTalked
                          : texts.lastConversation(
                              talkedToday
                                  ? texts.todayAt(IsraelTime.time(last))
                                  : IsraelTime.dateAndTime(last),
                            ),
                      style: const TextStyle(
                        fontSize: 16,
                        color: AppColors.softInk,
                      ),
                    ),
                  ],
                ),
              ),
              const Icon(Icons.edit_rounded, color: AppColors.primary),
            ],
          ),
        ),
      ),
    );
  }
}
