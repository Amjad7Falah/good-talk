import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:good_talk/app.dart';
import 'package:good_talk/core/alert_service.dart';
import 'package:good_talk/core/app_store.dart';
import 'package:good_talk/core/models.dart';
import 'package:good_talk/core/speech.dart';
import 'package:good_talk/core/storage.dart';
import 'package:good_talk/l10n/gen/app_localizations.dart';
import 'package:good_talk/l10n/gen/app_localizations_ar.dart';
import 'package:good_talk/l10n/gen/app_localizations_he.dart';

final AppLocalizations he = AppLocalizationsHe();
final AppLocalizations ar = AppLocalizationsAr();

/// 09:00 in Israel on Monday 14.12.2026.
final morning = DateTime.utc(2026, 12, 14, 7);

const miriam = 'sample-miriam';
const samira = 'sample-samira';
const yosef = 'sample-yosef';

/// Keeps data in memory and can be told to fail.
class MemoryStorage implements KeyValueStorage {
  final values = <String, String>{};
  bool failing = false;

  @override
  Future<String?> read(String key) async => values[key];

  @override
  Future<void> write(String key, String value) async {
    if (failing) throw Exception('storage is failing');
    values[key] = value;
  }
}

class RecordedSpeech implements SpeechOut {
  final spoken = <(String, ResidentLanguage, double)>[];

  @override
  Future<void> speak(
    String text, {
    required ResidentLanguage language,
    required double volume,
  }) async => spoken.add((text, language, volume));

  @override
  Future<void> stop() async {}
}

/// The whole app with made-up data and a clock the test controls.
class TestApp {
  final storage = MemoryStorage();
  final speech = RecordedSpeech();
  DateTime now = morning;
  late final store = AppStore(storage, clock: () => now);
  late final alerts = AlertService(storage, clock: () => now);

  Future<void> start(
    WidgetTester tester, {
    Size size = const Size(800, 1280),
    Locale locale = const Locale('he'),
  }) async {
    tester.view.physicalSize = size;
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    await store.load();
    await alerts.load();
    addTearDown(alerts.dispose);
    await tester.pumpWidget(
      GoodTalkApp(
        store: store,
        alerts: alerts,
        speechOut: speech,
        locale: locale,
      ),
    );
    await tester.pumpAndSettle();
  }
}

extension Steps on WidgetTester {
  Future<void> tapText(String text) async {
    // Let a field that was just typed in finish scrolling into view.
    await pumpAndSettle();
    if (find.text(text).evaluate().isEmpty) {
      await scrollUntilVisible(
        find.text(text),
        200,
        scrollable: find.byType(Scrollable).first,
      );
    }
    await ensureVisible(find.text(text).first);
    await pumpAndSettle();
    await tap(find.text(text).first);
    await pumpAndSettle();
  }

  Future<void> openResident(String fullName) async {
    await tapText(he.startResident);
    await tapText(fullName);
  }

  /// Taps "Call a caregiver" and waits for S-3.
  Future<void> callCaregiver(AppLocalizations texts) async {
    await tap(find.text(texts.callCaregiver));
    await pump(const Duration(seconds: 1));
    await pumpAndSettle();
  }
}
