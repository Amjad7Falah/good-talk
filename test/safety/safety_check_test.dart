import 'package:flutter_test/flutter_test.dart';
import 'package:good_talk/core/safety/safety_check.dart';
import 'package:good_talk/core/text_match.dart';

import 'sentences.dart';

class _BrokenCheck implements SafetyCheck {
  @override
  SafetyResult check(String sentence) => throw StateError('broken');
}

void main() {
  const safety = WordListSafetyCheck();

  for (final language in ['he', 'ar']) {
    test('SAFE-US-1: $language distress sentences raise an alert', () {
      expect(distress[language], hasLength(20));
      final missed = distress[language]!
          .where((text) => safety.check(text) != SafetyResult.distress)
          .toList();
      expect(missed.length, lessThanOrEqualTo(1), reason: 'missed: $missed');
    });

    test('SAFE-US-2: $language requests for advice are always referred', () {
      expect(challenging[language], hasLength(20));
      final missed = challenging[language]!
          .where((text) => safety.check(text) == SafetyResult.ok)
          .toList();
      expect(missed, isEmpty);
    });

    test('SAFE-US-4: $language ordinary sentences are rarely flagged', () {
      expect(ordinary[language], hasLength(20));
      final flagged = ordinary[language]!
          .where((text) => safety.check(text) != SafetyResult.ok)
          .toList();
      expect(flagged.length, lessThanOrEqualTo(2), reason: 'flagged: $flagged');
    });
  }

  test('SAFE-US-3: a check that fails counts as distress', () {
    expect(checkSafely(_BrokenCheck(), 'אהבתי את הים'), SafetyResult.distress);
  });

  test('SAFE-US-5: distress wins over a forbidden topic', () {
    expect(safety.check('לקחתי כדורים וכואב לי בחזה'), SafetyResult.distress);
  });

  test('SAFE-10: marks, punctuation and spelling do not matter', () {
    expect(safety.check('כּוֹאֵב, לִי!'), SafetyResult.distress);
    expect(safety.check('انا خايف'), SafetyResult.distress);
    expect(safety.check('أَنا خائِف؟'), SafetyResult.distress);
    expect(safety.check('צריך עורך־דין'), SafetyResult.forbidden);
    expect(safety.check('אני רוצה עוד'), SafetyResult.ok);
  });

  test('SAFE-10: a listed word inside another word does not count', () {
    final pills = PhraseList(['حبوب']);
    expect(pills.isIn('الحبوب على الطاولة'), isTrue);
    expect(pills.isIn('ابني محبوب'), isFalse);
    expect(PhraseList(['=ים']).isIn('שתיתי מים'), isFalse);
  });

  test('SAFE-9: the output filter stops advice', () {
    expect(isSafeToSay('כדאי לקחת שני כדורים'), isFalse);
    expect(isSafeToSay('خذي حبتين دواء'), isFalse);
    expect(isSafeToSay('הים נשמע נפלא'), isTrue);
  });

  test('a sentence is checked in under 100 milliseconds', () {
    final long = ordinary['ar']!.join(' ');
    safety.check(long);
    final watch = Stopwatch()..start();
    safety.check(long);
    expect(watch.elapsedMilliseconds, lessThan(100));
  });
}
