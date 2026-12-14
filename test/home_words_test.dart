import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:good_talk/core/theme.dart';
import 'package:good_talk/resident/fitting_text.dart';

import 'helpers.dart';

void main() {
  const f = 'feminine';

  // With the app's own font: the letters of the test font are much wider.
  setUpAll(() async {
    final font = FontLoader(appFont)
      ..addFont(rootBundle.load('assets/fonts/Rubik.ttf'));
    await font.load();
  });

  // NFR-7: everything said on the home screen fits in large text.
  for (final size in const [
    Size(810, 1080),
    Size(1080, 810),
    Size(800, 1280),
    Size(1280, 800),
    Size(1366, 1024),
  ]) {
    for (final (name, texts) in [('מרים לוי', he), ('سميرة خوري', ar)]) {
      testWidgets('NFR-7: the words fit ${size.width}x${size.height} $name', (
        tester,
      ) async {
        await TestApp().start(tester, size: size);
        await tester.openResident(name);
        final space = tester.getSize(find.byType(FittingText));
        final style = tester
            .widget<Text>(
              find.descendant(
                of: find.byType(FittingText),
                matching: find.byType(Text),
              ),
            )
            .style!;
        for (final words in [
          texts.sayGreetHome(texts.greetingAfternoon('מרים'), f),
          texts.sayChooseTopic(f),
          texts.sayUnclear(f),
          texts.sayAfterNo(f),
          texts.sayReferral(f),
          texts.sayAskStaff(f),
          texts.sayProgram(f),
          texts.sayMyName(f),
          texts.sayCallingCaregiver(f),
        ]) {
          final painter = TextPainter(
            text: TextSpan(
              text: words,
              style: style.copyWith(fontSize: 31, fontFamily: appFont),
            ),
            textDirection: TextDirection.rtl,
          )..layout(maxWidth: space.width);
          expect(painter.height, lessThanOrEqualTo(space.height));
        }
      });
    }
  }
}
