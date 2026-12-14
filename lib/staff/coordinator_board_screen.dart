import 'package:flutter/material.dart';

import '../core/app_scope.dart';
import '../core/israel_time.dart';
import '../core/models.dart';
import '../core/theme.dart';
import '../l10n/gen/app_localizations.dart';
import '../start/demo_button.dart';
import 'alert_card.dart';
import 'resident_profile_screen.dart';
import 'staff_role.dart';

/// S-11 for the coordinator: managing residents and their consent (BOARD-10,
/// BOARD-13, BOARD-14). Open alerts stay first, as on the staff board.
class CoordinatorBoardScreen extends StatelessWidget {
  const CoordinatorBoardScreen({super.key});

  static void _openProfile(BuildContext context, [String? residentId]) =>
      Navigator.of(context).push(
        MaterialPageRoute<void>(
          builder: (_) => ResidentProfileScreen(
            role: StaffRole.coordinator,
            residentId: residentId,
          ),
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

    return Scaffold(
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
        actions: const [
          DemoButton(color: Colors.white),
          SizedBox(width: 8),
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
                      fontWeight: FontWeight.w700,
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
              Align(
                alignment: AlignmentDirectional.centerStart,
                child: TextButton.icon(
                  onPressed: () => Navigator.of(context).push(
                    MaterialPageRoute<void>(
                      builder: (_) => const HandledAlertsScreen(),
                    ),
                  ),
                  icon: const Icon(Icons.history_rounded),
                  label: Text(texts.handledAlerts),
                ),
              ),
            ],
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
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            spacing: 8,
            children: [
              Row(
                spacing: 8,
                children: [
                  Expanded(
                    child: Text(
                      '${resident.fullName} · '
                      '${texts.roomNumber(resident.room)}',
                      style: const TextStyle(
                        fontSize: 19,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ),
                  const Icon(Icons.edit_rounded, color: AppColors.primary),
                ],
              ),
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 10,
                  vertical: 4,
                ),
                decoration: BoxDecoration(
                  color: hasConsent ? AppColors.done : AppColors.todo,
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  spacing: 6,
                  children: [
                    Icon(
                      hasConsent ? Icons.verified_rounded : Icons.block_rounded,
                      size: 18,
                      color: AppColors.ink,
                    ),
                    Text(
                      hasConsent ? texts.consentValid : texts.noConsent,
                      style: const TextStyle(fontSize: 15),
                    ),
                  ],
                ),
              ),
              Text(
                last == null
                    ? texts.neverTalked
                    : texts.lastConversation(
                        talkedToday
                            ? texts.todayAt(IsraelTime.time(last))
                            : IsraelTime.dateAndTime(last),
                      ),
                style: const TextStyle(fontSize: 16, color: AppColors.softInk),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
