import 'dart:async';
import 'dart:convert';

import 'package:flutter/foundation.dart';

import 'app_store.dart' show newId;
import 'models.dart';
import 'storage.dart';

/// Creates and tracks alerts for staff (PRD 3).
///
/// An alert is `pending` until it is confirmed as saved, and only then `sent`.
/// This sprint it is saved on this device; a server will take over later.
class AlertService extends ChangeNotifier {
  AlertService(this._storage, {DateTime Function()? clock})
    : _clock = clock ?? DateTime.now;

  static const retryInterval = Duration(seconds: 15);
  static const _alertsKey = 'alerts';

  final KeyValueStorage _storage;
  final DateTime Function() _clock;

  List<Alert> _alerts = const [];
  Future<void> _lastSave = Future.value();
  Timer? _retry;
  bool _disposed = false;

  /// Alerts staff can see and answer: distress first, then button calls, then
  /// setup; the oldest first within each type (BOARD-1).
  List<Alert> get openForStaff =>
      _alerts
          .where((alert) => alert.isOpen && alert.status != AlertStatus.pending)
          .toList()
        ..sort((a, b) {
          final byType = a.type.index.compareTo(b.type.index);
          return byType != 0 ? byType : a.createdAt.compareTo(b.createdAt);
        });

  /// Handled alerts, newest first (BOARD-12).
  List<Alert> get handled =>
      _alerts.where((alert) => !alert.isOpen).toList()
        ..sort((a, b) => b.handledAt!.compareTo(a.handledAt!));

  List<Alert> get all => List.unmodifiable(_alerts);

  Alert? byId(String id) =>
      _alerts.where((alert) => alert.id == id).firstOrNull;

  Future<void> load() async {
    final text = await _storage.read(_alertsKey) ?? '[]';
    _alerts = [
      for (final item in jsonDecode(text) as List)
        Alert.fromJson(item as Map<String, dynamic>),
    ];
    _notify();
  }

  Future<void> reset() {
    _alerts = const [];
    return _changed();
  }

  /// Calls for help after a tap on "Call a caregiver" or, with a [quote], after
  /// distress in a conversation. While a help alert is open, no second one is
  /// created (CALL-7, CALL-8).
  ///
  /// Completes after the first attempt to save. Check the alert's status to
  /// know whether it was sent.
  Future<Alert> callForHelp(String residentId, {String? quote}) async {
    final open = _openAlert(residentId, (alert) => alert.isHelpCall);
    final Alert alert;
    if (open == null) {
      alert = _add(
        residentId,
        quote == null ? AlertType.button : AlertType.distress,
        quote,
      );
    } else if (quote != null) {
      alert = open.copyWith(type: AlertType.distress, quote: quote);
      _replace(alert);
    } else {
      // An earlier tap may still be saving.
      await _lastSave;
      return byId(open.id) ?? open;
    }
    await _changed();
    return byId(alert.id) ?? alert;
  }

  /// Deletes every alert of the resident, open or handled, with any quote it
  /// keeps (FR-27, DEL-4). Throws if the deletion couldn't be saved; the alerts
  /// stay hidden and saving is tried again, like any other change.
  Future<void> removeForResident(String residentId) async {
    await _lastSave;
    // Goes by what is saved too: after a failed save the alerts are already
    // gone from memory, and trying again must save again at once.
    if (_alerts.any((alert) => alert.residentId == residentId) ||
        await _savedFor(residentId)) {
      _alerts = [
        for (final alert in _alerts)
          if (alert.residentId != residentId) alert,
      ];
      await _changed();
    }
    if (await _savedFor(residentId)) {
      throw StateError('Alerts were not deleted');
    }
  }

  Future<bool> _savedFor(String residentId) async {
    final saved = jsonDecode(await _storage.read(_alertsKey) ?? '[]') as List;
    return saved.any((item) => (item as Map)['residentId'] == residentId);
  }

  /// Tells staff that the microphone needs setting up (CALL-12). It is separate
  /// from help alerts and never blocks them.
  Future<void> reportSetupProblem(String residentId) async {
    if (_openAlert(residentId, (alert) => !alert.isHelpCall) != null) return;
    _add(residentId, AlertType.setup, null);
    await _changed();
  }

  /// "On my way" (BOARD-3).
  Future<void> acknowledge(String id) => _advance(
    id,
    from: AlertStatus.sent,
    change: (alert) => alert.copyWith(
      status: AlertStatus.acknowledged,
      acknowledgedAt: _clock().toUtc(),
    ),
  );

  /// "Handled" (BOARD-4).
  Future<void> markHandled(String id) => _advance(
    id,
    from: AlertStatus.acknowledged,
    change: (alert) => alert.copyWith(
      status: AlertStatus.handled,
      handledAt: _clock().toUtc(),
    ),
  );

  Future<void> _advance(
    String id, {
    required AlertStatus from,
    required Alert Function(Alert) change,
  }) async {
    final alert = byId(id);
    if (alert == null || alert.status != from) return;
    _replace(change(alert));
    await _changed();
  }

  Alert? _openAlert(String residentId, bool Function(Alert) test) => _alerts
      .where(
        (alert) =>
            alert.residentId == residentId && alert.isOpen && test(alert),
      )
      .firstOrNull;

  Alert _add(String residentId, AlertType type, String? quote) {
    final alert = Alert(
      id: newId(),
      residentId: residentId,
      type: type,
      status: AlertStatus.pending,
      quote: quote,
      createdAt: _clock().toUtc(),
    );
    _alerts = [..._alerts, alert];
    return alert;
  }

  void _replace(Alert changed) => _alerts = [
    for (final alert in _alerts) alert.id == changed.id ? changed : alert,
  ];

  Future<void> _changed() {
    _notify();
    // One save at a time, so an older list never overwrites a newer one.
    return _lastSave = _lastSave.then((_) => _save());
  }

  Future<void> _save() async {
    final saving = [
      for (final alert in _alerts)
        alert.status == AlertStatus.pending
            ? alert.copyWith(status: AlertStatus.sent)
            : alert,
    ];
    final text = jsonEncode([for (final alert in saving) alert.toJson()]);
    try {
      await _storage.write(_alertsKey, text);
      if (await _storage.read(_alertsKey) != text) {
        throw StateError('Alerts were not saved');
      }
    } catch (error) {
      // Any failure keeps the alert pending and tries again (CALL-5).
      debugPrint('Alerts not saved, will retry: ${error.runtimeType}');
      if (!_disposed) {
        _retry?.cancel();
        _retry = Timer(retryInterval, _changed);
      }
      return;
    }
    _retry?.cancel();
    final savedIds = {for (final alert in saving) alert.id};
    _alerts = [
      for (final alert in _alerts)
        alert.status == AlertStatus.pending && savedIds.contains(alert.id)
            ? alert.copyWith(status: AlertStatus.sent)
            : alert,
    ];
    _notify();
  }

  void _notify() {
    if (!_disposed) notifyListeners();
  }

  @override
  void dispose() {
    _disposed = true;
    _retry?.cancel();
    super.dispose();
  }
}
