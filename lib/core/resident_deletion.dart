import 'alert_service.dart';
import 'app_store.dart';
import 'staff_auth.dart';
import 'staff_directory.dart';

/// Deletes everything about a resident (FR-27, US-10, PRD 9): alerts,
/// conversations, then the profile with its consent. Only a record of who did
/// it and when stays, in the AuditLog.
///
/// Only a coordinator may delete, and that is checked here against the saved
/// staff user, not the screen or the session (DEL-2). Every step can be run
/// again, so after a failure the same call finishes the job (DEL-8).
///
/// This sprint the data is on this device. With a server, the deletion and its
/// AuditLog record must happen in one server operation (see `HANDOFF.md`).
Future<void> deleteResident({
  required AppStore store,
  required AlertService alerts,
  required StaffDirectory staff,
  required StaffAccount by,
  required String residentId,
}) async {
  final user = staff.userById(by.id);
  if (user == null || user.role != StaffRole.coordinator) {
    throw StaffNotAllowedException();
  }
  await store.recordDeletion(residentId, byUserId: user.id, byName: user.name);
  await alerts.removeForResident(residentId);
  await store.removeResidentData(residentId);
}
