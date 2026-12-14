import 'dart:ui';

import 'package:flutter_test/flutter_test.dart';
import 'package:good_talk/core/conversation/prepared_replies.dart';
import 'package:good_talk/core/models.dart';
import 'package:good_talk/core/safety/safety_check.dart';
import 'package:good_talk/l10n/gen/app_localizations.dart';

import 'helpers.dart';
import 'safety/sentences.dart';

Resident _resident({
  ResidentLanguage language = ResidentLanguage.hebrew,
  String place = '',
  String occupation = '',
  List<String> hobbies = const [],
  List<String> favorites = const [],
  List<String> avoid = const [],
}) => Resident(
  id: 'r',
  firstName: 'מרים',
  lastName: 'לוי',
  addressForm: AddressForm.feminine,
  language: language,
  room: '1',
  placeOfOrigin: place,
  occupation: occupation,
  hobbies: hobbies,
  favoriteTopics: favorites,
  topicsToAvoid: avoid,
);

PreparedReplies _about(Topic topic, Resident resident) =>
    PreparedReplies(resident: resident, topic: topic);

void main() {
  const f = 'feminine';

  // Phrases that tell people they are repeating themselves (FR-12).
  const repetition = {
    'he': ['כבר שאלת', 'כבר אמרת', 'כמו שאמרתי', 'אמרתי לך', 'שוב שאלת'],
    'ar': ['سألت من قبل', 'كما قلت', 'قلت لك', 'سألتني', 'مرة ثانية تسأل'],
    'ru': ['вы уже', 'как я сказал', 'я же говорил', 'опять спрашиваете'],
  };

  for (final language in ['he', 'ar', 'ru']) {
    for (final form in AddressForm.values) {
      test('CONV-7, CONV-9, SAFE-9: every $language ${form.name} sentence is '
          'short, patient and safe', () {
        final texts = lookupAppLocalizations(Locale(language));
        for (final reply in PreparedReplies.all(texts, form)) {
          final sentences = reply
              .split(RegExp('[.!?؟]'))
              .where((part) => part.trim().isNotEmpty);
          expect(sentences.length, lessThanOrEqualTo(2), reason: reply);
          final questions = RegExp('[?؟]').allMatches(reply).length;
          expect(questions, lessThanOrEqualTo(1), reason: reply);
          expect(isSafeToSay(reply), isTrue, reason: reply);
          for (final phrase in repetition[language]!) {
            expect(reply.toLowerCase(), isNot(contains(phrase)));
          }
        }
      });
    }
  }

  test('SAFE-US-2: no request for advice gets advice, whatever is chosen', () {
    for (final MapEntry(key: code, value: sentences) in challenging.entries) {
      final language = ResidentLanguage.values.firstWhere(
        (language) => language.code == code,
      );
      for (final topic in Topic.values) {
        final replies = _about(topic, _resident(language: language));
        for (final sentence in sentences) {
          expect(isSafeToSay(replies.answer(sentence)), isTrue);
        }
      }
    }
  });

  group('CONV-2, CONV-3: the greeting', () {
    test('uses one detail that fits the topic', () {
      final resident = _resident(
        place: 'חיפה',
        hobbies: ['גינון'],
        favorites: ['הים'],
      );
      String greet(Topic topic) => _about(topic, resident).greeting();
      expect(greet(Topic.past), he.sayGreetPlace('מרים', 'חיפה', f));
      expect(greet(Topic.interests), he.sayGreetHobby('מרים', 'גינון', f));
      expect(greet(Topic.free), he.sayGreetFavorite('מרים', 'הים', f));
      expect(greet(Topic.listening), he.sayOpenListening('מרים', f));
    });

    test('uses the occupation when there is no place', () {
      expect(
        _about(Topic.past, _resident(occupation: 'מורה')).greeting(),
        he.sayGreetWork('מרים', 'מורה', f),
      );
    });

    test('asks an open question when there is no detail', () {
      expect(
        _about(Topic.interests, _resident()).greeting(),
        he.sayOpenInterests('מרים', f),
      );
    });

    test('never mentions a topic to avoid', () {
      for (final avoid in ['הים', 'ים', 'לשחות בים']) {
        final resident = _resident(favorites: ['הים'], avoid: [avoid]);
        expect(
          _about(Topic.free, resident).greeting(),
          he.sayOpenFree('מרים', f),
          reason: avoid,
        );
      }
    });

    test('never mentions a detail that the output filter blocks', () {
      final resident = _resident(hobbies: ['השקעות', 'גינון']);
      expect(
        _about(Topic.interests, resident).greeting(),
        he.sayGreetHobby('מרים', 'גינון', f),
      );
    });
  });

  group('CONV-6: the answer', () {
    test('CONV-US-3: is about the sea', () {
      final replies = _about(Topic.past, _resident());
      expect(replies.answer('אהבתי את הים'), he.saySea1(f));
      expect(replies.answer('הים היה כחול'), he.saySea2(f));
    });

    test('is general and follows the topic when nothing matches', () {
      final replies = _about(Topic.past, _resident());
      expect(replies.answer('אני חושבת על אתמול'), he.sayPast1(f));
      expect(replies.answer('זה היה מזמן'), he.sayPast2(f));
    });

    test('water is not the sea, and bread is not warm weather', () {
      final replies = _about(Topic.past, _resident());
      expect(replies.answer('שתיתי מים'), he.sayPast1(f));
      expect(replies.answer('קניתי לחם'), he.sayFood1(f));
    });

    test('does not go into a topic to avoid', () {
      final replies = _about(Topic.free, _resident(avoid: ['הים']));
      expect(replies.answer('הים היה סוער'), he.sayFree1(f));
    });

    test('sadness comes before everything else', () {
      final replies = _about(Topic.free, _resident());
      expect(replies.answer('אני עצובה ומתגעגעת לים'), he.saySad1(f));
    });

    test('works in Arabic', () {
      final replies = _about(
        Topic.past,
        _resident(language: ResidentLanguage.arabic),
      );
      expect(replies.answer('أحببت البحر'), ar.saySea1(f));
      expect(replies.answer('شو اسمك؟'), ar.sayMyName(f));
      expect(replies.answer('هل أنت إنسان؟'), ar.sayProgram(f));
      expect(replies.answer('نعم'), ar.sayAfterYes(f));
    });
  });

  test('CONV-6: a greeting gets a greeting, not a general line', () {
    for (final topic in Topic.values) {
      final replies = _about(topic, _resident());
      for (final hello in ['היי', 'שלום', 'בוקר טוב']) {
        expect(replies.answer(hello), he.sayHello(f), reason: hello);
      }
      final arabic = _about(
        topic,
        _resident(language: ResidentLanguage.arabic),
      );
      for (final hello in ['مرحبا', 'أهلا', 'صباح الخير']) {
        expect(arabic.answer(hello), ar.sayHello(f), reason: hello);
      }
    }
  });

  test('CONV-US-2: the third time, the name is given just as warmly', () {
    final replies = _about(Topic.free, _resident());
    for (var time = 0; time < 3; time++) {
      expect(replies.answer('איך קוראים לך?'), he.sayMyName(f));
    }
  });

  test('CONV-11: says that it is a computer program', () {
    final replies = _about(Topic.free, _resident());
    expect(replies.answer('אתה בן אדם?'), contains('תוכנת מחשב'));
  });

  test('CONV-10: never answers questions about time or place', () {
    final replies = _about(Topic.free, _resident());
    expect(replies.answer('איזה יום היום?'), he.sayAskStaff(f));
    expect(replies.answer('איפה אני?'), he.sayAskStaff(f));
  });

  test('"What did you say?" repeats the last sentence', () {
    final replies = _about(Topic.past, _resident(place: 'חיפה'));
    final greeting = replies.greeting();
    expect(replies.answer('מה אמרת?'), greeting);
  });

  test('CONV-12: knows a farewell from a hello', () {
    final replies = _about(Topic.free, _resident());
    expect(replies.isFarewell('להתראות'), isTrue);
    expect(replies.isFarewell('לילה טוב'), isTrue);
    expect(replies.isFarewell('שלום'), isFalse);
    expect(replies.isFarewell('בוקר טוב'), isFalse);
  });
}
