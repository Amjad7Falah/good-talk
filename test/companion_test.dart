import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:good_talk/resident/companion.dart';
import 'package:good_talk/resident/conversation_screen.dart';

import 'helpers.dart';

void main() {
  CompanionPose pose(WidgetTester tester) => tester
      .widgetList<CustomPaint>(find.byType(CustomPaint))
      .map((paint) => paint.painter)
      .whereType<CompanionPainter>()
      .single
      .pose
      .value;

  testWidgets('CONV-3: the mouth moves only while the voice is heard', (
    tester,
  ) async {
    final sounding = ValueNotifier(false);
    addTearDown(sounding.dispose);
    Future<void> show(CompanionMood mood) => tester.pumpWidget(
      MaterialApp(
        home: Companion(mood: mood, sounding: sounding),
      ),
    );
    Future<double> widestMouth() async {
      var widest = 0.0;
      for (var i = 0; i < 60; i++) {
        await tester.pump(const Duration(milliseconds: 16));
        final mouth = pose(tester).mouth;
        if (mouth > widest) widest = mouth;
      }
      return widest;
    }

    await show(CompanionMood.speaking);
    expect(await widestMouth(), 0);
    sounding.value = true;
    expect(await widestMouth(), greaterThan(0.5));
    sounding.value = false;
    await widestMouth();
    expect(pose(tester).mouth, lessThan(0.01));

    await show(CompanionMood.listening);
    await widestMouth();
    expect(pose(tester).listening, greaterThan(0.9));
    expect(pose(tester).speaking, lessThan(0.1));
  });

  testWidgets('stands still when the device asks for less movement', (
    tester,
  ) async {
    await tester.pumpWidget(
      const MediaQuery(
        data: MediaQueryData(disableAnimations: true),
        child: Center(child: Companion(mood: CompanionMood.listening)),
      ),
    );
    await tester.pump(const Duration(seconds: 10));
    expect(pose(tester).time, 0);
    expect(pose(tester).listening, 1);
    expect(tester.binding.hasScheduledFrame, isFalse);
  });

  testWidgets('moves through a whole conversation and stops after it', (
    tester,
  ) async {
    final app = TestApp();
    await app.start(tester);
    tester.platformDispatcher.clearAccessibilityFeaturesTestValue();
    Future<void> tap(String text) async {
      await tester.tap(find.text(text));
      for (var i = 0; i < 40; i++) {
        await tester.pump(const Duration(milliseconds: 50));
      }
    }

    await tap(he.startResident);
    await tap('מרים לוי');
    await tap(he.topicPast);
    expect(pose(tester).listening, greaterThan(0.9));
    expect(pose(tester).time, greaterThan(0));
    await tap(he.goodbyeButton);
    expect(find.byType(ConversationScreen), findsNothing);
    expect(pose(tester).listening, 0);
  });
}
