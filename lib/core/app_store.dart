import 'dart:convert';
import 'dart:math';

import 'package:flutter/foundation.dart';

import 'models.dart';
import 'sample_data.dart';
import 'storage.dart';

/// Thrown when a conversation is started for a resident without valid consent.
class ConsentRequiredException implements Exception {}

/// Thrown when a profile that breaks the rules in PRD 4 is saved.
class InvalidProfileException implements Exception {}

/// Residents, conversations and the AuditLog, saved on the device.
/// Alerts are in `AlertService`.
class AppStore extends ChangeNotifier {
  AppStore(this._storage, {DateTime Function()? clock})
    : _clock = clock ?? DateTime.now;

  static const _residentsKey = 'residents';
  static const _conversationsKey = 'conversations';
  static const _auditKey = 'auditLog';

  final KeyValueStorage _storage;
  final DateTime Function() _clock;

  List<Resident> _residents = const [];
  List<Conversation> _conversations = const [];
  List<AuditEntry> _audit = const [];

  List<Resident> get residents => List.unmodifiable(_residents);
  List<Conversation> get conversations => List.unmodifiable(_conversations);

  /// Newest first.
  List<AuditEntry> get auditLog =>
      _audit.toList()..sort((a, b) => b.at.compareTo(a.at));
  DateTime now() => _clock();

  Future<void> load() async {
    final residents = await _storage.read(_residentsKey);
    if (residents == null) return reset();
    _residents = _decode(residents, Resident.fromJson);
    _conversations = _decode(
      await _storage.read(_conversationsKey) ?? '[]',
      Conversation.fromJson,
    );
    _audit = _decode(
      await _storage.read(_auditKey) ?? '[]',
      AuditEntry.fromJson,
    );
    notifyListeners();
  }

  /// Returns to the made-up sample residents (PROF-10). The AuditLog is cleared
  /// too: this starts the demo again from nothing (PRD 9).
  Future<void> reset() async {
    await _setResidents(sampleResidents());
    await _setConversations(const []);
    await _setAudit(const []);
  }

  Resident? residentById(String id) =>
      _residents.where((resident) => resident.id == id).firstOrNull;

  /// Adds the resident, or replaces the one with the same id. Nothing changes
  /// if saving fails.
  Future<void> saveResident(Resident resident) async {
    if (!resident.isValid(today: now())) throw InvalidProfileException();
    final exists = residentById(resident.id) != null;
    await _setResidents([
      for (final other in _residents)
        other.id == resident.id ? resident : other,
      if (!exists) resident,
    ]);
  }

  Future<void> withdrawConsent(String residentId) async {
    final resident = residentById(residentId);
    final consent = resident?.consent;
    if (resident == null || consent == null || !consent.isValid) return;
    await saveResident(resident.withConsent(consent.withdrawn(now())));
  }

  /// The only way to start a conversation. It checks consent here, so no screen
  /// can skip the check (PROF-6, CONV-14).
  Future<Conversation> startConversation(String residentId, Topic topic) async {
    final resident = residentById(residentId);
    if (resident == null || !resident.hasValidConsent) {
      throw ConsentRequiredException();
    }
    final conversation = Conversation(
      id: newId(),
      residentId: residentId,
      topic: topic,
      startedAt: now().toUtc(),
    );
    await _setConversations([..._conversations, conversation]);
    return conversation;
  }

  Future<void> endConversation(String id, EndReason reason) =>
      _setConversations([
        for (final conversation in _conversations)
          conversation.id == id && conversation.endedAt == null
              ? conversation.ended(now(), reason)
              : conversation,
      ]);

  /// Writes who deleted the resident and when (FR-27, DEL-6). Called before
  /// anything is deleted, and only once per resident, so a deletion that is
  /// tried again after a failure leaves one record.
  Future<void> recordDeletion(
    String residentId, {
    required String byUserId,
    required String byName,
  }) async {
    if (residentById(residentId) == null) return;
    final recorded = _audit.any(
      (entry) =>
          entry.action == AuditAction.residentDeleted &&
          entry.residentId == residentId,
    );
    if (recorded) return;
    await _setAudit([
      ..._audit,
      AuditEntry(
        id: newId(),
        action: AuditAction.residentDeleted,
        residentId: residentId,
        byUserId: byUserId,
        byName: byName,
        at: now().toUtc(),
      ),
    ]);
  }

  /// Deletes the resident's conversations, then the profile with its consent
  /// (DEL-3). The profile goes last, so after a failure the resident is still
  /// listed and the deletion can be tried again. Use `deleteResident`, which
  /// also checks who is asking and deletes the alerts.
  Future<void> removeResidentData(String residentId) async {
    if (_conversations.any((c) => c.residentId == residentId)) {
      await _setConversations([
        for (final conversation in _conversations)
          if (conversation.residentId != residentId) conversation,
      ]);
    }
    if (residentById(residentId) != null) {
      await _setResidents([
        for (final resident in _residents)
          if (resident.id != residentId) resident,
      ]);
    }
  }

  DateTime? lastConversationAt(String residentId) {
    DateTime? latest;
    for (final conversation in _conversations) {
      if (conversation.residentId == residentId &&
          (latest == null || conversation.startedAt.isAfter(latest))) {
        latest = conversation.startedAt;
      }
    }
    return latest;
  }

  Future<void> _setResidents(List<Resident> residents) async {
    await _storage.write(
      _residentsKey,
      jsonEncode([for (final resident in residents) resident.toJson()]),
    );
    _residents = residents;
    notifyListeners();
  }

  Future<void> _setAudit(List<AuditEntry> entries) async {
    await _storage.write(
      _auditKey,
      jsonEncode([for (final entry in entries) entry.toJson()]),
    );
    _audit = entries;
    notifyListeners();
  }

  Future<void> _setConversations(List<Conversation> conversations) async {
    await _storage.write(
      _conversationsKey,
      jsonEncode([for (final item in conversations) item.toJson()]),
    );
    _conversations = conversations;
    notifyListeners();
  }
}

List<T> _decode<T>(String text, T Function(Map<String, dynamic>) fromJson) => [
  for (final item in jsonDecode(text) as List)
    fromJson(item as Map<String, dynamic>),
];

final _random = Random();

String newId() =>
    '${DateTime.now().microsecondsSinceEpoch.toRadixString(36)}-'
    '${_random.nextInt(0x7fffffff).toRadixString(36)}';
