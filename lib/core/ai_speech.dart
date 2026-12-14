import 'package:flutter/foundation.dart';

import 'ai_server.dart';
import 'models.dart';
import 'sound_player.dart';
import 'speech.dart';

/// Speaks with a natural AI voice, and with the voice of the device when that
/// isn't possible.
class AiSpeechOut implements SpeechOut {
  AiSpeechOut({
    required this._server,
    required this._player,
    required this._device,
  }) {
    _device.sounding.addListener(() => sounding.value = _device.sounding.value);
  }

  static const _path = '/voice';

  final AiServer _server;
  final SoundPlayer _player;
  final SpeechOut _device;

  @override
  final ValueNotifier<bool> sounding = ValueNotifier(false);

  /// Changes with every call, so that nothing is spoken after [stop].
  int _call = 0;

  @override
  Future<void> speak(
    String text, {
    required ResidentLanguage language,
    required double volume,
    bool urgent = false,
  }) async {
    final call = ++_call;
    sounding.value = false;
    _player.stop();
    if (!urgent) {
      await _device.stop();
      if (call != _call) return;
      final answer = await _server.post(_path, {
        'text': text,
      }, timeout: const Duration(seconds: 2));
      if (call != _call) return;
      if (answer?['id'] case final String id) {
        final spoken = await _player.play(
          AiServer.address.resolve('$_path/$id'),
          volume: volume,
          onStart: () {
            if (call == _call) sounding.value = true;
          },
        );
        if (call == _call) sounding.value = false;
        if (spoken || call != _call) return;
        _server.rest(_path);
      }
    }
    await _device.speak(text, language: language, volume: volume);
  }

  @override
  Future<void> stop() async {
    _call++;
    sounding.value = false;
    _player.stop();
    await _device.stop();
  }
}
