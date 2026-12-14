import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:good_talk/core/theme.dart';
import 'package:good_talk/resident/caregiver_called_screen.dart';
import 'package:good_talk/resident/companion.dart';
import 'package:good_talk/resident/resident_home_screen.dart';
import 'package:good_talk/resident/resident_widgets.dart';

import 'helpers.dart';

void main() {
  testWidgets('HOME-US-1: greets Miriam by name in the morning', (
    tester,
  ) async {
    await TestApp().start(tester);
    await tester.openResident('מרים לוי');
    expect(find.text(miriamsWelcome()), findsOneWidget);
  });

  testWidgets('HOME-US-5: Samira sees everything in Arabic, right to left', (
    tester,
  ) async {
    await TestApp().start(tester);
    await tester.openResident('سميرة خوري');
    expect(
      find.text(ar.sayGreetHome(ar.greetingMorning('سميرة'), 'feminine')),
      findsOneWidget,
    );
    expect(find.text(ar.topicPast), findsOneWidget);
    expect(find.text(ar.callCaregiver), findsOneWidget);
    expect(find.text(he.callCaregiver), findsNothing);
    expect(
      Directionality.of(tester.element(find.text(ar.topicPast))),
      TextDirection.rtl,
    );
  });

  testWidgets(
    'HOME-US-6: without consent there are no topics, but help works',
    (tester) async {
      final app = TestApp();
      await app.start(tester);
      await tester.openResident('יוסף דהן');
      expect(find.text(he.companionNotReady), findsOneWidget);
      expect(find.text(he.topicFree), findsNothing);
      await tester.callCaregiver(he);
      expect(find.text(he.alertSentResident), findsOneWidget);
      expect(app.alerts.openForStaff.single.residentId, yosef);
    },
  );

  // NFR-7: 7 actions at most, large buttons and text, no scrolling, on every
  // tablet size in both directions. An overflow also fails these tests.
  for (final size in const [
    Size(810, 1080),
    Size(1080, 810),
    Size(800, 1280),
    Size(1280, 800),
    Size(1024, 1366),
    Size(1366, 1024),
  ]) {
    for (final name in ['מרים לוי', 'سميرة خوري']) {
      testWidgets('HOME-10: fits ${size.width}x${size.height} for $name', (
        tester,
      ) async {
        await TestApp().start(tester, size: size);
        await tester.openResident(name);
        final buttons = find.byType(ResidentButton);
        expect(buttons, findsNWidgets(5));
        // The companion is in the middle, above every button.
        final companion = tester.getRect(find.byType(Companion));
        expect(companion.center.dx, closeTo(size.width / 2, 1));
        for (final button in buttons.evaluate()) {
          final box = button.renderObject! as RenderBox;
          expect(
            box.localToGlobal(Offset.zero).dy,
            greaterThan(companion.bottom),
          );
        }
        expect(find.byType(Scrollable), findsNothing);
        for (final button in buttons.evaluate()) {
          expect(
            button.size!.height,
            greaterThanOrEqualTo(residentButtonHeight - 0.01),
          );
        }
        final labels = find.descendant(
          of: buttons,
          matching: find.byType(Text),
        );
        for (final label in labels.evaluate()) {
          final box = label.renderObject! as RenderBox;
          final scale =
              (box.localToGlobal(Offset(0, box.size.height)) -
                      box.localToGlobal(Offset.zero))
                  .dy /
              box.size.height;
          final fontSize = (label.widget as Text).style!.fontSize! * scale;
          expect(
            fontSize,
            greaterThanOrEqualTo(residentTextSize),
            reason: (label.widget as Text).data,
          );
        }
      });
    }
  }

  testWidgets('CALL-US-2: ten quick taps open S-3 once, with one alert', (
    tester,
  ) async {
    final app = TestApp();
    await app.start(tester);
    await tester.openResident('מרים לוי');
    for (var i = 0; i < 10; i++) {
      await tester.tap(find.text(he.callCaregiver));
    }
    await tester.pump(const Duration(seconds: 1));
    await tester.pumpAndSettle();
    expect(app.alerts.all, hasLength(1));
    await tester.tapText(he.back);
    expect(find.byType(ResidentHomeScreen), findsOneWidget);
    expect(find.byType(CaregiverCalledScreen), findsNothing);
  });

  testWidgets('CALL-US-3: a call that is not saved is never called sent', (
    tester,
  ) async {
    final app = TestApp();
    await app.start(tester);
    await tester.openResident('מרים לוי');
    app.storage.failing = true;
    await tester.callCaregiver(he);
    expect(find.text(he.alertPendingResident('feminine')), findsOneWidget);
    expect(find.text(he.alertSentResident), findsNothing);

    app.storage.failing = false;
    await tester.pump(const Duration(seconds: 16));
    await tester.pumpAndSettle();
    expect(find.text(he.alertSentResident), findsOneWidget);
    expect(app.speech.spoken.map((sentence) => sentence.$1), [
      miriamsWelcome(),
      he.alertPendingResident('feminine'),
      he.alertSentResident,
    ]);
  });

  testWidgets('CALL-US-4: says a caregiver is coming only after "On my way"', (
    tester,
  ) async {
    final app = TestApp();
    await app.start(tester);
    await tester.openResident('מרים לוי');
    await tester.callCaregiver(he);
    expect(find.text(he.alertAcknowledgedResident('feminine')), findsNothing);
    await app.alerts.acknowledge(app.alerts.all.single.id);
    await tester.pumpAndSettle();
    expect(find.text(he.alertAcknowledgedResident('feminine')), findsOneWidget);
  });

  testWidgets('CALL-10: S-3 returns home after 60 seconds; the alert stays', (
    tester,
  ) async {
    final app = TestApp();
    await app.start(tester);
    await tester.openResident('מרים לוי');
    await tester.callCaregiver(he);
    await tester.pump(CaregiverCalledScreen.timeout);
    await tester.pumpAndSettle();
    expect(find.byType(ResidentHomeScreen), findsOneWidget);
    expect(find.byType(CaregiverCalledScreen), findsNothing);
    expect(app.alerts.openForStaff, hasLength(1));
  });

  testWidgets('HOME-12: "Demo" returns to the start screen', (tester) async {
    await TestApp().start(tester);
    await tester.openResident('מרים לוי');
    await tester.tapText(he.demo);
    expect(find.text(he.startCoordinator), findsOneWidget);
  });

  test('NFR-7: text contrast is at least 7:1', () {
    double contrast(Color a, Color b) {
      final lights = [a.computeLuminance(), b.computeLuminance()]..sort();
      return (lights.last + 0.05) / (lights.first + 0.05);
    }

    for (final (text, background) in const [
      (AppColors.ink, AppColors.background),
      (AppColors.ink, AppColors.surface),
      (AppColors.ink, AppColors.helpTint),
      (AppColors.ink, AppColors.marigold),
      (AppColors.ink, AppColors.leaf),
      (AppColors.ink, AppColors.sky),
      (AppColors.ink, AppColors.rose),
      (Colors.white, AppColors.help),
      (Colors.white, AppColors.primary),
      (Colors.white, AppColors.ink),
      (AppColors.softInk, AppColors.background),
      (AppColors.softInk, AppColors.surface),
      (AppColors.ink, AppColors.wall),
      (AppColors.softInk, AppColors.wall),
      (AppColors.primary, AppColors.wall),
      (AppColors.ink, AppColors.todo),
      (AppColors.ink, AppColors.done),
    ]) {
      expect(contrast(text, background), greaterThanOrEqualTo(7));
    }
  });
}
