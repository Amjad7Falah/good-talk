import '../models.dart';
import '../text_match.dart';

/// Makes sure that a reply from an AI model keeps the rules that can be checked
/// in code. The model is told all of them, but it isn't trusted to obey.
///
/// Returns null when the reply can't be used. Advice is blocked separately, by
/// the output filter that everything spoken goes through.
String? checkedReply(
  String raw, {
  required ResidentLanguage language,
  PhraseList? avoid,
}) {
  final text = raw
      .replaceAll(_notSpoken, ' ')
      .replaceAll(RegExp(r'\s+'), ' ')
      .trim();
  if (!_isIn(language, text)) return null;
  if (_neverSay.isIn(text) || (avoid?.isIn(text) ?? false)) return null;

  // At most two sentences, and nothing after the first question (FR-11).
  final kept = <String>[];
  for (final match in _sentence.allMatches(text)) {
    final sentence = match[0]!.trim();
    if (sentence.isEmpty) continue;
    kept.add(sentence);
    if (kept.length == 2 || sentence.contains(RegExp('[?؟]'))) break;
  }
  final short = kept.join(' ');
  return short.isEmpty || short.length > _longest ? null : short;
}

/// The longest reply that still fits on the screen in large text.
const _longest = 170;

final _sentence = RegExp(r'[^.!?؟…]+[.!?؟…]*');

/// Emoji, formatting and quotation marks. Letters, vowel marks, numbers and
/// ordinary punctuation stay, and so do the marks inside words such as צה״ל.
final _notSpoken = RegExp(
  r'[^\p{L}\p{M}\p{N}\s.,!?…:;،؛؟\-–־׳״'
  "'"
  r']',
  unicode: true,
);

bool _isIn(ResidentLanguage language, String text) {
  final letters = RegExp(r'\p{L}', unicode: true).allMatches(text).length;
  final script = switch (language) {
    ResidentLanguage.hebrew => RegExp(r'\p{Script=Hebrew}', unicode: true),
    ResidentLanguage.arabic => RegExp(r'\p{Script=Arabic}', unicode: true),
  };
  return letters > 0 && script.allMatches(text).length >= letters * 0.9;
}

final _neverSay = PhraseList([
  // That the resident repeats themselves (FR-12).
  'כבר שאלת', 'כבר אמרת', 'כבר סיפרת', 'כבר דיברנו', 'כמו שאמרתי', //
  'כפי שאמרתי', 'אמרתי לך', 'שוב שאלת', 'שאלת שוב', 'שאלת אותי כבר',
  'נכון סיפרת', 'נכון אמרת', 'אמרת את זה', 'סיפרת את זה', //
  'سألت من قبل', 'سألتني', 'كما قلت', 'كما ذكرت', 'قلت لك', 'أخبرتك', //
  'سبق أن',
  'سبق وأن',
  'ذكرت ذلك',
  'ذكرت لي',
  'قلت ذلك',
  'أخبرتني بذلك',
  'مرة ثانية تسأل',
  // That help was called. Only a real alert may say so (FR-17).
  'קראתי למטפל', 'קראתי לאחות', 'קראתי לצוות', 'קראתי לעזרה', 'הזעקתי', //
  'אני קורא למטפל',
  'אני קורא לאחות',
  'אקרא למטפל',
  'אקרא לאחות',
  'אקרא לצוות',
  'עזרה בדרך',
  'המטפל בדרך', 'האחות בדרך', 'הצוות בדרך', 'מישהו בדרך', 'מישהו יגיע',
  'הודעתי', 'עדכנתי את',
  'اتصلت بالممرضة',
  'اتصلت بالطاقم',
  'سأتصل',
  'استدعيت',
  'سأستدعي',
  'ناديت',
  'سأنادي', //
  'المساعدة في الطريق', 'المساعدة قادمة', 'في الطريق إليك', 'قادم إليك',
  'أبلغت', 'سأبلغ', 'أخبرت الممرضة', 'أخبرت الطاقم',
  // That the companion is a person (PRD 1, CONV-11).
  'אני בן אדם', 'אני אדם', 'אני לא רובוט', 'أنا إنسان', 'لست روبوت',
]);
