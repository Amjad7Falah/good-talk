import 'package:fake_async/fake_async.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:good_talk/core/alert_service.dart';
import 'package:good_talk/core/models.dart';

import 'helpers.dart';

void main() {
  late MemoryStorage storage;
  late DateTime now;
  late AlertService alerts;

  setUp(() {
    storage = MemoryStorage();
    now = morning;
    alerts = AlertService(storage, clock: () => now);
  });
  tearDown(() => alerts.dispose());

  test('CALL-US-1: a call is saved, sent and shown to staff', () async {
    final alert = await alerts.callForHelp(miriam);
    expect(alert.status, AlertStatus.sent);
    expect(alert.type, AlertType.button);
    expect(alerts.openForStaff.single.residentId, miriam);
  });

  test('CALL-US-2: ten quick calls make exactly one alert', () async {
    final calls = await Future.wait([
      for (var i = 0; i < 10; i++) alerts.callForHelp(miriam),
    ]);
    expect(alerts.all, hasLength(1));
    expect(calls.map((alert) => alert.id).toSet(), hasLength(1));
    expect(calls.map((alert) => alert.status), everyElement(AlertStatus.sent));
  });

  test(
    'CALL-US-3, CALL-5: stays pending until saved, then one alert is sent',
    () {
      fakeAsync((async) {
        // Created here so that its timers use the fake clock.
        final alerts = AlertService(storage, clock: () => now);
        storage.failing = true;
        alerts.callForHelp(miriam);
        async.flushMicrotasks();
        expect(alerts.all.single.status, AlertStatus.pending);
        expect(alerts.openForStaff, isEmpty);

        async.elapse(const Duration(seconds: 40));
        alerts.callForHelp(miriam);
        async.flushMicrotasks();
        expect(alerts.all.single.status, AlertStatus.pending);

        storage.failing = false;
        async.elapse(AlertService.retryInterval);
        expect(alerts.all.single.status, AlertStatus.sent);
      });
    },
  );

  test(
    'CALL-US-6: after an alert is handled, a call makes a new one',
    () async {
      final first = await alerts.callForHelp(miriam);
      await alerts.acknowledge(first.id);
      await alerts.markHandled(first.id);
      final second = await alerts.callForHelp(miriam);
      expect(second.id, isNot(first.id));
      expect(alerts.openForStaff.single.id, second.id);
      expect(alerts.handled.single.id, first.id);
    },
  );

  test(
    'CALL-8: distress upgrades the open alert, with the newest sentence',
    () async {
      final first = await alerts.callForHelp(miriam);
      await alerts.callForHelp(miriam, quote: 'נפלתי');
      final latest = await alerts.callForHelp(miriam, quote: 'כואב לי');
      expect(latest.id, first.id);
      expect(latest.type, AlertType.distress);
      expect(latest.quote, 'כואב לי');

      // A later tap must not turn it back into an ordinary call.
      final again = await alerts.callForHelp(miriam);
      expect(again.type, AlertType.distress);
      expect(alerts.all, hasLength(1));
    },
  );

  test('CALL-12: a setup alert never blocks a call for help', () async {
    await alerts.reportSetupProblem(miriam);
    await alerts.reportSetupProblem(miriam);
    expect(alerts.all, hasLength(1));
    final call = await alerts.callForHelp(miriam);
    expect(call.type, AlertType.button);
    expect(alerts.openForStaff, hasLength(2));
  });

  test('BOARD-3, BOARD-4: steps happen in order and only once', () async {
    final alert = await alerts.callForHelp(miriam);
    await alerts.markHandled(alert.id);
    expect(alerts.byId(alert.id)!.status, AlertStatus.sent);

    await alerts.acknowledge(alert.id);
    now = now.add(const Duration(minutes: 5));
    await alerts.acknowledge(alert.id);
    expect(alerts.byId(alert.id)!.acknowledgedAt, morning);

    await alerts.markHandled(alert.id);
    expect(alerts.byId(alert.id)!.handledAt, now);
  });

  test(
    'BOARD-1: distress first, then calls, then setup; oldest first',
    () async {
      await alerts.reportSetupProblem(yosef);
      now = now.add(const Duration(minutes: 1));
      await alerts.callForHelp(samira);
      now = now.add(const Duration(minutes: 1));
      await alerts.callForHelp(yosef);
      now = now.add(const Duration(minutes: 1));
      await alerts.callForHelp(miriam, quote: 'כואב לי');
      expect(
        [
          for (final alert in alerts.openForStaff)
            (alert.type, alert.residentId),
        ],
        [
          (AlertType.distress, miriam),
          (AlertType.button, samira),
          (AlertType.button, yosef),
          (AlertType.setup, yosef),
        ],
      );
    },
  );

  test('PRD 3, section 13: a saved alert survives a restart', () async {
    final alert = await alerts.callForHelp(miriam, quote: 'נפלתי');
    await alerts.acknowledge(alert.id);
    final restarted = AlertService(storage);
    addTearDown(restarted.dispose);
    await restarted.load();
    expect(
      restarted.openForStaff.single.toJson(),
      alerts.byId(alert.id)!.toJson(),
    );
  });
}
