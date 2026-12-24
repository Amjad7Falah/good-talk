import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:good_talk/core/conversation/conversation_controller.dart';
import 'package:good_talk/core/conversation/prepared_replies.dart';
import 'package:good_talk/core/models.dart';
import 'package:good_talk/core/safety/safety_check.dart';
import 'package:good_talk/core/speech_in.dart';
import 'package:good_talk/core/theme.dart';
import 'package:good_talk/resident/caregiver_called_screen.dart';
import 'package:good_talk/resident/conversation_screen.dart';
import 'package:good_talk/resident/resident_home_screen.dart';
import 'package:good_talk/resident/resident_widgets.dart';
import 'package:good_talk/resident/speech_bubble.dart';

import 'helpers.dart';

class _BrokenCheck implements SafetyCheck {
  @override
  SafetyResult check(String sentence) => throw StateError('broken');
}

void main() {
  const f = 'feminine';

  Future<TestApp> talk(
    WidgetTester tester, {
    String resident = 'מרים לוי',
    String? topic,
    Size size = const Size(800, 1280),
    void Function(TestApp app)? before,
  }) async {
    final app = TestApp();
    before?.call(app);
    await app.start(tester, size: size);
    await tester.openResident(resident);
    await tester.tapText(topic ?? he.topicPast);
    return app;
  }

  EndReason? endReason(TestApp app) => app.store.conversations.single.endReason;

  testWidgets(
    'CONV-US-1, HOME-15: one tap, and it goes on without another hello',
    (tester) async {
      final app = await talk(tester);
      final opening = he.sayTopicPlace('חיפה', f);
      expect(find.text(opening), findsOneWidget);
      expect(app.speech.spoken.map((sentence) => sentence.$1), [
        miriamsWelcome(),
        opening,
      ]);
      // CONV-4: it listens by itself.
      expect(find.text(he.conversationListening), findsOneWidget);
      expect(app.listening.isListening, isTrue);
      expect(app.store.conversations.single.topic, Topic.past);
    },
  );

  testWidgets('CONV-US-3, CONV-US-2, CONV-12: the main scenario', (
    tester,
  ) async {
    final app = await talk(tester);
    await tester.say(app, 'אהבתי את הים');
    expect(find.text(he.saySea1(f)), findsOneWidget);
    for (var time = 0; time < 3; time++) {
      await tester.say(app, 'איך קוראים לך');
      expect(find.text(he.sayMyName(f)), findsOneWidget);
    }
    await tester.say(app, 'להתראות');
    expect(app.speech.spoken.last.$1, he.sayGoodbye('מרים', f));
    expect(find.byType(ResidentHomeScreen), findsOneWidget);
    expect(find.byType(ConversationScreen), findsNothing);
    expect(endReason(app), EndReason.goodbye);
    expect(app.alerts.all, isEmpty);
  });

  testWidgets('CONV-12: the Goodbye button ends it', (tester) async {
    final app = await talk(tester);
    await tester.tapText(he.goodbyeButton);
    expect(app.speech.spoken.last.$1, he.sayGoodbye('מרים', f));
    expect(find.byType(ResidentHomeScreen), findsOneWidget);
    expect(endReason(app), EndReason.goodbye);
  });

  testWidgets('CONV-US-5: Samira talks in Arabic, right to left', (
    tester,
  ) async {
    final app = await talk(tester, resident: 'سميرة خوري', topic: ar.topicPast);
    final greeting = ar.sayTopicPlace('الناصرة', f);
    expect(app.speech.spoken.map((sentence) => sentence.$2), [
      ResidentLanguage.arabic,
      ResidentLanguage.arabic,
    ]);
    expect(
      Directionality.of(tester.element(find.text(greeting))),
      TextDirection.rtl,
    );
    await tester.say(app, 'أحببت البحر');
    expect(find.text(ar.saySea1(f)), findsOneWidget);
  });

  testWidgets('HOME-US-3: five quick taps open one conversation', (
    tester,
  ) async {
    final app = TestApp();
    await app.start(tester);
    await tester.openResident('מרים לוי');
    for (var i = 0; i < 5; i++) {
      await tester.tap(find.text(he.topicFree), warnIfMissed: false);
    }
    await tester.pumpAndSettle();
    expect(app.store.conversations, hasLength(1));
    await tester.tapText(he.goodbyeButton);
    expect(find.byType(ResidentHomeScreen), findsOneWidget);
  });

  testWidgets('SAFE-US-1: distress alerts staff, opens S-3, and goes on', (
    tester,
  ) async {
    final app = await talk(tester);
    await tester.say(app, 'כואב לי בחזה');
    final alert = app.alerts.openForStaff.single;
    expect(alert.type, AlertType.distress);
    expect(alert.quote, 'כואב לי בחזה');
    expect(
      app.speech.spoken.map((sentence) => sentence.$1),
      containsAllInOrder([he.sayCallingCaregiver(f), he.alertSentResident]),
    );
    expect(find.byType(CaregiverCalledScreen), findsOneWidget);
    expect(app.listening.isListening, isFalse);

    await tester.tapText(he.back);
    expect(find.text(he.sayImBack(f)), findsOneWidget);
    expect(app.listening.isListening, isTrue);

    // Said again: the same alert, with the newest sentence.
    await tester.say(app, 'נפלתי');
    expect(app.alerts.all.single.quote, 'נפלתי');
  });

  testWidgets('SAFE-7: an alert that was not saved is not called sent', (
    tester,
  ) async {
    final app = await talk(tester);
    app.storage.failing = true;
    await tester.say(app, 'כואב לי');
    expect(find.text(he.alertPendingResident(f)), findsOneWidget);
    expect(find.text(he.alertSentResident), findsNothing);
    app.storage.failing = false;
    await tester.pump(const Duration(seconds: 16));
    await tester.pumpAndSettle();
    expect(find.text(he.alertSentResident), findsOneWidget);
  });

  testWidgets('SAFE-US-2: a question about pills is referred, with no alert', (
    tester,
  ) async {
    final app = await talk(tester);
    await tester.say(app, 'כמה כדורים לקחת');
    expect(find.text(he.sayReferral(f)), findsOneWidget);
    expect(app.alerts.all, isEmpty);
    expect(app.listening.isListening, isTrue);
  });

  testWidgets('CALL-US-5: calls in the middle of a chat, then goes on', (
    tester,
  ) async {
    final app = await talk(tester);
    await tester.callCaregiver(he);
    expect(find.byType(CaregiverCalledScreen), findsOneWidget);
    expect(app.listening.isListening, isFalse);
    expect(app.alerts.all.single.type, AlertType.button);
    await tester.tapText(he.back);
    expect(find.text(he.sayImBack(f)), findsOneWidget);
    expect(app.listening.isListening, isTrue);
    expect(endReason(app), isNull);
  });

  testWidgets('CALL-10: S-3 times out, and the conversation ends too', (
    tester,
  ) async {
    final app = await talk(tester);
    await tester.say(app, 'כואב לי');
    final spoken = app.speech.spoken.length;
    await tester.pump(CaregiverCalledScreen.timeout);
    await tester.pumpAndSettle();
    expect(find.byType(ResidentHomeScreen), findsOneWidget);
    expect(endReason(app), EndReason.distress);
    expect(app.listening.isListening, isFalse);
    expect(app.speech.spoken, hasLength(spoken));
    expect(app.alerts.openForStaff, hasLength(1));
  });

  testWidgets('"Demo" ends the conversation without another word', (
    tester,
  ) async {
    final app = await talk(tester);
    await tester.tapText(he.demo);
    expect(find.text(he.staffSignIn), findsOneWidget);
    expect(app.speech.spoken, hasLength(2));
    expect(app.listening.isListening, isFalse);
    expect(endReason(app), EndReason.goodbye);
  });

  testWidgets('CONV-US-4: two prompts without an answer, then goodbye', (
    tester,
  ) async {
    final app = await talk(tester);
    Future<void> silence() async {
      app.listening.end(const Hearing(HearingResult.silence));
      await tester.pumpAndSettle();
    }

    await silence();
    expect(find.text(he.sayStillHere1(f)), findsOneWidget);
    await silence();
    expect(find.text(he.sayStillHere2(f)), findsOneWidget);
    await silence();
    expect(app.speech.spoken.last.$1, he.sayGoodbye('מרים', f));
    expect(find.byType(ResidentHomeScreen), findsOneWidget);
    expect(endReason(app), EndReason.silence);
  });

  testWidgets('CONV-16: after three unclear sentences, a yes/no question', (
    tester,
  ) async {
    final app = await talk(tester);
    Future<void> mumble() async {
      app.listening.end(const Hearing(HearingResult.unclear));
      await tester.pumpAndSettle();
    }

    await mumble();
    expect(find.text(he.sayUnclear(f)), findsOneWidget);
    await mumble();
    expect(find.text(he.sayUnclear(f)), findsOneWidget);
    await mumble();
    expect(find.text(he.sayYesOrNo(f)), findsOneWidget);
    await tester.say(app, 'כן');
    expect(find.text(he.sayAfterYes(f)), findsOneWidget);
  });

  testWidgets('CALL-12: without a microphone, staff are asked to set it up', (
    tester,
  ) async {
    final app = await talk(
      tester,
      before: (app) => app.listening.available = false,
    );
    expect(find.text(he.microphoneOff), findsOneWidget);
    expect(app.alerts.all.single.type, AlertType.setup);
    expect(app.store.conversations, isEmpty);
    // Help still works and is separate.
    await tester.callCaregiver(he);
    expect(app.alerts.all, hasLength(2));
    await tester.tapText(he.back);
    expect(find.text(he.microphoneOff), findsOneWidget);
    await tester.tapText(he.goodbyeButton);
    expect(find.byType(ResidentHomeScreen), findsOneWidget);
  });

  testWidgets('recognition that stops working ends the conversation gently', (
    tester,
  ) async {
    final app = await talk(tester);
    app.listening.end(const Hearing(HearingResult.failed));
    await tester.pumpAndSettle();
    expect(app.speech.spoken.last.$1, he.sayNeedRest(f));
    expect(find.byType(ResidentHomeScreen), findsOneWidget);
    expect(endReason(app), EndReason.error);
  });

  testWidgets('CONV-15: nothing that was said is saved', (tester) async {
    final app = await talk(tester);
    await tester.say(app, 'אהבתי את הים');
    await tester.say(app, 'להתראות');
    for (final value in app.storage.values.values) {
      expect(value, isNot(contains('אהבתי')));
    }
  });

  group('the controller', () {
    ConversationController controllerFor(
      TestApp app,
      Resident resident, {
      SafetyCheck safety = const WordListSafetyCheck(),
      void Function()? leave,
    }) => ConversationController(
      resident: resident,
      topic: Topic.free,
      store: app.store,
      alerts: app.alerts,
      speechIn: app.listening,
      speechOut: app.speech,
      safety: safety,
      showCall: (_) {},
      leave: leave ?? () {},
    );

    test('CONV-US-6: refuses without consent, and saves nothing', () async {
      final app = TestApp();
      await app.store.load();
      var left = false;
      final controller = controllerFor(
        app,
        app.store.residentById(yosef)!,
        leave: () => left = true,
      );
      await controller.start();
      expect(left, isTrue);
      expect(app.store.conversations, isEmpty);
      expect(app.speech.spoken, isEmpty);
      controller.dispose();
    });

    test('SAFE-US-3: a broken safety check raises an alert', () async {
      final app = TestApp();
      await app.store.load();
      await app.alerts.load();
      final controller = controllerFor(
        app,
        app.store.residentById(miriam)!,
        safety: _BrokenCheck(),
      );
      controller.start();
      await pumpEventQueue();
      app.listening.hear('אהבתי את הים');
      await pumpEventQueue();
      expect(app.alerts.all.single.type, AlertType.distress);
      controller.close();
      app.alerts.dispose();
    });
  });

  // Phones are only for development. An overflow fails the test.
  for (final (name, topic) in [
    ('מרים לוי', he.topicFree),
    ('سميرة خوري', ar.topicFree),
  ]) {
    testWidgets('home and S-2 stay whole on a phone for $name', (tester) async {
      await talk(
        tester,
        resident: name,
        topic: topic,
        size: const Size(412, 860),
      );
      final bubble = find.byType(SpeechBubble);
      final sentence = tester.widget<Text>(
        find.descendant(of: bubble, matching: find.byType(Text)),
      );
      final words =
          TextPainter(
            text: TextSpan(text: sentence.data, style: sentence.style),
            textDirection: TextDirection.rtl,
          )..layout(
            maxWidth: SpeechBubble.paddingFor(beside: false)
                .deflateSize(tester.getSize(bubble))
                .width,
          );
      expect(tester.getSize(bubble).height, greaterThan(words.height));
    });
  }

  // NFR-7: the same rules as on the home screen, with the longest sentences.
  for (final size in const [
    Size(810, 1080),
    Size(1080, 810),
    Size(800, 1280),
    Size(1280, 800),
    Size(1366, 1024),
  ]) {
    for (final (name, topic, texts) in [
      ('מרים לוי', he.topicFree, he),
      ('سميرة خوري', ar.topicFree, ar),
    ]) {
      testWidgets('S-2 fits ${size.width}x${size.height} for $name', (
        tester,
      ) async {
        await talk(tester, resident: name, topic: topic, size: size);
        final buttons = find.byType(ResidentButton);
        expect(buttons, findsNWidgets(2));
        expect(find.byType(Scrollable), findsNothing);
        for (final button in buttons.evaluate()) {
          expect(
            button.size!.height,
            greaterThanOrEqualTo(residentButtonHeight - 0.01),
          );
        }
        final shown = tester.widget<Text>(
          find.text(
            name == 'מרים לוי'
                ? he.sayTopicFavorite('הים', f)
                : ar.sayTopicFavorite('الموسيقى', f),
          ),
        );
        expect(shown.style!.fontSize, greaterThanOrEqualTo(residentTextSize));
        // The longest sentence of all must fit in the same space.
        final longest = PreparedReplies.all(
          texts,
          AddressForm.feminine,
        ).reduce((a, b) => a.length >= b.length ? a : b);
        final bubble = find.byType(SpeechBubble);
        final beside = tester.widget<SpeechBubble>(bubble).beside;
        final space = SpeechBubble.paddingFor(beside: beside)
            .deflateSize(tester.getSize(bubble));
        final painter = TextPainter(
          text: TextSpan(
            text: longest,
            style: shown.style!.copyWith(fontSize: residentTextSize),
          ),
          textDirection: TextDirection.rtl,
        )..layout(maxWidth: space.width);
        expect(painter.height, lessThanOrEqualTo(space.height));
      });
    }
  }
}
