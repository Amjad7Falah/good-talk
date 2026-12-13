import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter_tts/flutter_tts.dart';

import 'models.dart';

/// Speaks aloud. Tests use a silent version.
abstract interface class SpeechOut {
  /// Completes when the sentence has been spoken, or could not be. It never
  /// throws: without a voice, the large text on screen is enough.
  Future<void> speak(
    String text, {
    required ResidentLanguage language,
    required double volume,
  });

  Future<void> stop();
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

  final _tts = FlutterTts();

  @override
  Future<void> speak(
    String text, {
    required ResidentLanguage language,
    required double volume,
  }) async {
    try {
      await _tts.stop();
      await _tts.awaitSpeakCompletion(true);
      await _tts.setLanguage(localeFor(language));
      await _tts.setSpeechRate(_pace * _normalRate);
      await _tts.setVolume(volume);
      // Browsers don't always report that speaking failed, so don't wait
      // forever.
      await _tts
          .speak(text)
          .timeout(Duration(milliseconds: 3000 + text.length * 200));
    } on Object catch (error) {
      debugPrint('Could not speak: ${error.runtimeType}');
    }
  }

  @override
  Future<void> stop() async {
    try {
      await _tts.stop();
    } on Object catch (error) {
      debugPrint('Could not stop speaking: ${error.runtimeType}');
    }
  }
}
