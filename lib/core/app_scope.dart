import 'package:flutter/widgets.dart';

import 'alert_service.dart';
import 'app_store.dart';
import 'speech.dart';
import 'speech_in.dart';

/// Gives every screen the shared data and services, and rebuilds the screens
/// that use them when the data changes.
class AppScope extends InheritedNotifier<Listenable> {
  AppScope({
    super.key,
    required this.store,
    required this.alerts,
    required this.speechOut,
    required this.speechIn,
    required super.child,
  }) : super(notifier: Listenable.merge([store, alerts]));

  final AppStore store;
  final AlertService alerts;
  final SpeechOut speechOut;
  final SpeechIn speechIn;

  /// For `build` methods: the screen rebuilds when data changes.
  static AppScope of(BuildContext context) =>
      context.dependOnInheritedWidgetOfExactType<AppScope>()!;

  /// For actions, such as a tap.
  static AppScope read(BuildContext context) =>
      context.getInheritedWidgetOfExactType<AppScope>()!;
}
