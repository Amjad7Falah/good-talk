import 'dart:ui';

import '../../l10n/gen/app_localizations.dart';
import '../israel_time.dart';
import '../models.dart';
import '../safety/safety_check.dart';
import '../text_match.dart';
import 'words.dart';
import 'words_ar.dart';
import 'words_he.dart';

typedef _Reply = String Function(String form);

/// Chooses what the companion says, from sentences written in advance (PRD 1).
/// They are used when there is no AI model, or when it can't answer. The
/// greeting, the goodbye and the answers in [fixedAnswer] are always from here.
///
/// Only call [answer] for a sentence that passed the safety check.
class PreparedReplies {
  PreparedReplies({required this.resident, required this.topic})
    : _texts = lookupAppLocalizations(Locale(resident.language.code)),
      _words = wordsFor(resident.language),
      avoid = PhraseList([
        for (final item in resident.topicsToAvoid) ...[
          item,
          // "the sea" on the list also covers "sea".
          item.replaceFirst(RegExp('^(ה|ال)'), ''),
        ],
      ]);

  static ConversationWords wordsFor(ResidentLanguage language) =>
      switch (language) {
        ResidentLanguage.hebrew => hebrewWords,
        ResidentLanguage.arabic => arabicWords,
      };

  final Resident resident;
  final Topic topic;
  final AppLocalizations _texts;
  final ConversationWords _words;

  /// The topics that staff asked not to bring up.
  final PhraseList avoid;

  final _timesUsed = <Object, int>{};
  String _last = '';

  String get _form => resident.addressForm.name;
  String get _name => resident.nameToUse;

  /// The first sentence, with one detail from the profile if it may be
  /// mentioned (CONV-1 to CONV-3). Without [hello] it goes straight to the
  /// topic, because the home screen has just greeted the resident (HOME-15).
  String greeting({bool hello = true}) {
    String open() => switch (topic) {
      Topic.past =>
        hello ? _texts.sayOpenPast(_name, _form) : _texts.sayTopicPast(_form),
      Topic.interests =>
        hello
            ? _texts.sayOpenInterests(_name, _form)
            : _texts.sayTopicInterests(_form),
      Topic.listening =>
        hello
            ? _texts.sayOpenListening(_name, _form)
            : _texts.sayTopicListening(_form),
      Topic.free =>
        hello ? _texts.sayOpenFree(_name, _form) : _texts.sayTopicFree(_form),
    };
    final details = switch (topic) {
      Topic.past => [
        (resident.placeOfOrigin, _texts.sayGreetPlace, _texts.sayTopicPlace),
        (resident.occupation, _texts.sayGreetWork, _texts.sayTopicWork),
      ],
      Topic.interests => [
        for (final hobby in resident.hobbies)
          (hobby, _texts.sayGreetHobby, _texts.sayTopicHobby),
      ],
      Topic.listening =>
        <
          (
            String,
            String Function(String, String, String),
            String Function(String, String),
          )
        >[],
      Topic.free => [
        for (final favorite in resident.favoriteTopics)
          (favorite, _texts.sayGreetFavorite, _texts.sayTopicFavorite),
      ],
    };
    for (final (detail, withHello, withoutHello) in details) {
      if (_mayMention(detail)) {
        return _last = hello
            ? withHello(_name, detail, _form)
            : withoutHello(detail, _form);
      }
    }
    return _last = open();
  }

  /// What the companion says when the home screen opens (HOME-13). Always the
  /// same words at the same time of day, so the AI server can use its sound
  /// again.
  String welcome(DayPart dayPart) =>
      _last = _texts.sayGreetHome(greetingFor(_texts, dayPart, _name), _form);

  static String greetingFor(
    AppLocalizations texts,
    DayPart dayPart,
    String name,
  ) => switch (dayPart) {
    DayPart.morning => texts.greetingMorning(name),
    DayPart.afternoon => texts.greetingAfternoon(name),
    DayPart.evening => texts.greetingEvening(name),
    DayPart.night => texts.greetingNight(name),
  };

  String chooseTopic() => _last = _texts.sayChooseTopic(_form);
  String afterNo() => _last = _texts.sayAfterNo(_form);

  /// The topic that the sentence asks for, or null when it names none, several,
  /// or one that the resident doesn't want (HOME-14).
  Topic? topicIn(String sentence) {
    final words = _words.topics.entries;
    final alone = words.where((words) => words.value.alone.isWhole(sentence));
    if (alone.isNotEmpty) return alone.first.key;
    if (_words.refusal.isIn(sentence)) return null;
    final found = words.where((words) => words.value.anywhere.isIn(sentence));
    return found.length == 1 ? found.single.key : null;
  }

  bool isRefusal(String sentence) => _words.no.isWhole(sentence);

  /// An answer such as "yes", "hello" or "fine, thank you", after which there
  /// is still nothing to talk about.
  bool isSmallTalk(String sentence) {
    if (_words.yes.isWhole(sentence)) return true;
    if (wordsOf(sentence).length > 4 ||
        _words.subjects[Subject.sad]!.isIn(sentence)) {
      return false;
    }
    return _words.hello.isIn(sentence) ||
        _words.thanks.isIn(sentence) ||
        _words.howAreYou.isIn(sentence) ||
        (_words.subjects[Subject.happy]!.isIn(sentence) &&
            !_words.refusal.isIn(sentence) &&
            !_negative.isIn(sentence));
  }

  /// "Not good" has the word "good" in it.
  static final _negative = PhraseList([
    '=לא',
    '=מش',
    '=مش',
    '=ليس',
    '=ليست',
    '=لست',
    '=لا',
    '=ما',
    '=مو',
  ]);

  bool _mayMention(String detail) {
    if (detail.trim().isEmpty || !isSafeToSay(detail)) return false;
    return !resident.topicsToAvoid.any((item) => shareAWord(item, detail));
  }

  bool isFarewell(String sentence) => _words.farewell.isIn(sentence);

  /// What the companion may know about the resident's life, for an AI model.
  List<String> get details => [
    if (_mayMention(resident.placeOfOrigin))
      'Comes from: ${resident.placeOfOrigin}',
    if (_mayMention(resident.occupation)) 'Worked as: ${resident.occupation}',
    for (final hobby in resident.hobbies)
      if (_mayMention(hobby)) 'Likes: $hobby',
    for (final favorite in resident.favoriteTopics)
      if (_mayMention(favorite)) 'Likes to talk about: $favorite',
  ];

  /// Keeps a reply that came from elsewhere, for "What did you say?".
  String remember(String reply) => _last = reply;

  /// The answer to questions that are always answered in the same way, or null.
  String? fixedAnswer(String sentence) {
    if (_words.sayAgain.isIn(sentence)) return _last;
    final reply = _fixed(sentence);
    return reply == null ? null : _last = reply(_form);
  }

  _Reply? _fixed(String sentence) {
    if (_words.areYouAPerson.isIn(sentence)) return _texts.sayProgram;
    if (_words.yourName.isIn(sentence)) return _texts.sayMyName;
    // Never an answer that could correct the resident (CONV-10).
    if (_words.timeOrPlace.isIn(sentence)) return _texts.sayAskStaff;
    return null;
  }

  /// Chooses a reply by the words in the sentence and then by topic (CONV-6).
  String answer(String sentence) =>
      fixedAnswer(sentence) ?? (_last = _choose(sentence)(_form));

  _Reply _choose(String sentence) {
    if (_words.howAreYou.isIn(sentence)) return _texts.sayIAmWell;
    if (_words.yes.isWhole(sentence)) return _texts.sayAfterYes;
    if (_words.no.isWhole(sentence)) return _texts.sayAfterNo;
    // "Good morning" is a greeting, though "good" alone means something nice.
    if (wordsOf(sentence).length <= 3 && _words.hello.isIn(sentence)) {
      return _texts.sayHello;
    }
    if (!avoid.isIn(sentence)) {
      for (final subject in Subject.values) {
        if (!_words.subjects[subject]!.isIn(sentence)) continue;
        final reply = _next(subject, _forSubject(_texts, subject));
        if (!avoid.isIn(reply(_form))) return reply;
      }
    }
    if (_words.thanks.isIn(sentence)) return _texts.sayWelcome;
    if (_words.hello.isIn(sentence)) return _texts.sayHello;
    return _next(topic, _forTopic(_texts, topic));
  }

  /// Takes turns between the replies, so the same one doesn't come twice in a
  /// row.
  _Reply _next(Object kind, List<_Reply> replies) {
    final times = _timesUsed[kind] ?? 0;
    _timesUsed[kind] = times + 1;
    return replies[times % replies.length];
  }

  String unclear() => _texts.sayUnclear(_form);
  String yesOrNo() => _texts.sayYesOrNo(_form);
  String stillHere(int time) =>
      time == 1 ? _texts.sayStillHere1(_form) : _texts.sayStillHere2(_form);
  String imBack() => _last = _texts.sayImBack(_form);
  String goodbye() => _texts.sayGoodbye(_name, _form);
  String needRest() => _texts.sayNeedRest(_form);
  String referral() => _last = _texts.sayReferral(_form);
  String callingCaregiver() => _texts.sayCallingCaregiver(_form);

  static List<_Reply> _forSubject(AppLocalizations t, Subject subject) =>
      switch (subject) {
        Subject.sad => [t.saySad1, t.saySad2],
        Subject.family => [t.sayFamily1, t.sayFamily2],
        Subject.childhood => [t.sayChildhood1, t.sayChildhood2],
        Subject.sea => [t.saySea1, t.saySea2],
        Subject.garden => [t.sayGarden1, t.sayGarden2],
        Subject.food => [t.sayFood1, t.sayFood2],
        Subject.music => [t.sayMusic1, t.sayMusic2],
        Subject.pastime => [t.sayPastime1, t.sayPastime2],
        Subject.work => [t.sayWork1, t.sayWork2],
        Subject.home => [t.sayHome1, t.sayHome2],
        Subject.weather => [t.sayWeather1, t.sayWeather2],
        Subject.happy => [t.sayHappy1, t.sayHappy2],
      };

  static List<_Reply> _forTopic(AppLocalizations t, Topic topic) =>
      switch (topic) {
        Topic.past => [t.sayPast1, t.sayPast2, t.sayPast3],
        Topic.interests => [t.sayInterests1, t.sayInterests2, t.sayInterests3],
        Topic.listening => [t.sayListening1, t.sayListening2, t.sayListening3],
        Topic.free => [t.sayFree1, t.sayFree2, t.sayFree3],
      };

  /// Everything the companion can say in one language and form of address, for
  /// the tests that check every sentence.
  static List<String> all(
    AppLocalizations t,
    AddressForm form, {
    String name = 'מרים',
    String detail = 'חיפה',
  }) {
    final f = form.name;
    return [
      for (final dayPart in DayPart.values)
        t.sayGreetHome(greetingFor(t, dayPart, name), f),
      for (final next in [
        t.sayTopicPlace,
        t.sayTopicWork,
        t.sayTopicHobby,
        t.sayTopicFavorite,
      ])
        next(detail, f),
      for (final greet in [
        t.sayGreetPlace,
        t.sayGreetWork,
        t.sayGreetHobby,
        t.sayGreetFavorite,
      ])
        greet(name, detail, f),
      for (final open in [
        t.sayOpenPast,
        t.sayOpenInterests,
        t.sayOpenListening,
        t.sayOpenFree,
        t.sayGoodbye,
      ])
        open(name, f),
      for (final reply in [
        for (final subject in Subject.values) ..._forSubject(t, subject),
        for (final topic in Topic.values) ..._forTopic(t, topic),
        t.sayChooseTopic,
        t.sayTopicPast,
        t.sayTopicInterests,
        t.sayTopicListening,
        t.sayTopicFree,
        t.sayProgram,
        t.sayMyName,
        t.sayIAmWell,
        t.sayHello,
        t.sayAskStaff,
        t.sayWelcome,
        t.sayAfterYes,
        t.sayAfterNo,
        t.sayUnclear,
        t.sayYesOrNo,
        t.sayStillHere1,
        t.sayStillHere2,
        t.sayImBack,
        t.sayNeedRest,
        t.sayReferral,
        t.sayCallingCaregiver,
      ])
        reply(f),
    ];
  }
}
