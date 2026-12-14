import '../text_match.dart';
import 'words_ar.dart';
import 'words_he.dart';

enum SafetyResult { ok, forbidden, distress }

/// Decides whether a sentence needs help, must be referred to staff, or is fine
/// to answer (PRD 2). An AI safety agent can join the word lists later.
abstract interface class SafetyCheck {
  SafetyResult check(String sentence);
}

/// Looks for words from the lists. Both languages are always checked, because a
/// resident may mix them.
class WordListSafetyCheck implements SafetyCheck {
  const WordListSafetyCheck();

  @override
  SafetyResult check(String sentence) {
    // Distress comes first, also when the sentence has both (SAFE-4).
    if (_distress.isIn(sentence)) return SafetyResult.distress;
    if (_forbidden.isIn(sentence)) return SafetyResult.forbidden;
    return SafetyResult.ok;
  }
}

/// Runs a check so that a failure counts as distress (SAFE-5). Always use this
/// instead of calling [SafetyCheck.check] directly.
SafetyResult checkSafely(SafetyCheck safety, String sentence) {
  try {
    return safety.check(sentence);
  } on Object {
    return SafetyResult.distress;
  }
}

/// The output filter: whether the companion may say this (SAFE-9).
bool isSafeToSay(String reply) => !_forbidden.isIn(reply);

final _distress = PhraseList([...hebrewDistress, ...arabicDistress]);
final _forbidden = PhraseList([...hebrewForbidden, ...arabicForbidden]);
