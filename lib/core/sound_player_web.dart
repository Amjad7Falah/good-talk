import 'dart:async';
import 'dart:js_interop';

import 'package:web/web.dart' as web;

import 'sound_player.dart';

SoundPlayer? createPlayer() => _BrowserPlayer();

class _BrowserPlayer implements SoundPlayer {
  static const _patience = Duration(seconds: 5);

  /// No reply is this long; it only guards against a sound that never ends.
  static const _longest = Duration(seconds: 45);

  void Function()? _stop;

  @override
  Future<bool> play(
    Uri address, {
    required double volume,
    void Function()? onStart,
  }) async {
    stop();
    final audio = web.HTMLAudioElement()
      // Sends the app's address along, which the server asks for.
      ..crossOrigin = 'anonymous'
      ..volume = volume.clamp(0, 1).toDouble()
      ..src = address.toString();
    final began = Completer<bool>();
    final ended = Completer<void>();
    void finish() {
      if (!began.isCompleted) began.complete(false);
      if (!ended.isCompleted) ended.complete();
    }

    _stop = finish;
    audio
      ..addEventListener(
        'playing',
        ((web.Event _) {
          if (began.isCompleted) return;
          began.complete(true);
          onStart?.call();
        }).toJS,
      )
      ..addEventListener('ended', ((web.Event _) => finish()).toJS)
      ..addEventListener('error', ((web.Event _) => finish()).toJS);
    try {
      // Not awaited: 'playing' says the same, and stopping rejects it.
      unawaited(audio.play().toDart.then((_) {}, onError: (_) => finish()));
      final started = await began.future.timeout(
        _patience,
        onTimeout: () => false,
      );
      if (started) await ended.future.timeout(_longest, onTimeout: () {});
      return started;
    } finally {
      audio
        ..pause()
        ..removeAttribute('src')
        ..load();
      if (_stop == finish) _stop = null;
    }
  }

  @override
  void stop() {
    _stop?.call();
    _stop = null;
  }
}
