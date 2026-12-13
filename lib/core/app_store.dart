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

/// Residents, conversations and the companion's volume, saved on the device.
/// Alerts are in `AlertService`.
class AppStore extends ChangeNotifier {
  AppStore(this._storage, {DateTime Function()? clock})
    : _clock = clock ?? DateTime.now;

  static const minVolumeStep = 1;
  static const maxVolumeStep = 5;
  static const defaultVolumeStep = 4;

  static const _residentsKey = 'residents';
  static const _conversationsKey = 'conversations';
  static const _volumeKey = 'volumeStep';

  final KeyValueStorage _storage;
  final DateTime Function() _clock;

  List<Resident> _residents = const [];
  List<Conversation> _conversations = const [];
  int _volumeStep = defaultVolumeStep;

  List<Resident> get residents => List.unmodifiable(_residents);
  List<Conversation> get conversations => List.unmodifiable(_conversations);
  int get volumeStep => _volumeStep;
  DateTime now() => _clock();

  /// From 0.2 to 1.0, so the lowest step can still be heard (HOME-6).
  double get volume => _volumeStep / maxVolumeStep;

  Future<void> load() async {
    final residents = await _storage.read(_residentsKey);
    if (residents == null) return reset();
    _residents = _decode(residents, Resident.fromJson);
    _conversations = _decode(
      await _storage.read(_conversationsKey) ?? '[]',
      Conversation.fromJson,
    );
    _volumeStep =
        int.tryParse(await _storage.read(_volumeKey) ?? '') ??
        defaultVolumeStep;
    notifyListeners();
  }

  /// Returns to the made-up sample residents (PROF-10).
  Future<void> reset() async {
    await _setResidents(sampleResidents());
    await _setConversations(const []);
    await _setVolumeStep(defaultVolumeStep);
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

  Future<void> changeVolume(int steps) =>
      _setVolumeStep((_volumeStep + steps).clamp(minVolumeStep, maxVolumeStep));

  Future<void> _setResidents(List<Resident> residents) async {
    await _storage.write(
      _residentsKey,
      jsonEncode([for (final resident in residents) resident.toJson()]),
    );
    _residents = residents;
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

  /// The volume changes at once, even if saving it fails.
  Future<void> _setVolumeStep(int step) async {
    _volumeStep = step;
    notifyListeners();
    try {
      await _storage.write(_volumeKey, '$step');
    } on Exception catch (error) {
      debugPrint('Volume not saved: ${error.runtimeType}');
    }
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
