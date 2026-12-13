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

enum _Sort { lastConversation, name }

/// S-11: who needs help now, and who hasn't talked for a while (PRD 6).
class StaffBoardScreen extends StatefulWidget {
  const StaffBoardScreen({super.key, required this.role});

  final StaffRole role;

  @override
  State<StaffBoardScreen> createState() => _StaffBoardScreenState();
}

class _StaffBoardScreenState extends State<StaffBoardScreen> {
  var _sort = _Sort.lastConversation;

  void _openProfile(Resident? resident) => Navigator.of(context).push(
    MaterialPageRoute<void>(
      builder: (_) =>
          ResidentProfileScreen(role: widget.role, residentId: resident?.id),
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

    return Scaffold(
      appBar: AppBar(
        automaticallyImplyLeading: false,
        title: Text(
          texts.staffBoard,
          style: const TextStyle(fontWeight: FontWeight.w800),
        ),
        actions: const [DemoButton(), SizedBox(width: 8)],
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
              for (final resident in residents)
                Padding(
                  padding: const EdgeInsets.only(bottom: 10),
                  child: _ResidentCard(
                    resident: resident,
                    lastConversation: store.lastConversationAt(resident.id),
                    now: store.now(),
                    onTap: () => _openProfile(resident),
                  ),
                ),
              if (widget.role.canEditProfiles) ...[
                const SizedBox(height: 8),
                FilledButton.icon(
                  onPressed: () => _openProfile(null),
                  icon: const Icon(Icons.person_add_alt_1_rounded),
                  label: Text(texts.addResident),
                ),
              ],
            ],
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
      style: const TextStyle(fontSize: 21, fontWeight: FontWeight.w800),
    ),
  );
}

class _ResidentCard extends StatelessWidget {
  const _ResidentCard({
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
    return Card(
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            spacing: 6,
            children: [
              Text(
                '${resident.fullName} · ${texts.roomNumber(resident.room)}',
                style: const TextStyle(
                  fontSize: 19,
                  fontWeight: FontWeight.w700,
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
              if ((last != null && !talkedToday) || !resident.hasValidConsent)
                Wrap(
                  spacing: 8,
                  runSpacing: 6,
                  children: [
                    if (last != null && !talkedToday)
                      _Mark(Icons.schedule_rounded, texts.notToday),
                    if (!resident.hasValidConsent)
                      _Mark(Icons.block_rounded, texts.noConsent),
                  ],
                ),
            ],
          ),
        ),
      ),
    );
  }
}

class _Mark extends StatelessWidget {
  const _Mark(this.icon, this.text);

  final IconData icon;
  final String text;

  @override
  Widget build(BuildContext context) => Container(
    padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
    decoration: BoxDecoration(
      color: AppColors.topicPast,
      borderRadius: BorderRadius.circular(8),
    ),
    child: Row(
      mainAxisSize: MainAxisSize.min,
      spacing: 6,
      children: [
        Icon(icon, size: 18, color: AppColors.ink),
        Text(text, style: const TextStyle(fontSize: 15)),
      ],
    ),
  );
}
