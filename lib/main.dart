import 'package:flutter/material.dart';

import 'app.dart';
import 'core/ai_server.dart';
import 'core/ai_speech.dart';
import 'core/alert_service.dart';
import 'core/app_store.dart';
import 'core/conversation/reply_source.dart';
import 'core/sound_player.dart';
import 'core/speech.dart';
import 'core/speech_in.dart';
import 'core/staff_auth.dart';
import 'core/staff_directory.dart';
import 'core/storage.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  final storage = LocalStorage();
  final store = AppStore(storage);
  final alerts = AlertService(storage);
  final staff = StaffDirectory(storage);
  await store.load();
  await alerts.load();
  await staff.load();

  // The AI server runs on the computer of the browser, so other devices use the
  // prepared replies and their own voice until there is a real backend.
  final player = createSoundPlayer();
  final server = player == null ? null : AiServer();
  final device = DeviceSpeechOut()..prepare();
  runApp(
    GoodTalkApp(
      store: store,
      alerts: alerts,
      speechOut: player == null || server == null
          ? device
          : AiSpeechOut(server: server, player: player, device: device),
      speechIn: DeviceSpeechIn(),
      // Staff accounts saved on the device: a demo, not security (GTAI-11).
      auth: AuthService(staff),
      staff: staff,
      replySource: server == null ? null : AiReplies(server),
    ),
  );
}
