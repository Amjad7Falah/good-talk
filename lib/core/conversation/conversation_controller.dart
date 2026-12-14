import 'dart:async';

import 'package:flutter/foundation.dart';

import '../alert_service.dart';
import '../app_store.dart';
import '../models.dart';
import '../safety/safety_check.dart';
import '../speech.dart';
import '../speech_in.dart';
import 'prepared_replies.dart';
import 'reply_check.dart';
import 'reply_source.dart';

/// What was already said on the home screen: the companion's last words, and the
/// sentence the resident answered with, if it still needs a reply.
typedef Welcomed = ({String lastWords, String? sentence});

enum ConversationPhase { starting, speaking, listening, thinking, noMicrophone }

/// Runs one conversation: speak, listen, check, answer (PRD 1).
///
/// Every sentence goes through [_respond], which checks it for safety before a
/// reply is chosen, and everything said goes through [_say], which applies the
/// output filter. There is no other way to answer the resident.
///
/// Replies come from [replySource] when there is one, and otherwise, or when it
/// fails, from [PreparedReplies].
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
    this.replySource,
    this.welcomed,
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
  final ReplySource? replySource;
  final SafetyCheck safety;

  /// Null when this conversation should begin with a hello (HOME-15).
  final Welcomed? welcomed;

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

  /// The last sentences, for [replySource]. Distress and questions for staff are
  /// never added, so the model can't come back to them. Nothing here is saved.
  final _history = <Said>[];
  static const _longestHistory = 16;

  /// Changes whenever the conversation is interrupted. Work that was waiting
  /// compares it, and stops if it is out of date.
  int _turn = 0;

  ConversationPhase get phase => _phase;

  /// What the companion is saying, shown in large text (CONV-8).
  String get text => _text;

  Future<void> start() async {
    final turn = ++_turn;
    if (welcomed case final welcomed?) {
      _text = _replies.remember(welcomed.lastWords);
      _remember(byResident: false, text: welcomed.lastWords);
    }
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
    if (turn != _turn) return;
    // Said on the home screen, and answered here like any other sentence.
    if (welcomed?.sentence case final sentence?) {
      final reply = await _respondTo(sentence);
      if (reply != null && turn == _turn) await _talk(reply);
      return;
    }
    final greeting = _replies.greeting(hello: welcomed == null);
    _remember(byResident: false, text: greeting);
    await _talk(greeting);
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
        return _answer(sentence);
    }
  }

  /// Only for a sentence that passed the word lists. The AI model looks at it
  /// once more: the lists miss sentences that nobody thought of (PRD 2).
  Future<String?> _answer(String sentence) async {
    var reply = _replies.fixedAnswer(sentence);
    if (reply == null) {
      final turn = _turn;
      final answer = await _askModel(sentence);
      if (turn != _turn) return null;
      switch (answer?.kind) {
        case AnswerKind.help:
          await _callForHelp(sentence);
          return null;
        case AnswerKind.staff:
          return _replies.referral();
        case AnswerKind.chat:
          reply = checkedReply(
            answer!.reply,
            language: resident.language,
            avoid: _replies.avoid,
          );
          // Advice is never spoken, and never remembered (FR-16).
          if (reply != null && !isSafeToSay(reply)) return _replies.referral();
          if (reply != null) _replies.remember(reply);
        case null:
      }
    }
    reply ??= _replies.answer(sentence);
    _remember(byResident: true, text: sentence);
    _remember(byResident: false, text: reply);
    return reply;
  }

  Future<Answer?> _askModel(String sentence) async {
    final source = replySource;
    if (source == null) return null;
    _show(ConversationPhase.thinking);
    try {
      return await source.reply(
        resident: resident,
        topic: topic,
        details: _replies.details,
        history: List.unmodifiable(_history),
        sentence: sentence,
      );
    } on Object catch (error) {
      debugPrint('No AI reply: ${error.runtimeType}');
      return null;
    }
  }

  void _remember({required bool byResident, required String text}) {
    _history.add((byResident: byResident, text: text));
    if (_history.length > _longestHistory) _history.removeAt(0);
  }

  /// The alert is created before anything is said, so a slow voice never delays
  /// help (SAFE-6).
  Future<void> _callForHelp(String sentence) async {
    final call = alerts.callForHelp(resident.id, quote: sentence);
    final turn = ++_turn;
    _whilePaused = EndReason.distress;
    await _say(_replies.callingCaregiver(), urgent: true);
    if (turn != _turn) return;
    _paused = true;
    showCall(call);
  }

  Future<void> _say(String reply, {bool urgent = false}) async {
    final safe = isSafeToSay(reply) ? reply : _replies.referral();
    _text = safe;
    _show(ConversationPhase.speaking);
    await speechOut.speak(safe, language: resident.language, urgent: urgent);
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
