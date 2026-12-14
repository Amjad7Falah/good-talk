import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter_tts/flutter_tts.dart';

import 'models.dart';

/// Speaks aloud. Tests use a silent version.
abstract interface class SpeechOut {
  /// Completes when the sentence has been spoken, or could not be. It never
  /// throws: without a voice, the large text on screen is enough.
  ///
  /// [urgent] is for sentences about calling for help. They always use the voice
  /// of the device, because help must not depend on an AI service (FR-18).
  Future<void> speak(
    String text, {
    required ResidentLanguage language,
    required double volume,
    bool urgent = false,
  });

  Future<void> stop();

  /// True only while a voice can really be heard, not while it is prepared.
  /// The companion's mouth follows it.
  ValueListenable<bool> get sounding;
}

/// Uses the voices installed on the device.
class DeviceSpeechOut implements SpeechOut {
  /// Slower than normal speech (NFR-7).
  static const _pace = 0.8;

  /// In `flutter_tts`, normal speed is 1.0 in a browser and 0.5 elsewhere.
  static const _normalRate = kIsWeb ? 1.0 : 0.5;

  static String localeFor(ResidentLanguage language) => switch (language) {
    ResidentLanguage.hebrew => 'he-IL',
    ResidentLanguage.arabic => 'ar-SA',
  };

  /// A browser ignores a new sentence until the one that was stopped is gone.
  static const _afterStop = Duration(milliseconds: 200);

  final _tts = FlutterTts();

  @override
  final ValueNotifier<bool> sounding = ValueNotifier(false);

  Completer<void>? _speaking;
  DateTime _lastStop = DateTime(2000);

  /// Changes with every call, so that a sentence that was still being prepared
  /// is not spoken after [stop].
  int _call = 0;

  @override
  Future<void> speak(
    String text, {
    required ResidentLanguage language,
    required double volume,
    bool urgent = false,
  }) async {
    final call = ++_call;
    final interrupted =
        _silence() || DateTime.now().difference(_lastStop) < _afterStop;
    final done = _speaking = Completer<void>();
    void finish() {
      if (!done.isCompleted) done.complete();
      if (call == _call) sounding.value = false;
    }

    try {
      await _tts.stop();
      if (interrupted) await Future<void>.delayed(_afterStop);
      _tts.setErrorHandler((_) => finish());
      _tts.setStartHandler(() {
        if (call == _call && !done.isCompleted) sounding.value = true;
      });
      await _tts.awaitSpeakCompletion(true);
      await _tts.setLanguage(localeFor(language));
      await _tts.setSpeechRate(_pace * _normalRate);
      await _tts.setVolume(volume);
      if (call != _call) return;
      unawaited(
        _tts.speak(text).then((_) => finish(), onError: (_) => finish()),
      );
      // Browsers don't always report that speaking failed, so don't wait
      // forever.
      await done.future.timeout(
        Duration(milliseconds: 3000 + text.length * 200),
        onTimeout: () {},
      );
    } on Object catch (error) {
      debugPrint('Could not speak: ${error.runtimeType}');
    } finally {
      finish();
    }
  }

  /// Ends the wait for the current sentence. Returns whether there was one.
  bool _silence() {
    final speaking = _speaking;
    if (speaking == null || speaking.isCompleted) return false;
    speaking.complete();
    return true;
  }

  @override
  Future<void> stop() async {
    _call++;
    sounding.value = false;
    if (_silence()) _lastStop = DateTime.now();
    try {
      await _tts.stop();
    } on Object catch (error) {
      debugPrint('Could not stop speaking: ${error.runtimeType}');
    }
  }
}
