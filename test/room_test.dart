import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:good_talk/core/israel_time.dart';
import 'package:good_talk/core/models.dart';
import 'package:good_talk/core/theme.dart';
import 'package:good_talk/resident/balanced_text.dart';
import 'package:good_talk/resident/caregiver_called_screen.dart';
import 'package:good_talk/resident/room.dart';

import 'helpers.dart';

void main() {
  DayPart window(WidgetTester tester) => tester
      .widgetList<CustomPaint>(find.byType(CustomPaint))
      .map((paint) => paint.painter)
      .whereType<RoomPainter>()
      .single
      .dayPart;

  testWidgets('the window on S-1 and S-2 shows the same time as the greeting', (
    tester,
  ) async {
    final app = TestApp()..now = DateTime.utc(2026, 12, 14, 20);
    await app.start(tester);
    await tester.tapText(he.startResident);
    await tester.tapText('מרים לוי');
    expect(find.text(miriamsWelcome(he.greetingNight('מרים'))), findsOneWidget);
    expect(window(tester), DayPart.night);
    await tester.tapText(he.topicPast);
    expect(window(tester), DayPart.night);
  });

  testWidgets('every view can be drawn, wide and narrow', (tester) async {
    for (final part in DayPart.values) {
      for (final size in const [Size(700, 400), Size(260, 240)]) {
        await tester.pumpWidget(
          Center(
            child: SizedBox.fromSize(
              size: size,
              child: Room(dayPart: part, companion: const SizedBox()),
            ),
          ),
        );
        expect(tester.takeException(), isNull);
      }
    }
  });

  testWidgets('CALL-6: S-3 turns calm only after somebody has answered', (
    tester,
  ) async {
    final app = TestApp();
    await app.start(tester);
    await tester.tapText(he.startResident);
    await tester.tapText('מרים לוי');
    await tester.tapText(he.callCaregiver);
    Color? color() => tester
        .widget<Scaffold>(
          find.descendant(
            of: find.byType(CaregiverCalledScreen),
            matching: find.byType(Scaffold),
          ),
        )
        .backgroundColor;
    final call = app.alerts.all.single;
    expect(call.status, AlertStatus.sent);
    expect(color(), AppColors.helpTint);
    await app.alerts.acknowledge(call.id);
    await tester.pumpAndSettle();
    expect(color(), AppColors.background);
    await tester.tapText(he.back);
  });

  testWidgets('balanced text needs no extra lines', (tester) async {
    const style = TextStyle(fontSize: 20);
    const text = 'one two three four five six seven eight nine ten eleven';
    await tester.pumpWidget(
      const MaterialApp(
        home: Center(
          child: SizedBox(
            width: 500,
            child: Center(child: BalancedText(text, style: style)),
          ),
        ),
      ),
    );
    final shown = tester.getSize(find.text(text));
    final plain = TextPainter(
      text: const TextSpan(text: text, style: style),
      textDirection: TextDirection.ltr,
    )..layout(maxWidth: 500);
    expect(shown.height, lessThanOrEqualTo(plain.height * 1.5));
    expect(shown.width, lessThan(500));
  });
}
