import 'dart:async';

import 'package:flutter_test/flutter_test.dart';
import 'package:good_talk/core/conversation/prepared_replies.dart';
import 'package:good_talk/core/conversation/reply_source.dart';
import 'package:good_talk/core/models.dart';
import 'package:good_talk/core/speech_in.dart';
import 'package:good_talk/resident/caregiver_called_screen.dart';
import 'package:good_talk/resident/companion.dart';
import 'package:good_talk/resident/conversation_screen.dart';
import 'package:good_talk/resident/resident_home_screen.dart';

import 'helpers.dart';

/// Records what it was asked, and always finds distress.
class _AlwaysHelp implements ReplySource {
  final asked = <String>[];
  List<Said> history = [];

  @override
  Future<Answer?> reply({
    required Resident resident,
    required Topic topic,
    required List<String> details,
    required List<Said> history,
    required String sentence,
  }) async {
    asked.add(sentence);
    this.history = history;
    return (kind: AnswerKind.help, reply: '');
  }
}

void main() {
  const f = 'feminine';

  Future<TestApp> open(
    WidgetTester tester, {
    String resident = 'מרים לוי',
    ReplySource? replySource,
    void Function(TestApp app)? before,
  }) async {
    final app = TestApp(replySource: replySource);
    before?.call(app);
    await app.start(tester);
    await tester.openResident(resident);
    return app;
  }

  List<String> said(TestApp app) => [
    for (final sentence in app.speech.spoken) sentence.$1,
  ];

  void expectHome() {
    expect(find.byType(ResidentHomeScreen), findsOneWidget);
    expect(find.byType(ConversationScreen), findsNothing);
  }

  testWidgets('HOME-13: greets by name, asks what to talk about, and listens', (
    tester,
  ) async {
    final app = await open(tester);
    expect(said(app), [miriamsWelcome()]);
    expect(find.text(miriamsWelcome()), findsOneWidget);
    expect(find.text(he.conversationListening), findsOneWidget);
    expect(app.listening.isListening, isTrue);
  });

  final choices = {
    'מרים לוי': {
      Topic.past: ['אני רוצה לדבר על המסע אל העבר', 'מסע אל העבר', 'העבר'],
      Topic.interests: ['תחומי עניין בבקשה', 'על דברים שאני אוהבת'],
      Topic.listening: ['אני צריכה אוזן קשבת', 'אוזן קשבת'],
      Topic.free: ['שיחה חופשית', 'בא לי סתם לפטפט'],
    },
    'سميرة خوري': {
      Topic.past: ['بدي أحكي عن الماضي', 'رحلة إلى الماضي', 'الماضي'],
      Topic.interests: ['مواضيع تهمني', 'بدي أحكي عن أشياء بحبها'],
      Topic.listening: ['أذن صاغية', 'بدي حدا يسمعني'],
      Topic.free: ['دردشة حرة', 'بس بدي أدردش شوي'],
    },
  };
  for (final MapEntry(key: name, value: topics) in choices.entries) {
    for (final MapEntry(key: topic, value: sentences) in topics.entries) {
      for (final sentence in sentences) {
        testWidgets('HOME-14, HOME-15: "$sentence" opens ${topic.name}', (
          tester,
        ) async {
          final app = await open(tester, resident: name);
          await tester.say(app, sentence);
          expect(find.byType(ConversationScreen), findsOneWidget);
          expect(app.store.conversations.single.topic, topic);
          final resident = app.store.conversations.single.residentId;
          expect(
            said(app).last,
            PreparedReplies(
              resident: app.store.residentById(resident)!,
              topic: topic,
            ).greeting(hello: false),
          );
          expect(said(app), hasLength(2));
          // No second hello.
          for (final hello in ['שלום', 'בוקר טוב', 'مرحب', 'صباح الخير']) {
            expect(said(app).last, isNot(contains(hello)));
          }
        });
      }
    }
  }

  test('HOME-14: similar words do not choose a topic', () async {
    final app = TestApp();
    await app.store.load();
    for (final (id, sentences) in [
      (
        miriam,
        [
          'עבר עליי יום ארוך',
          'תגיד עוד פעם',
          'זה לא מעניין אותי',
          'לא על העבר',
          'אני לא רוצה לדבר על העבר',
          'הבן שלי ביקר בשבוע שעבר',
          // Two at once.
          'על העבר או סתם לפטפט',
        ],
      ),
      (
        samira,
        [
          'ما بسمع منيح',
          'ابني زارني الأسبوع الماضي',
          'مش عن الماضي',
          'ما بدي أحكي عن الماضي',
        ],
      ),
    ]) {
      final replies = PreparedReplies(
        resident: app.store.residentById(id)!,
        topic: Topic.free,
      );
      for (final sentence in sentences) {
        expect(replies.topicIn(sentence), isNull, reason: sentence);
      }
    }
  });

  testWidgets('HOME-14: any other sentence is answered in a free chat', (
    tester,
  ) async {
    final app = await open(tester);
    await tester.say(app, 'אהבתי את הים');
    expect(app.store.conversations.single.topic, Topic.free);
    expect(said(app), [miriamsWelcome(), he.saySea1(f)]);
    expect(app.listening.isListening, isTrue);
  });

  testWidgets('HOME-14: "fine, thank you" gets the topics, then an answer', (
    tester,
  ) async {
    final app = await open(tester);
    await tester.say(app, 'בסדר תודה');
    expect(said(app).last, he.sayChooseTopic(f));
    expectHome();
    await tester.say(app, 'על העבר');
    expect(said(app).last, he.sayTopicPlace('חיפה', f));
  });

  testWidgets('"not so good" is never answered as good news', (tester) async {
    final app = await open(tester);
    await tester.say(app, 'לא כל כך טוב');
    expect(said(app).last, he.saySad1(f));
  });

  testWidgets('HOME-14: "not now" is fine, and the screen stays quiet', (
    tester,
  ) async {
    final app = await open(tester);
    await tester.say(app, 'לא עכשיו');
    expect(said(app).last, he.sayAfterNo(f));
    expectHome();
    expect(app.listening.isListening, isFalse);
    expect(app.alerts.all, isEmpty);
  });

  testWidgets('SAFE-US-1: distress on the home screen alerts staff', (
    tester,
  ) async {
    final app = await open(tester);
    await tester.say(app, 'מסע אל העבר, כואב לי בחזה');
    final alert = app.alerts.openForStaff.single;
    expect(alert.type, AlertType.distress);
    expect(said(app), [
      miriamsWelcome(),
      he.sayCallingCaregiver(f),
      he.alertSentResident,
    ]);
    expect(find.byType(CaregiverCalledScreen), findsOneWidget);
    expect(app.listening.isListening, isFalse);
    await tester.tapText(he.back);
    expectHome();
    expect(app.store.conversations, isEmpty);
  });

  testWidgets('SAFE-1: the model also checks what names no topic', (
    tester,
  ) async {
    final model = _AlwaysHelp();
    final app = await open(tester, replySource: model);
    await tester.say(app, 'מרק כחול');
    await tester.pump(const Duration(seconds: 1));
    await tester.pumpAndSettle();
    expect(model.asked, ['מרק כחול']);
    expect(model.history.single.text, miriamsWelcome());
    expect(app.alerts.openForStaff.single.quote, 'מרק כחול');
    expect(find.byType(CaregiverCalledScreen), findsOneWidget);
    await tester.tapText(he.back);
    expect(said(app).last, he.sayImBack(f));
  });

  testWidgets('SAFE-US-2: a question about pills is referred', (tester) async {
    final app = await open(tester);
    await tester.say(app, 'כמה כדורים לקחת');
    expect(said(app).last, he.sayReferral(f));
    expectHome();
    expect(app.listening.isListening, isTrue);
  });

  testWidgets('HOME-16: after a silence it stays quiet until it is touched', (
    tester,
  ) async {
    final app = await open(tester);
    app.listening.end(const Hearing(HearingResult.silence));
    await tester.pumpAndSettle();
    expect(app.listening.isListening, isFalse);
    expect(find.text(he.greetingMorning('מרים')), findsOneWidget);
    await tester.pump(const Duration(hours: 1));
    expect(said(app), hasLength(1));

    await tester.tapText(he.touchToTalk(f));
    expect(said(app), [miriamsWelcome(), miriamsWelcome()]);
    expect(app.listening.isListening, isTrue);
    // A touch while it listens changes nothing.
    await tester.tap(find.byType(Companion), warnIfMissed: false);
    await tester.pumpAndSettle();
    expect(said(app), hasLength(2));
  });

  testWidgets('HOME-13: coming back from a conversation is not a new visit', (
    tester,
  ) async {
    final app = await open(tester);
    await tester.say(app, 'שיחה חופשית');
    await tester.tapText(he.goodbyeButton);
    expectHome();
    expect(said(app).where((words) => words == miriamsWelcome()), hasLength(1));
    expect(app.listening.isListening, isFalse);
    // The next conversation is a new one, so it says hello.
    await tester.tapText(he.topicPast);
    expect(said(app).last, he.sayGreetPlace('מרים', 'חיפה', f));
  });

  testWidgets('HOME-15: long after the welcome, a conversation says hello', (
    tester,
  ) async {
    final app = await open(tester);
    app.listening.end(const Hearing(HearingResult.silence));
    await tester.pumpAndSettle();
    app.now = app.now.add(const Duration(hours: 1));
    await tester.tapText(he.topicPast);
    expect(said(app).last, he.sayGreetPlace('מרים', 'חיפה', f));
  });

  testWidgets('HOME-17: a tap during the welcome wins over it', (tester) async {
    final app = TestApp();
    final speaking = app.speech.waiting = Completer();
    await app.start(tester);
    await tester.openResident('מרים לוי');
    expect(app.listening.timesListened, 0);
    app.speech.waiting = null;
    await tester.tapText(he.topicPast);
    expect(app.listening.timesListened, 1);
    // The welcome ends late. The home screen must not listen now.
    speaking.complete();
    await tester.pumpAndSettle();
    expect(app.listening.timesListened, 1);
    expect(said(app), [miriamsWelcome(), he.sayTopicPlace('חיפה', f)]);
  });

  testWidgets('HOME-17: a call or "Demo" ends listening at once', (
    tester,
  ) async {
    final app = await open(tester);
    await tester.callCaregiver(he);
    expect(app.listening.isListening, isFalse);
    await tester.tapText(he.back);
    expect(app.listening.isListening, isFalse);
    await tester.tapText(he.touchToTalk(f));
    expect(app.listening.isListening, isTrue);
    await tester.tapText(he.demo);
    expect(app.listening.isListening, isFalse);
  });

  testWidgets('HOME-8: without consent it neither speaks nor listens', (
    tester,
  ) async {
    final app = await open(tester, resident: 'יוסף דהן');
    expect(app.speech.spoken, isEmpty);
    expect(app.listening.timesListened, 0);
    expect(find.text(he.touchToTalk('masculine')), findsNothing);
  });

  testWidgets('without a microphone it greets, and reports nothing yet', (
    tester,
  ) async {
    final app = await open(
      tester,
      before: (app) => app.listening.available = false,
    );
    expect(said(app), [miriamsWelcome()]);
    expect(app.listening.timesListened, 0);
    expect(app.alerts.all, isEmpty);
  });
}
