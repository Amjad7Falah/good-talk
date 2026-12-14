import 'package:flutter/foundation.dart';

import '../alert_service.dart';
import '../app_store.dart';
import '../israel_time.dart';
import '../models.dart';
import '../safety/safety_check.dart';
import '../speech.dart';
import '../speech_in.dart';
import '../text_match.dart';
import 'conversation_controller.dart';
import 'prepared_replies.dart';

/// The home screen's short exchange before a conversation: the companion greets
/// the resident, asks what to talk about, and listens for a topic (HOME-13 to
/// HOME-17).
///
/// Every sentence is checked for safety first. One that names no topic is never
/// dropped: it opens a free chat that answers it, where the AI model looks at it
/// too. After a silence the companion stays quiet, because the home screen is
/// open all day and must not listen all day.
class WelcomeController extends ChangeNotifier {
  WelcomeController({
    required this.resident,
    required this.store,
    required this.alerts,
    required this.speechIn,
    required this.speechOut,
    required this.showCall,
    required this.openTopic,
    this.safety = const WordListSafetyCheck(),
  }) : _replies = PreparedReplies(resident: resident, topic: Topic.free);

  /// How long the companion waits for an answer.
  static const patience = Duration(seconds: 20);

  /// After this, a conversation begins with a hello again.
  static const _welcomeLasts = Duration(minutes: 10);

  /// A sentence this long says more than the name of a topic, so it is answered.
  static const _longestChoice = 8;
  static const _mostQuestions = 2;

  final Resident resident;
  final AppStore store;
  final AlertService alerts;
  final SpeechIn speechIn;
  final SpeechOut speechOut;
  final SafetyCheck safety;

  /// Opens S-3 for a call that was already made.
  final void Function(Future<Alert> call) showCall;

  /// Opens a conversation, with the sentence it should answer first, if any.
  final void Function(Topic topic, String? sentence) openTopic;

  final PreparedReplies _replies;
  ConversationPhase? _phase;
  String _text = '';

  /// The companion's last words that a conversation may go on from. Distress and
  /// questions for staff are never among them.
  String _lastWords = '';
  DateTime? _welcomedAt;
  bool _closed = false;

  /// Changes whenever the exchange is interrupted. Work that was waiting
  /// compares it, so that the home screen never speaks or listens under another
  /// screen.
  int _turn = 0;

  /// Null while the companion is quiet.
  ConversationPhase? get phase => _phase;

  /// What the companion is saying, or empty while it is quiet.
  String get text => _phase == null ? '' : _text;

  /// Greets the resident and waits for a topic. Does nothing while it is
  /// already doing so, or without valid consent (FR-2).
  Future<void> start() async {
    if (_closed || _phase != null) return;
    final now = store.residentById(resident.id);
    if (now == null || !now.hasValidConsent) return;
    final turn = ++_turn;
    _show(ConversationPhase.starting);
    final canListen = await speechIn.prepare();
    if (turn != _turn) return;
    _welcomedAt = store.now();
    String? next = _replies.welcome(IsraelTime.dayPart(store.now()));
    var questions = 0;
    var unclear = 0;
    while (next != null) {
      await _say(next);
      if (turn != _turn) return;
      // The conversation itself reports a missing microphone (CALL-12).
      if (!canListen) return _quiet();
      _show(ConversationPhase.listening);
      final hearing = await speechIn.listen(
        language: resident.language,
        patience: patience,
      );
      if (turn != _turn) return;
      switch (hearing.result) {
        case HearingResult.sentence:
          next = await _respondTo(
            hearing.sentence,
            mayAsk: questions++ < _mostQuestions,
          );
          if (turn != _turn) return;
        case HearingResult.unclear when unclear++ == 0:
          next = _replies.unclear();
        case HearingResult.unclear ||
            HearingResult.silence ||
            HearingResult.noMicrophone ||
            HearingResult.failed:
          return _quiet();
      }
    }
  }

  /// Returns what to say next, or null when the exchange is over.
  Future<String?> _respondTo(String sentence, {required bool mayAsk}) async {
    switch (checkSafely(safety, sentence)) {
      case SafetyResult.distress:
        await _callForHelp(sentence);
        return null;
      case SafetyResult.forbidden:
        return _replies.referral();
      case SafetyResult.ok:
        break;
    }
    if (_replies.isFarewell(sentence) || _replies.isRefusal(sentence)) {
      final turn = _turn;
      await _say(_replies.afterNo());
      if (turn == _turn) _quiet();
      return null;
    }
    final topic = _replies.topicIn(sentence);
    if (topic == null && mayAsk) {
      if (_replies.fixedAnswer(sentence) case final answer?) return answer;
      if (_replies.isSmallTalk(sentence)) return _replies.chooseTopic();
    }
    final onlyChoice =
        topic != null && wordsOf(sentence).length <= _longestChoice;
    stop();
    openTopic(topic ?? Topic.free, onlyChoice ? null : sentence);
    return null;
  }

  /// The alert is created before anything is said (SAFE-6).
  Future<void> _callForHelp(String sentence) async {
    final call = alerts.callForHelp(resident.id, quote: sentence);
    final turn = _turn;
    _welcomedAt = null;
    await _say(_replies.callingCaregiver(), urgent: true);
    if (turn != _turn) return;
    stop();
    showCall(call);
  }

  Future<void> _say(String words, {bool urgent = false}) async {
    final referral = _replies.referral();
    _text = isSafeToSay(words) ? words : referral;
    if (!urgent && _text != referral) _lastWords = _replies.remember(_text);
    _show(ConversationPhase.speaking);
    await speechOut.speak(_text, language: resident.language, urgent: urgent);
  }

  /// For the conversation that opens now: what was said here, or null when it
  /// should begin with a hello. Only the first one after a welcome goes on from
  /// it.
  Welcomed? takeOver(String? sentence) {
    final welcomedAt = _welcomedAt;
    _welcomedAt = null;
    if (welcomedAt == null ||
        store.now().difference(welcomedAt) > _welcomeLasts) {
      return null;
    }
    return (lastWords: _lastWords, sentence: sentence);
  }

  /// Stops speaking and listening at once, before another screen opens.
  void stop() {
    _turn++;
    if (_phase == null) return;
    speechIn.stop();
    speechOut.stop();
    _quiet();
  }

  /// The screen is closing.
  void close() {
    if (_closed) return;
    _closed = true;
    stop();
  }

  void _quiet() => _show(null);

  void _show(ConversationPhase? phase) {
    _phase = phase;
    if (!_closed) notifyListeners();
  }
}
