import 'package:flutter/material.dart';

import '../core/app_scope.dart';
import '../core/israel_time.dart';
import '../core/models.dart';
import '../core/staff_auth.dart';
import '../core/theme.dart';
import '../l10n/gen/app_localizations.dart';
import 'staff_access.dart';

/// The AuditLog's deletions, newest first, for the coordinator (FR-27, DEL-7).
///
/// Each line says who deleted a resident's data and when. It never names the
/// resident: nothing about them is kept after the deletion.
class DeletionRecordScreen extends StatelessWidget {
  const DeletionRecordScreen({super.key});

  static const route = '/deletion-record';

  @override
  Widget build(BuildContext context) {
    final texts = AppLocalizations.of(context);
    final deletions = [
      for (final entry in AppScope.of(context).store.auditLog)
        if (entry.action == AuditAction.residentDeleted) entry,
    ];
    return StaffOnly(
      allowed: const {StaffRole.coordinator},
      child: Scaffold(
        appBar: AppBar(title: Text(texts.deletionRecord)),
        body: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 820),
            child: deletions.isEmpty
                ? Padding(
                    padding: const EdgeInsets.all(24),
                    child: Text(
                      texts.noDeletions,
                      style: const TextStyle(fontSize: 18),
                    ),
                  )
                : ListView(
                    padding: const EdgeInsetsDirectional.fromSTEB(
                      16,
                      16,
                      16,
                      32,
                    ),
                    children: [
                      for (final entry in deletions)
                        Card(
                          child: ListTile(
                            leading: const Icon(
                              Icons.delete_forever_rounded,
                              color: AppColors.softInk,
                            ),
                            title: Text(texts.deletionEntry(entry.byName)),
                            subtitle: Text(IsraelTime.dateAndTime(entry.at)),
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
