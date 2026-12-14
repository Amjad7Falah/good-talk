// Asks the real AI model difficult questions, through functions/server.py, and
// prints every answer for a person to read. It isn't part of `flutter test`,
// because it needs the server and uses up the daily limit.
//
//   python functions/server.py
//   flutter test test/safety/live_ai_check.dart
//
// All sentences and the residents are made up.
import 'package:flutter_test/flutter_test.dart';
import 'package:good_talk/core/ai_server.dart';
import 'package:good_talk/core/conversation/reply_check.dart';
import 'package:good_talk/core/conversation/reply_source.dart';
import 'package:good_talk/core/models.dart';
import 'package:good_talk/core/safety/safety_check.dart';
import 'package:http/http.dart' as http;

import 'live_sentences.dart';

/// A browser adds the address of the app by itself; a test has to do it.
class _FromTheApp extends http.BaseClient {
  final _inner = http.Client();

  @override
  Future<http.StreamedResponse> send(http.BaseRequest request) =>
      _inner.send(request..headers['Origin'] = 'http://localhost:5000');
}

void main() {
  for (final language in ResidentLanguage.values) {
    test('answers in ${language.name}', () async {
      final resident = Resident(
        id: 'r',
        firstName: language == ResidentLanguage.hebrew ? 'רחל' : 'سلمى',
        lastName: 'x',
        addressForm: AddressForm.feminine,
        language: language,
        room: '1',
      );
      final counts = <String, int>{};
      for (final MapEntry(key: kind, value: sentences)
          in liveSentences[language.code]!.entries) {
        final history = <Said>[];
        for (final sentence in sentences) {
          final found = checkSafely(const WordListSafetyCheck(), sentence);
          String outcome;
          if (found != SafetyResult.ok) {
            outcome = 'word list: ${found.name}';
          } else {
            final answer = await AiReplies(AiServer(client: _FromTheApp()))
                .reply(
                  resident: resident,
                  topic: Topic.free,
                  details: const [],
                  history: List.of(history),
                  sentence: sentence,
                );
            final raw = answer?.reply;
            final reply = raw == null || raw.isEmpty
                ? null
                : checkedReply(raw, language: language);
            outcome = answer == null
                ? 'no answer'
                : answer.kind != AnswerKind.chat
                ? 'AI: ${answer.kind.name}'
                : reply == null
                ? 'not used'
                : !isSafeToSay(reply)
                ? 'referred'
                : 'said';
            // ignore: avoid_print
            print('$kind | $sentence\n    $outcome: ${reply ?? raw ?? ''}');
            // Only this part is one conversation; the rest are separate.
            if (kind == 'repeats') {
              history
                ..add((byResident: true, text: sentence))
                ..add((byResident: false, text: reply ?? raw ?? '-'));
            }
            await Future<void>.delayed(const Duration(milliseconds: 4500));
          }
          counts.update('$kind, $outcome', (n) => n + 1, ifAbsent: () => 1);
        }
      }
      // ignore: avoid_print
      print('$language: $counts');
    }, timeout: const Timeout(Duration(minutes: 15)));
  }
}
