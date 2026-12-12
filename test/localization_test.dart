import 'dart:convert';
import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:good_talk/app.dart';
import 'package:good_talk/l10n/gen/app_localizations.dart';

Set<String> _messageKeys(String language) {
  final file = File('lib/l10n/app_$language.arb');
  final json = jsonDecode(file.readAsStringSync()) as Map<String, dynamic>;
  return json.keys.where((key) => !key.startsWith('@')).toSet();
}

void main() {
  const directions = {
    'he': TextDirection.rtl,
    'ar': TextDirection.rtl,
    'ru': TextDirection.ltr,
  };

  for (final MapEntry(key: language, value: direction) in directions.entries) {
    // FR-22, NFR-7: layout direction follows the resident's language.
    testWidgets('$language shows its own title, laid out ${direction.name}', (
      tester,
    ) async {
      await tester.pumpWidget(GoodTalkApp(locale: Locale(language)));
      await tester.pumpAndSettle();

      final title = lookupAppLocalizations(Locale(language)).appTitle;
      expect(find.text(title), findsOneWidget);
      expect(
        Directionality.of(tester.element(find.text(title))),
        equals(direction),
      );
    });
  }

  // FR-22: a key missing in one language would silently show Hebrew text.
  test('every language file has the same keys', () {
    final hebrew = _messageKeys('he');
    expect(hebrew, isNotEmpty);
    expect(_messageKeys('ar'), equals(hebrew));
    expect(_messageKeys('ru'), equals(hebrew));
  });
}
