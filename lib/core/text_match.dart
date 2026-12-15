/// Finds words and phrases in a spoken sentence (SAFE-10).
///
/// Whole words are compared, with or without a common Hebrew or Arabic prefix,
/// so حبوب (pills) is found in الحبوب but not in محبوب (beloved).
library;

/// Letters that Hebrew and Arabic attach to the start of a word.
const _prefixes = [
  // Hebrew: and, the, in, to, from, that, as, when.
  'ו', 'ה', 'ב', 'ל', 'מ', 'ש', 'כ', 'כש', 'לכש', 'מה', 'שה', 'כשה', //
  'וה', 'וב', 'ול', 'ומ', 'וש', 'וכ', 'וכש', 'שב', 'של', 'שמ', 'מש', 'בה',
  // Arabic: the, and, so, in, to, as, on.
  'ال', 'و', 'ف', 'ب', 'ل', 'ك', 'ع', 'وال', 'فال', 'بال', 'لل', 'كال', //
  'عال', 'وب', 'ول', 'وبال', 'ولل', 'هال',
];

final _marks = RegExp('[֑-ֽֿ-ׇؐ-ًؚ-ٰٟـء]');
final _insideWord = RegExp('["\'׳״]');
final _notWord = RegExp(r'[^\p{L}\p{N}]+', unicode: true);
final _alef = RegExp('[أإآٱ]');
final _yeh = RegExp('[ىئ]');

/// Splits a sentence into words that can be compared. Vowel marks and
/// punctuation are dropped, and Arabic letters that people and speech
/// recognition write in several ways become one.
List<String> wordsOf(String text) => text
    .toLowerCase()
    .replaceAll(_marks, '')
    .replaceAll(_insideWord, '')
    .replaceAll(_alef, 'ا')
    .replaceAll(_yeh, 'ي')
    .replaceAll('ؤ', 'و')
    .replaceAll('ة', 'ه')
    .split(_notWord)
    .where((word) => word.isNotEmpty)
    .toList();

/// A list of words and phrases to look for. An entry that starts with `=` is
/// found only without a prefix, for short words that look like others: ים (sea)
/// must not be found in מים (water). An entry with ` + ` needs all its parts,
/// anywhere in the sentence and in any order.
class PhraseList {
  PhraseList(Iterable<String> entries)
    : _phrases = [
        for (final entry in entries)
          if (!entry.contains('+'))
            if (wordsOf(entry) case final words when words.isNotEmpty)
              (words: words, exact: entry.startsWith('=')),
      ],
      _together = [
        for (final entry in entries)
          if (entry.contains('+'))
            [
              for (final part in entry.split('+')) PhraseList([part]),
            ],
      ];

  final List<({List<String> words, bool exact})> _phrases;
  final List<List<PhraseList>> _together;

  bool isIn(String sentence) => _isIn(_Words(sentence));

  // The sentence is split once and shared by every entry and part, so a long
  // sentence stays fast however many entries the list has.
  bool _isIn(_Words sentence) =>
      _hasPhrase(sentence) ||
      _together.any((parts) => parts.every((part) => part._isIn(sentence)));

  bool _hasPhrase(_Words sentence) {
    final words = sentence.words;
    final forms = sentence.forms;
    return _phrases.any((phrase) {
      for (
        var start = 0;
        start + phrase.words.length <= words.length;
        start++
      ) {
        var same = true;
        for (var i = 0; same && i < phrase.words.length; i++) {
          same = phrase.exact
              ? words[start + i] == phrase.words[i]
              : forms[start + i].contains(phrase.words[i]);
        }
        if (same) return true;
      }
      return false;
    });
  }

  /// Whether the sentence is one of the phrases and nothing more.
  bool isWhole(String sentence) {
    final words = wordsOf(sentence).join(' ');
    return _phrases.any((phrase) => phrase.words.join(' ') == words);
  }
}

/// A sentence split into words, with the forms of each word without prefixes.
class _Words {
  _Words(String sentence) : words = wordsOf(sentence) {
    forms = [for (final word in words) _formsOf(word)];
  }

  final List<String> words;
  late final List<Set<String>> forms;
}

/// Whether two texts have a word in common, with or without prefixes.
bool shareAWord(String a, String b) {
  final words = {for (final word in wordsOf(a)) ..._formsOf(word)};
  return wordsOf(b).any((word) => _formsOf(word).any(words.contains));
}

/// The word itself, and what is left of it without each possible prefix.
Set<String> _formsOf(String word) => {
  word,
  for (final prefix in _prefixes)
    if (word.length >= prefix.length + 2 && word.startsWith(prefix))
      word.substring(prefix.length),
};
