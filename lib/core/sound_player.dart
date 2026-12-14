import 'sound_player_none.dart'
    if (dart.library.js_interop) 'sound_player_web.dart';

/// Plays sound from an address while it is still arriving.
abstract interface class SoundPlayer {
  /// Completes when the sound has ended or was stopped. Returns false when it
  /// never began. Calls [onStart] when it can first be heard.
  Future<bool> play(
    Uri address, {
    required double volume,
    void Function()? onStart,
  });

  void stop();
}

/// Null where it isn't supported yet: only browsers so far.
SoundPlayer? createSoundPlayer() => createPlayer();
