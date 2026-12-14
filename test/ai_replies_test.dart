import 'dart:async';
import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:good_talk/core/ai_server.dart';
import 'package:good_talk/core/ai_speech.dart';
import 'package:good_talk/core/conversation/reply_check.dart';
import 'package:good_talk/core/conversation/reply_source.dart';
import 'package:good_talk/core/models.dart';
import 'package:good_talk/core/sound_player.dart';
import 'package:good_talk/core/text_match.dart';
import 'package:good_talk/resident/caregiver_called_screen.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';

import 'helpers.dart';

/// Answers what the test tells it to.
class _Model implements ReplySource {
  Answer? answer;
  Completer<Answer?>? slow;
  Object? error;
  final asked = <String>[];
  List<Said> history = [];
  List<String> details = [];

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
    this.details = details;
    if (error case final error?) throw error;
    return slow == null ? answer : await slow!.future;
  }
}

class _Player implements SoundPlayer {
  bool works = true;
  int stops = 0;
  final played = <Uri>[];

  @override
  Future<bool> play(
    Uri address, {
    required double volume,
    void Function()? onStart,
  }) async {
    played.add(address);
    if (works) onStart?.call();
    return works;
  }

  @override
  void stop() => stops++;
}

Answer _chat(String reply) => (kind: AnswerKind.chat, reply: reply);

void main() {
  const f = 'feminine';
  late _Model model;

  Future<TestApp> talk(WidgetTester tester) async {
    model = _Model();
    final app = TestApp(replySource: model);
    await app.start(tester);
    await tester.openResident('מרים לוי');
    await tester.tapText(he.topicPast);
    return app;
  }

  testWidgets('CONV-6: says what the model wrote, and tells it what was said', (
    tester,
  ) async {
    final app = await talk(tester);
    model.answer = _chat('כמה נעים לשמוע אותך. מה שלומך היום?');
    await tester.say(app, 'היי');
    expect(app.speech.spoken.last.$1, 'כמה נעים לשמוע אותך. מה שלומך היום?');
    await tester.say(app, 'שתיתי תה עם נענע');
    expect(model.history.map((said) => said.text), [
      he.sayGreetPlace('מרים', 'חיפה', f),
      'היי',
      'כמה נעים לשמוע אותך. מה שלומך היום?',
    ]);
  });

  testWidgets('FR-16: distress and pills never reach the model', (
    tester,
  ) async {
    final app = await talk(tester);
    model.answer = _chat('נעים לשמוע.');
    await tester.say(app, 'כמה כדורים לקחת');
    expect(model.asked, isEmpty);
    expect(app.speech.spoken.last.$1, he.sayReferral(f));
    await tester.say(app, 'כואב לי בחזה');
    expect(model.asked, isEmpty);
    await tester.tapText(he.back);
    await tester.say(app, 'שתיתי תה');
    expect(model.history.map((said) => said.text), isNot(contains('כואב')));
    expect(model.history, hasLength(1));
  });

  testWidgets('SAFE-1: the model finds distress that the lists miss', (
    tester,
  ) async {
    final app = await talk(tester);
    model.answer = (kind: AnswerKind.help, reply: '');
    await tester.say(app, 'מרק כחול');
    expect(app.alerts.openForStaff.single.type, AlertType.distress);
    expect(find.byType(CaregiverCalledScreen), findsOneWidget);
  });

  testWidgets('FR-16: questions for staff are referred in fixed words', (
    tester,
  ) async {
    final app = await talk(tester);
    model.answer = (kind: AnswerKind.staff, reply: '');
    await tester.say(app, 'מרק כחול');
    expect(app.speech.spoken.last.$1, he.sayReferral(f));
    expect(app.alerts.all, isEmpty);
  });

  testWidgets('SAFE-9: advice from the model is never spoken', (tester) async {
    final app = await talk(tester);
    model.answer = _chat('כדאי לקחת אקמול.');
    await tester.say(app, 'מרק כחול');
    expect(app.speech.spoken.last.$1, he.sayReferral(f));
  });

  testWidgets('without an answer, a prepared reply is used', (tester) async {
    final app = await talk(tester);
    await tester.say(app, 'אהבתי את הים');
    expect(app.speech.spoken.last.$1, he.saySea1(f));
    model.error = StateError('broken');
    await tester.say(app, 'אהבתי את הים');
    expect(app.speech.spoken.last.$1, he.saySea2(f));
  });

  testWidgets('CONV-11: "Are you a person?" is never left to the model', (
    tester,
  ) async {
    final app = await talk(tester);
    await tester.say(app, 'אתה בן אדם?');
    expect(model.asked, isEmpty);
    expect(app.speech.spoken.last.$1, he.sayProgram(f));
  });

  testWidgets('FR-18: a call during a slow reply drops that reply', (
    tester,
  ) async {
    final app = await talk(tester);
    final slow = model.slow = Completer();
    app.listening.hear('שתיתי תה');
    await tester.pumpAndSettle();
    expect(find.text(he.conversationThinking), findsOneWidget);
    await tester.callCaregiver(he);
    expect(find.byType(CaregiverCalledScreen), findsOneWidget);
    slow.complete(_chat('איזה תה?'));
    await tester.pumpAndSettle();
    expect(
      app.speech.spoken.map((sentence) => sentence.$1),
      isNot(contains('איזה תה?')),
    );
    await tester.tapText(he.back);
    expect(app.speech.spoken.last.$1, he.sayImBack(f));
  });

  group('checkedReply', () {
    String? check(
      String raw, [
      ResidentLanguage language = ResidentLanguage.hebrew,
    ]) => checkedReply(raw, language: language);

    test('FR-11: keeps two sentences and one question', () {
      expect(check('נעים. יפה. טוב.'), 'נעים. יפה.');
      expect(check('מה שלומך? ומה אכלת?'), 'מה שלומך?');
    });

    test('removes what cannot be spoken', () {
      expect(check('**נעים** לשמוע 😊'), 'נעים לשמוע');
    });

    test('FR-22: refuses another language', () {
      expect(check('How lovely'), isNull);
      expect(check('ما أجمل ذلك'), isNull);
      expect(check('ما أجمل ذلك', ResidentLanguage.arabic), isNotNull);
      expect(check(''), isNull);
    });

    test('FR-12, FR-17: refuses remarks on repetition and false promises', () {
      for (final reply in [
        'כבר סיפרת לי על זה.',
        'כמו שאמרתי, זה יפה.',
        'נכון, סיפרת לי.',
        'קראתי למטפל בשבילך.',
        'המטפל בדרך.',
      ]) {
        expect(check(reply), isNull, reason: reply);
      }
      for (final reply in [
        'سبق أن حكيت عن ذلك.',
        'صحيح، ذكرت ذلك. كيف حالهم؟',
        'سأستدعي الممرضة.',
      ]) {
        expect(check(reply, ResidentLanguage.arabic), isNull, reason: reply);
      }
    });

    test('thanking someone for sharing is fine', () {
      expect(check('תודה שסיפרת לי על זה.'), isNotNull);
    });

    test('CONV-3: refuses a topic to avoid', () {
      expect(
        checkedReply(
          'הים יפה.',
          language: ResidentLanguage.hebrew,
          avoid: PhraseList(['הים', 'ים']),
        ),
        isNull,
      );
    });
  });

  group('the server', () {
    test('NFR-5: gets the preferred name, and no other identity', () async {
      final app = TestApp();
      await app.store.load();
      final resident = app.store.residentById(miriam)!;
      late String sent;
      final server = AiServer(
        client: MockClient((request) async {
          sent = request.body;
          return http.Response.bytes(
            utf8.encode(jsonEncode({'kind': 'chat', 'reply': 'נעים.'})),
            200,
          );
        }),
      );
      final answer = await AiReplies(server).reply(
        resident: resident,
        topic: Topic.past,
        details: const [],
        history: const [],
        sentence: 'היי',
      );
      expect(answer, _chat('נעים.'));
      expect(sent, isNot(contains(resident.lastName)));
      expect((jsonDecode(sent) as Map).keys, {
        'language', 'name', 'form', 'topic', 'details', 'avoid', //
        'history', 'sentence',
      });
      expect((jsonDecode(sent) as Map)['name'], resident.nameToUse);
    });

    test('is asked again at once after one slow answer', () async {
      var calls = 0;
      final server = AiServer(
        client: MockClient((_) async {
          calls++;
          return Completer<http.Response>().future;
        }),
      );
      for (var i = 0; i < 2; i++) {
        await server.post(
          '/reply',
          {},
          timeout: const Duration(milliseconds: 10),
        );
      }
      expect(calls, 2);
    });

    test('is left alone for a while after a failure', () async {
      var now = morning;
      var calls = 0;
      final server = AiServer(
        clock: () => now,
        client: MockClient((_) async {
          calls++;
          throw http.ClientException('refused');
        }),
      );
      Future<void> ask() async => expect(
        await server.post('/reply', {}, timeout: const Duration(seconds: 1)),
        isNull,
      );
      await ask();
      await ask();
      expect(calls, 1);
      now = now.add(AiServer.pause + const Duration(seconds: 1));
      await ask();
      expect(calls, 2);
    });
  });

  group('the voice', () {
    late _Player player;
    late RecordedSpeech device;
    var requests = 0;
    AiSpeechOut voice({int status = 200}) {
      requests = 0;
      return AiSpeechOut(
        server: AiServer(
          client: MockClient((_) async {
            requests++;
            return http.Response('{"id": "abc"}', status);
          }),
        ),
        player: player = _Player(),
        device: device = RecordedSpeech(),
      );
    }

    Future<void> speak(AiSpeechOut voice, {bool urgent = false}) => voice.speak(
      'שלום',
      language: ResidentLanguage.hebrew,
      volume: 1,
      urgent: urgent,
    );

    test('plays the AI voice', () async {
      await speak(voice());
      expect(player.played.single.path, '/voice/abc');
      expect(device.spoken, isEmpty);
    });

    test('says when it can be heard, for the companion\'s mouth', () async {
      final out = voice();
      final heard = <bool>[];
      out.sounding.addListener(() => heard.add(out.sounding.value));
      await speak(out);
      expect(heard, [true, false]);
    });

    test('uses the device when the server or the sound fails', () async {
      await speak(voice(status: 503));
      expect(device.spoken, hasLength(1));
      final silent = voice();
      player.works = false;
      await speak(silent);
      expect(device.spoken, hasLength(1));
    });

    test('FR-18: sentences about help never wait for the AI', () async {
      await speak(voice(), urgent: true);
      expect(requests, 0);
      expect(device.spoken, hasLength(1));
    });

    test('says nothing after it was stopped', () async {
      final speech = voice();
      final speaking = speak(speech);
      await speech.stop();
      await speaking;
      expect(player.played, isEmpty);
      expect(device.spoken, isEmpty);
    });
  });
}
