import 'package:flutter/widgets.dart';

import 'alert_service.dart';
import 'app_store.dart';
import 'conversation/reply_source.dart';
import 'speech.dart';
import 'speech_in.dart';
import 'staff_auth.dart';
import 'staff_directory.dart';

/// Gives every screen the shared data and services, and rebuilds the screens
/// that use them when the data changes.
class AppScope extends InheritedNotifier<Listenable> {
  AppScope({
    super.key,
    required this.store,
    required this.alerts,
    required this.speechOut,
    required this.speechIn,
    required this.auth,
    required this.staff,
    this.replySource,
    required super.child,
  }) : super(notifier: Listenable.merge([store, alerts, auth, staff]));

  final AppStore store;
  final AlertService alerts;
  final SpeechOut speechOut;
  final SpeechIn speechIn;

  /// Who is signed in on the staff screens, if anyone.
  final AuthService auth;

  /// The staff users who can sign in (S-15).
  final StaffDirectory staff;

  /// Null when there is no AI model; the prepared replies are used then.
  final ReplySource? replySource;

  /// For `build` methods: the screen rebuilds when data changes.
  static AppScope of(BuildContext context) =>
      context.dependOnInheritedWidgetOfExactType<AppScope>()!;

  /// For actions, such as a tap.
  static AppScope read(BuildContext context) =>
      context.getInheritedWidgetOfExactType<AppScope>()!;
}
