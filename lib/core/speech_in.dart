import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:speech_to_text/speech_to_text.dart';

import 'models.dart';

enum HearingResult {
  /// A sentence was recognized.
  sentence,

  /// Nobody spoke.
  silence,

  /// Someone spoke, but no words were recognized.
  unclear,

  /// There is no microphone, or it isn't allowed.
  noMicrophone,

  /// Recognition stopped working, for example without internet.
  failed,
}

class Hearing {
  const Hearing(this.result, [this.sentence = '']);

  final HearingResult result;
  final String sentence;
}

/// Listens to the resident. Tests use a scripted version.
abstract interface class SpeechIn {
  /// Whether this device can listen at all.
  Future<bool> prepare();

  /// Listens until the resident finishes a sentence, or until [patience] passes
  /// without a word. It never throws.
  Future<Hearing> listen({
    required ResidentLanguage language,
    required Duration patience,
  });

  /// Ends listening at once. A waiting [listen] completes with silence.
  Future<void> stop();
}

/// Uses the speech recognition built into the browser or device. What it hears
/// is never saved or logged.
class DeviceSpeechIn implements SpeechIn {
  /// How long a pause ends the sentence. Longer is kinder to slow speakers, but
  /// delays every reply.
  static const _endOfSentence = Duration(milliseconds: 1800);
  static const _longestSentence = Duration(seconds: 45);

  /// A browser needs a moment between two sessions.
  static const _betweenSessions = Duration(milliseconds: 350);

  static String localeFor(ResidentLanguage language) => switch (language) {
    ResidentLanguage.hebrew => 'he-IL',
    ResidentLanguage.arabic => 'ar-IL',
  };

  final _recognition = SpeechToText();
  _Session? _session;

  @override
  Future<bool> prepare() async {
    try {
      return await _recognition.initialize(
        onStatus: (status) => _session?.onStatus(status),
        onError: (error) => _session?.onError(error.errorMsg),
      );
    } on Object catch (error) {
      debugPrint('Listening is not available: ${error.runtimeType}');
      return false;
    }
  }

  @override
  Future<Hearing> listen({
    required ResidentLanguage language,
    required Duration patience,
  }) async {
    final started = DateTime.now();
    var failures = 0;
    final call = ++_call;
    while (true) {
      final left = patience - DateTime.now().difference(started);
      if (call != _call || left <= Duration.zero) {
        return const Hearing(HearingResult.silence);
      }
      final hearing = await _listenOnce(language, left);
      if (call != _call) return const Hearing(HearingResult.silence);
      switch (hearing.result) {
        case HearingResult.silence:
          // Recognition gives up after a few quiet seconds. Keep listening.
          break;
        case HearingResult.failed when failures == 0:
          failures++;
        default:
          return hearing;
      }
      await Future<void>.delayed(_betweenSessions);
    }
  }

  /// Changes when listening is stopped or starts again, so that an earlier call
  /// never goes on next to a newer one.
  int _call = 0;

  Future<Hearing> _listenOnce(ResidentLanguage language, Duration patience) {
    final session = _session = _Session(
      patience: patience,
      endOfSentence: _endOfSentence,
      longest: _longestSentence,
    );
    Future<void> start() async {
      try {
        await _recognition.listen(
          onResult: (result) => session.onWords(result.recognizedWords),
          listenOptions: SpeechListenOptions(
            localeId: localeFor(language),
            listenMode: ListenMode.dictation,
          ),
        );
      } on Object catch (error) {
        debugPrint('Could not listen: ${error.runtimeType}');
        session.finish(HearingResult.failed);
      }
    }

    start();
    return session.hearing.whenComplete(_cancel);
  }

  Future<void> _cancel() async {
    _session = null;
    try {
      await _recognition.cancel();
    } on Object catch (error) {
      debugPrint('Could not stop listening: ${error.runtimeType}');
    }
  }

  @override
  Future<void> stop() async {
    _call++;
    _session?.finish(HearingResult.silence);
  }
}

/// One attempt to hear a sentence. It decides by itself when the sentence has
/// ended, because in browsers the final result may come late or never.
class _Session {
  _Session({
    required Duration patience,
    required this.endOfSentence,
    required Duration longest,
  }) {
    _quiet = Timer(patience, _end);
    _limit = Timer(patience + longest, _end);
  }

  final Duration endOfSentence;
  final _done = Completer<Hearing>();
  late Timer _quiet;
  late final Timer _limit;
  String _words = '';
  int _timesHeard = 0;

  Future<Hearing> get hearing => _done.future;

  void onWords(String words) {
    if (_done.isCompleted || words.trim().isEmpty || words == _words) return;
    _words = words;
    _quiet.cancel();
    _quiet = Timer(endOfSentence, _end);
  }

  void onStatus(String status) {
    // A browser reports "listening" when it starts, and again when it hears a
    // voice.
    if (status == SpeechToText.listeningStatus) _timesHeard++;
    if (status == SpeechToText.doneStatus) _end();
  }

  void onError(String error) {
    switch (error) {
      case 'no-speech' || 'error_speech_timeout' || 'aborted':
        _end();
      case 'error_no_match':
        finish(_words.isEmpty ? HearingResult.unclear : HearingResult.sentence);
      case 'not-allowed' ||
          'service-not-allowed' ||
          'audio-capture' ||
          'error_permission':
        finish(HearingResult.noMicrophone);
      default:
        // An error after the words arrived doesn't matter.
        finish(_words.isEmpty ? HearingResult.failed : HearingResult.sentence);
    }
  }

  void _end() {
    if (_words.isNotEmpty) return finish(HearingResult.sentence);
    final heardVoice = kIsWeb && _timesHeard > 1;
    finish(heardVoice ? HearingResult.unclear : HearingResult.silence);
  }

  void finish(HearingResult result) {
    _quiet.cancel();
    _limit.cancel();
    if (!_done.isCompleted) _done.complete(Hearing(result, _words));
  }
}
