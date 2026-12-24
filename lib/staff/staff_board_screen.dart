import 'package:flutter/material.dart';

import '../core/app_scope.dart';
import '../core/israel_time.dart';
import '../core/models.dart';
import '../core/theme.dart';
import '../l10n/gen/app_localizations.dart';
import 'alert_card.dart';
import 'door_sign.dart';
import 'resident_profile_screen.dart';
import 'staff_access.dart';

enum _Sort { lastConversation, name }

/// S-11 for caregivers: who needs help now, and who hasn't talked for a while (PRD 6).
/// The coordinator has their own version, `CoordinatorBoardScreen`.
class StaffBoardScreen extends StatefulWidget {
  const StaffBoardScreen({super.key});

  @override
  State<StaffBoardScreen> createState() => _StaffBoardScreenState();
}

class _StaffBoardScreenState extends State<StaffBoardScreen> {
  var _sort = _Sort.lastConversation;

  void _openProfile(Resident resident) => Navigator.of(context).push(
    MaterialPageRoute<void>(
      builder: (_) => ResidentProfileScreen(residentId: resident.id),
    ),
  );

  @override
  Widget build(BuildContext context) {
    final texts = AppLocalizations.of(context);
    final AppScope(:store, :alerts) = AppScope.of(context);
    final openAlerts = alerts.openForStaff;
    final residents = [...store.residents]
      ..sort((a, b) {
        final byName = a.fullName.compareTo(b.fullName);
        if (_sort == _Sort.name) return byName;
        final first = store.lastConversationAt(a.id);
        final second = store.lastConversationAt(b.id);
        if (first == null && second == null) return byName;
        if (first == null) return -1;
        if (second == null) return 1;
        return first.compareTo(second);
      });

    return StaffOnly(
      allowed: StaffOnly.anyRole,
      child: Scaffold(
        appBar: AppBar(
          automaticallyImplyLeading: false,
          title: Text(texts.staffBoard),
          actions: const [SignOutButton(), SizedBox(width: 8)],
        ),
        body: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 820),
            child: ListView(
              padding: const EdgeInsetsDirectional.fromSTEB(16, 8, 16, 32),
              children: [
                _Heading(texts.openAlerts),
                if (openAlerts.isEmpty)
                  Text(
                    texts.noOpenAlerts,
                    style: const TextStyle(
                      fontSize: 17,
                      color: AppColors.softInk,
                    ),
                  ),
                for (final alert in openAlerts)
                  Padding(
                    padding: const EdgeInsets.only(bottom: 12),
                    child: AlertCard(alert: alert),
                  ),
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
                const SizedBox(height: 12),
                Wrap(
                  alignment: WrapAlignment.spaceBetween,
                  crossAxisAlignment: WrapCrossAlignment.center,
                  spacing: 12,
                  children: [
                    _Heading(texts.residents),
                    SegmentedButton<_Sort>(
                      segments: [
                        ButtonSegment(
                          value: _Sort.lastConversation,
                          label: Text(texts.sortLastConversation),
                        ),
                        ButtonSegment(
                          value: _Sort.name,
                          label: Text(texts.sortName),
                        ),
                      ],
                      selected: {_sort},
                      onSelectionChanged: (choice) =>
                          setState(() => _sort = choice.single),
                    ),
                  ],
                ),
                const SizedBox(height: 12),
                if (residents.isEmpty) Text(texts.noResidents),
                // One list, longest silence first: the order is what matters.
                if (residents.isNotEmpty)
                  Card(
                    clipBehavior: Clip.antiAlias,
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        for (final (index, resident) in residents.indexed) ...[
                          if (index > 0)
                            const Divider(height: 1, color: AppColors.line),
                          _ResidentRow(
                            resident: resident,
                            lastConversation: store.lastConversationAt(
                              resident.id,
                            ),
                            now: store.now(),
                            onTap: () => _openProfile(resident),
                          ),
                        ],
                      ],
                    ),
                  ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _Heading extends StatelessWidget {
  const _Heading(this.text);

  final String text;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.symmetric(vertical: 10),
    child: Text(
      text,
      style: const TextStyle(fontSize: 21, fontWeight: FontWeight.w600),
    ),
  );
}

class _ResidentRow extends StatelessWidget {
  const _ResidentRow({
    required this.resident,
    required this.lastConversation,
    required this.now,
    required this.onTap,
  });

  final Resident resident;
  final DateTime? lastConversation;
  final DateTime now;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final texts = AppLocalizations.of(context);
    final last = lastConversation;
    final talkedToday = last != null && IsraelTime.isSameDay(last, now);
    return Material(
      color: AppColors.surface,
      child: InkWell(
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsetsDirectional.fromSTEB(16, 12, 12, 12),
          child: LayoutBuilder(
            builder: (context, size) {
              final wide = size.maxWidth >= 560;
              final marks = [
                if (last != null && !talkedToday)
                  Mark(Icons.schedule_rounded, texts.notToday),
                if (!resident.hasValidConsent)
                  Mark(Icons.block_rounded, texts.noConsent),
              ];
              return Row(
                spacing: 16,
                children: [
                  DoorSign(resident.room),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      spacing: 4,
                      children: [
                        Text(
                          resident.fullName,
                          style: const TextStyle(
                            fontSize: 20,
                            fontWeight: FontWeight.w600,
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
                          style: const TextStyle(
                            fontSize: 16,
                            color: AppColors.softInk,
                          ),
                        ),
                        if (!wide && marks.isNotEmpty)
                          Wrap(spacing: 8, runSpacing: 6, children: marks),
                      ],
                    ),
                  ),
                  if (wide) ...marks,
                  const Icon(
                    Icons.chevron_right_rounded,
                    color: AppColors.softInk,
                  ),
                ],
              );
            },
          ),
        ),
      ),
    );
  }
}
