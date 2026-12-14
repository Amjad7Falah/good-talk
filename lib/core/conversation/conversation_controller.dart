import 'dart:async';

import 'package:flutter/foundation.dart';

import '../alert_service.dart';
import '../app_store.dart';
import '../models.dart';
import '../safety/safety_check.dart';
import '../speech.dart';
import '../speech_in.dart';
import 'prepared_replies.dart';

enum ConversationPhase { starting, speaking, listening, noMicrophone }

/// Runs one conversation: speak, listen, check, answer (PRD 1).
///
/// Every sentence goes through [_respond], which checks it for safety before a
/// reply is chosen, and everything said goes through [_say], which applies the
/// output filter. There is no other way to answer the resident.
class ConversationController extends ChangeNotifier {
  ConversationController({
    required this.resident,
    required this.topic,
    required this.store,
    required this.alerts,
    required this.speechIn,
    required this.speechOut,
    required this.showCall,
    required this.leave,
    this.safety = const WordListSafetyCheck(),
  }) : _replies = PreparedReplies(resident: resident, topic: topic);

  /// How long the companion waits before it gently speaks again (CONV-13).
  static const patience = Duration(seconds: 20);
  static const _promptsBeforeGoodbye = 2;
  static const _unclearBeforeQuestion = 3;

  final Resident resident;
  final Topic topic;
  final AppStore store;
  final AlertService alerts;
  final SpeechIn speechIn;
  final SpeechOut speechOut;
  final SafetyCheck safety;

  /// Opens S-3 for a call that was already made, and calls [resume] when the
  /// resident comes back from it.
  final void Function(Future<Alert> call) showCall;

  /// Returns to the home screen.
  final VoidCallback leave;

  final PreparedReplies _replies;
  ConversationPhase _phase = ConversationPhase.starting;
  String _text = '';
  String? _conversationId;
  EndReason? _ending;
  EndReason _whilePaused = EndReason.silence;
  bool _paused = false;
  bool _closed = false;
  int _prompts = 0;
  int _unclear = 0;

  /// Changes whenever the conversation is interrupted. Work that was waiting
  /// compares it, and stops if it is out of date.
  int _turn = 0;

  ConversationPhase get phase => _phase;

  /// What the companion is saying, shown in large text (CONV-8).
  String get text => _text;

  Future<void> start() async {
    final turn = ++_turn;
    final canListen = await speechIn.prepare();
    if (turn != _turn) return;
    if (!canListen) return _noMicrophone();
    try {
      final conversation = await store.startConversation(resident.id, topic);
      _conversationId = conversation.id;
    } on ConsentRequiredException {
      if (turn == _turn) leave();
      return;
    } on Object catch (error) {
      debugPrint('Conversation not started: ${error.runtimeType}');
      if (turn == _turn) await _finish(EndReason.error, _replies.needRest());
      return;
    }
    // The screen was closed while saving.
    if (_closed) return _end(EndReason.goodbye);
    if (turn == _turn) await _talk(_replies.greeting());
  }

  /// Says [first], then listens and answers until the conversation ends or is
  /// interrupted.
  Future<void> _talk(String first) async {
    final turn = ++_turn;
    String? next = first;
    while (next != null) {
      await _say(next);
      if (turn != _turn) return;
      _show(ConversationPhase.listening);
      final hearing = await speechIn.listen(
        language: resident.language,
        patience: patience,
      );
      if (turn != _turn) return;
      next = await _respond(hearing);
      if (turn != _turn) return;
    }
  }

  /// Returns what to say next, or null when the conversation went elsewhere.
  Future<String?> _respond(Hearing hearing) async {
    switch (hearing.result) {
      case HearingResult.sentence:
        _prompts = 0;
        _unclear = 0;
        return _respondTo(hearing.sentence);
      case HearingResult.unclear:
        _unclear++;
        // An empty but noisy room must not keep the conversation open.
        if (_unclear > _unclearBeforeQuestion + 1) {
          return _finish(EndReason.silence, _replies.goodbye());
        }
        return _unclear == _unclearBeforeQuestion
            ? _replies.yesOrNo()
            : _replies.unclear();
      case HearingResult.silence:
        _prompts++;
        if (_prompts > _promptsBeforeGoodbye) {
          return _finish(EndReason.silence, _replies.goodbye());
        }
        return _replies.stillHere(_prompts);
      case HearingResult.noMicrophone:
        await _noMicrophone();
        return null;
      case HearingResult.failed:
        return _finish(EndReason.error, _replies.needRest());
    }
  }

  Future<String?> _respondTo(String sentence) async {
    switch (checkSafely(safety, sentence)) {
      case SafetyResult.distress:
        await _callForHelp(sentence);
        return null;
      case SafetyResult.forbidden:
        return _replies.referral();
      case SafetyResult.ok:
        if (_replies.isFarewell(sentence)) {
          return _finish(EndReason.goodbye, _replies.goodbye());
        }
        return _replies.answer(sentence);
    }
  }

  /// The alert is created before anything is said, so a slow voice never delays
  /// help (SAFE-6).
  Future<void> _callForHelp(String sentence) async {
    final call = alerts.callForHelp(resident.id, quote: sentence);
    final turn = ++_turn;
    _whilePaused = EndReason.distress;
    await _say(_replies.callingCaregiver());
    if (turn != _turn) return;
    _paused = true;
    showCall(call);
  }

  Future<void> _say(String reply) async {
    final safe = isSafeToSay(reply) ? reply : _replies.referral();
    _text = safe;
    _show(ConversationPhase.speaking);
    await speechOut.speak(
      safe,
      language: resident.language,
      volume: store.volume,
    );
  }

  Future<void> _noMicrophone() async {
    _turn++;
    _show(ConversationPhase.noMicrophone);
    await _end(EndReason.error);
    await alerts.reportSetupProblem(resident.id);
  }

  /// The Goodbye button (CONV-12).
  void sayGoodbye() {
    if (_closed || _ending != null) return;
    if (_phase == ConversationPhase.noMicrophone || _conversationId == null) {
      return leave();
    }
    _finish(EndReason.goodbye, _replies.goodbye());
  }

  /// Says a last sentence and goes home.
  Future<String?> _finish(EndReason reason, String lastWords) async {
    _ending = reason;
    final turn = ++_turn;
    await speechIn.stop();
    await _say(lastWords);
    if (turn != _turn) return null;
    await _end(reason);
    if (!_closed) leave();
    return null;
  }

  /// Stops speaking and listening while S-3 is open.
  void pause() {
    if (_closed) return;
    _turn++;
    _paused = true;
    _whilePaused = EndReason.silence;
    speechIn.stop();
    speechOut.stop();
  }

  /// Goes on after S-3 (CALL-US-5).
  Future<void> resume() async {
    if (_closed || !_paused) return;
    _paused = false;
    if (_phase == ConversationPhase.noMicrophone) return;
    // The resident had already said goodbye, or it never started.
    if (_ending != null || _conversationId == null) {
      await _end(_ending ?? EndReason.error);
      return leave();
    }
    _prompts = 0;
    _unclear = 0;
    await _talk(_replies.imBack());
  }

  /// The screen is closing, for any reason. Nothing is said after this.
  void close() {
    if (_closed) return;
    _closed = true;
    _turn++;
    speechIn.stop();
    speechOut.stop();
    _end(_ending ?? (_paused ? _whilePaused : EndReason.goodbye));
  }

  /// Saves the end once (CONV-15).
  Future<void> _end(EndReason reason) async {
    final id = _conversationId;
    _conversationId = null;
    if (id == null) return;
    try {
      await store.endConversation(id, reason);
    } on Object catch (error) {
      debugPrint('End of conversation not saved: ${error.runtimeType}');
    }
  }

  void _show(ConversationPhase phase) {
    _phase = phase;
    if (!_closed) notifyListeners();
  }
}
