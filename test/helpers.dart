import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:good_talk/app.dart';
import 'package:good_talk/core/alert_service.dart';
import 'package:good_talk/core/app_store.dart';
import 'package:good_talk/core/conversation/reply_source.dart';
import 'package:good_talk/core/demo_accounts.dart';
import 'package:good_talk/core/models.dart';
import 'package:good_talk/core/speech.dart';
import 'package:good_talk/core/speech_in.dart';
import 'package:good_talk/core/staff_auth.dart';
import 'package:good_talk/core/staff_directory.dart';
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

/// What the companion says when Miriam's home screen opens.
String miriamsWelcome([String? greeting]) =>
    he.sayGreetHome(greeting ?? he.greetingMorning('מרים'), 'feminine');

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
  final spoken = <(String, ResidentLanguage)>[];

  /// While this is set, speaking takes until it completes.
  Completer<void>? waiting;

  @override
  final ValueNotifier<bool> sounding = ValueNotifier(false);

  @override
  Future<void> speak(
    String text, {
    required ResidentLanguage language,
    bool urgent = false,
  }) async {
    spoken.add((text, language));
    await waiting?.future;
  }

  @override
  Future<void> stop() async {}
}

/// Hears what the test says with [hear]. Until then, listening waits.
class ScriptedListening implements SpeechIn {
  bool available = true;
  int timesListened = 0;
  Completer<Hearing>? _waiting;

  bool get isListening => _waiting != null;

  void hear(String sentence) => end(Hearing(HearingResult.sentence, sentence));

  void end(Hearing hearing) {
    final waiting = _waiting;
    _waiting = null;
    waiting!.complete(hearing);
  }

  @override
  Future<bool> prepare() async => available;

  @override
  Future<Hearing> listen({
    required ResidentLanguage language,
    required Duration patience,
  }) {
    timesListened++;
    // Two screens must never listen at the same time.
    expect(isListening, isFalse, reason: 'already listening');
    return (_waiting = Completer()).future;
  }

  @override
  Future<void> stop() async {
    if (isListening) end(const Hearing(HearingResult.silence));
  }
}

/// The whole app with made-up data and a clock the test controls.
class TestApp {
  TestApp({this.replySource});

  final ReplySource? replySource;
  final storage = MemoryStorage();
  final speech = RecordedSpeech();
  final listening = ScriptedListening();
  DateTime now = morning;
  late final store = AppStore(storage, clock: () => now);
  late final alerts = AlertService(storage, clock: () => now);
  late final staff = StaffDirectory(storage);
  late final auth = AuthService(staff);

  Future<void> start(
    WidgetTester tester, {
    Size size = const Size(800, 1280),
    Locale locale = const Locale('he'),
    bool animations = false,
  }) async {
    // The companion never stops moving, so pumpAndSettle would wait forever.
    tester.platformDispatcher.accessibilityFeaturesTestValue =
        FakeAccessibilityFeatures(disableAnimations: !animations);
    addTearDown(tester.platformDispatcher.clearAccessibilityFeaturesTestValue);
    tester.view.physicalSize = size;
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    await store.load();
    await alerts.load();
    await staff.load();
    addTearDown(alerts.dispose);
    await tester.pumpWidget(
      GoodTalkApp(
        store: store,
        alerts: alerts,
        speechOut: speech,
        speechIn: listening,
        auth: auth,
        staff: staff,
        replySource: replySource,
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

  /// Signs in from the start screen with a fictional demo account.
  Future<void> signIn(
    StaffAccount account, {
    String password = DemoStaffAccounts.password,
  }) async {
    await tapText(he.staffSignIn);
    await enterSignIn(account.email, password);
  }

  /// Fills in the sign-in screen that is showing, and taps "Sign in".
  Future<void> enterSignIn(String email, String password) async {
    await enterText(find.widgetWithText(TextFormField, he.email), email);
    await enterText(find.widgetWithText(TextFormField, he.password), password);
    await tap(find.widgetWithText(FilledButton, he.signIn));
    await pumpAndSettle();
  }

  Future<void> openResident(String fullName) async {
    await tapText(he.startResident);
    await tapText(fullName);
  }

  /// Says a sentence to the companion and waits for what happens.
  Future<void> say(TestApp app, String sentence) async {
    app.listening.hear(sentence);
    await pump(const Duration(seconds: 1));
    await pumpAndSettle();
  }

  /// Taps "Call a caregiver" and waits for S-3.
  Future<void> callCaregiver(AppLocalizations texts) async {
    await tap(find.text(texts.callCaregiver));
    await pump(const Duration(seconds: 1));
    await pumpAndSettle();
  }
}
