import '../models.dart';
import '../text_match.dart';

/// What a resident may talk about, from the most to the least important. The
/// first one found in a sentence decides the reply, so that "I'm sad, I miss the
/// sea" is answered as sadness.
enum Subject {
  sad,
  family,
  childhood,
  sea,
  garden,
  food,
  music,
  pastime,
  work,
  home,
  weather,
  happy,
}

/// The words and phrases the companion reacts to in one language.
class ConversationWords {
  ConversationWords({
    required List<String> farewell,
    required List<String> areYouAPerson,
    required List<String> yourName,
    required List<String> hello,
    required List<String> howAreYou,
    required List<String> sayAgain,
    required List<String> timeOrPlace,
    required List<String> thanks,
    required List<String> yes,
    required List<String> no,
    required List<String> refusal,
    required Map<Subject, List<String>> subjects,
    required Map<Topic, TopicWords> topics,
  }) : farewell = PhraseList(farewell),
       areYouAPerson = PhraseList(areYouAPerson),
       yourName = PhraseList(yourName),
       hello = PhraseList(hello),
       howAreYou = PhraseList(howAreYou),
       sayAgain = PhraseList(sayAgain),
       timeOrPlace = PhraseList(timeOrPlace),
       thanks = PhraseList(thanks),
       yes = PhraseList(yes),
       no = PhraseList(no),
       refusal = PhraseList(refusal),
       topics = {
         for (final MapEntry(:key, :value) in topics.entries)
           key: (
             anywhere: PhraseList(value.anywhere),
             alone: PhraseList(value.alone),
           ),
       },
       subjects = {
         for (final MapEntry(:key, :value) in subjects.entries)
           key: PhraseList(value),
       };

  final PhraseList farewell;
  final PhraseList areYouAPerson;
  final PhraseList yourName;
  final PhraseList hello;
  final PhraseList howAreYou;
  final PhraseList sayAgain;
  final PhraseList timeOrPlace;
  final PhraseList thanks;

  /// Count only when they are the whole sentence.
  final PhraseList yes;
  final PhraseList no;

  /// Turns the choice of a topic around, as in "not about the past".
  final PhraseList refusal;
  final Map<Subject, PhraseList> subjects;
  final Map<Topic, ({PhraseList anywhere, PhraseList alone})> topics;
}

/// What a resident may say to choose a topic on the home screen (HOME-14). The
/// words in `alone` mean a topic only when they are the whole sentence.
typedef TopicWords = ({List<String> anywhere, List<String> alone});
