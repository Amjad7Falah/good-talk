import 'package:flutter/material.dart';

import 'app.dart';
import 'core/alert_service.dart';
import 'core/app_store.dart';
import 'core/speech.dart';
import 'core/speech_in.dart';
import 'core/storage.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  final storage = LocalStorage();
  final store = AppStore(storage);
  final alerts = AlertService(storage);
  await store.load();
  await alerts.load();
  runApp(
    GoodTalkApp(
      store: store,
      alerts: alerts,
      speechOut: DeviceSpeechOut(),
      speechIn: DeviceSpeechIn(),
    ),
  );
}
