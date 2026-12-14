import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';

import '../core/app_scope.dart';
import '../core/conversation/conversation_controller.dart';
import '../core/israel_time.dart';
import '../core/models.dart';
import '../core/theme.dart';
import '../l10n/gen/app_localizations.dart';
import 'balanced_text.dart';
import 'caregiver_called_screen.dart';
import 'companion.dart';
import 'resident_widgets.dart';
import 'room.dart';
import 'speech_bubble.dart';

/// S-2: a spoken conversation about one topic (PRD 1).
class ConversationScreen extends StatefulWidget {
  const ConversationScreen({
    super.key,
    required this.resident,
    required this.topic,
  });

  final Resident resident;
  final Topic topic;

  @override
  State<ConversationScreen> createState() => _ConversationScreenState();
}

class _ConversationScreenState extends State<ConversationScreen> {
  ConversationController? _controller;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_controller != null) return;
    final scope = AppScope.read(context);
    _controller = ConversationController(
      resident: widget.resident,
      topic: widget.topic,
      store: scope.store,
      alerts: scope.alerts,
      speechIn: scope.speechIn,
      speechOut: scope.speechOut,
      replySource: scope.replySource,
      showCall: _showCall,
      leave: _leave,
    )..start();
  }

  Future<void> _showCall(Future<Alert> call) async {
    if (!mounted) return;
    await openCaregiverCalled(context, widget.resident, call: call);
    _resume();
  }

  /// Goes on only when this screen is the one the resident sees.
  void _resume() {
    if (mounted && (ModalRoute.of(context)?.isCurrent ?? false)) {
      _controller!.resume();
    }
  }

  void _leave() {
    if (mounted && (ModalRoute.of(context)?.isCurrent ?? false)) {
      Navigator.of(context).pop();
    }
  }

  @override
  void dispose() {
    _controller
      ?..close()
      ..dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final controller = _controller!;
    return PopScope(
      // Closes at once, before the screen has finished sliding away.
      onPopInvokedWithResult: (didPop, _) {
        if (didPop) controller.close();
      },
      child: ResidentLanguageScope(
        language: widget.resident.language,
        builder: (context) => ResidentFrame(
          resident: widget.resident,
          onCall: controller.pause,
          onReturn: _resume,
          child: ListenableBuilder(
            listenable: controller,
            builder: (context, _) => _Conversation(controller: controller),
          ),
        ),
      ),
    );
  }
}

class _Conversation extends StatelessWidget {
  const _Conversation({required this.controller});

  final ConversationController controller;

  @override
  Widget build(BuildContext context) {
    final texts = AppLocalizations.of(context);
    final phase = controller.phase;
    final noMicrophone = phase == ConversationPhase.noMicrophone;
    final goodbye = ResidentButton(
      icon: Icons.waving_hand_rounded,
      label: texts.goodbyeButton,
      onTap: controller.sayGoodbye,
    );
    // Always the same size, so nothing moves when the sentence changes.
    Widget sentence({required bool beside}) => SpeechBubble(
      beside: beside,
      child: Center(
        child: Semantics(
          liveRegion: true,
          child: _FittingText(
            noMicrophone ? texts.microphoneOff : controller.text,
          ),
        ),
      ),
    );
    final companion = _CompanionAndState(
      phase: phase,
      sounding: AppScope.of(context).speechOut.sounding,
      dayPart: IsraelTime.dayPart(AppScope.of(context).store.now()),
    );
    return LayoutBuilder(
      builder: (context, size) {
        // Wide screens: the companion and Goodbye beside the sentence.
        final wide = size.maxWidth > size.maxHeight * 1.5;
        if (wide) {
          return Row(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            spacing: 24,
            children: [
              SizedBox(
                width: 300,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  spacing: 14,
                  children: [
                    Expanded(child: companion),
                    SizedBox(
                      height: residentButtonHeightOf(context),
                      child: goodbye,
                    ),
                  ],
                ),
              ),
              Expanded(child: sentence(beside: true)),
            ],
          );
        }
        // On low screens the window gives its space to the words.
        final button = residentButtonHeightOf(context);
        final window = (size.maxHeight - button - 28 - 260).clamp(
          size.maxHeight * 0.3,
          size.maxHeight * 0.5,
        );
        return Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          spacing: 14,
          children: [
            SizedBox(height: window, child: companion),
            Expanded(child: sentence(beside: false)),
            SizedBox(height: residentButtonHeightOf(context), child: goodbye),
          ],
        );
      },
    );
  }
}

/// The sentence in the largest size that fits. On a tablet it is never below the
/// smallest text a resident may see (NFR-7); phones are only for development.
class _FittingText extends StatelessWidget {
  const _FittingText(this.text);

  static const _sizes = [62.0, 58.0, 54.0, 50.0, 46.0, 42.0, 38.0, 34.0, 31.0];
  static const _phoneSizes = [28.0, 25.0, 22.0, 19.0];

  final String text;

  @override
  Widget build(BuildContext context) => LayoutBuilder(
    builder: (context, size) {
      TextStyle style(double fontSize) => TextStyle(
        fontSize: fontSize,
        height: 1.35,
        fontWeight: FontWeight.w600,
        color: AppColors.ink,
      );
      final defaults = DefaultTextStyle.of(context).style;
      final phone = MediaQuery.sizeOf(context).shortestSide < 600;
      final sizes = [..._sizes, if (phone) ..._phoneSizes];
      final fitting = sizes.firstWhere((fontSize) {
        final painter = TextPainter(
          text: TextSpan(text: text, style: defaults.merge(style(fontSize))),
          textDirection: Directionality.of(context),
          textScaler: MediaQuery.textScalerOf(context),
        )..layout(maxWidth: size.maxWidth);
        final fits = painter.height <= size.maxHeight;
        painter.dispose();
        return fits;
      }, orElse: () => phone ? _phoneSizes.last : residentTextSize);
      return BalancedText(text, style: style(fitting));
    },
  );
}

/// The companion, and one word that says whether it is speaking or listening.
class _CompanionAndState extends StatelessWidget {
  const _CompanionAndState({
    required this.phase,
    required this.sounding,
    required this.dayPart,
  });

  final DayPart dayPart;
  final ConversationPhase phase;
  final ValueListenable<bool> sounding;

  @override
  Widget build(BuildContext context) {
    final texts = AppLocalizations.of(context);
    final (mood, word, color) = switch (phase) {
      ConversationPhase.starting => (CompanionMood.idle, '', null),
      ConversationPhase.speaking => (
        CompanionMood.speaking,
        texts.conversationSpeaking,
        AppColors.marigold,
      ),
      ConversationPhase.listening => (
        CompanionMood.listening,
        texts.conversationListening,
        AppColors.leaf,
      ),
      ConversationPhase.thinking => (
        CompanionMood.thinking,
        texts.conversationThinking,
        AppColors.sky,
      ),
      ConversationPhase.noMicrophone => (CompanionMood.asleep, '', null),
    };
    return Column(
      spacing: 18,
      children: [
        Expanded(
          child: SizedBox(
            width: double.infinity,
            child: Room(
              dayPart: dayPart,
              companion: Companion(mood: mood, sounding: sounding),
            ),
          ),
        ),
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 5),
          decoration: BoxDecoration(
            color: color,
            borderRadius: BorderRadius.circular(14),
          ),
          child: Text(
            word,
            textAlign: TextAlign.center,
            style: const TextStyle(
              fontSize: residentTextSize + 2,
              height: 1.2,
              fontWeight: FontWeight.w600,
              color: AppColors.ink,
            ),
          ),
        ),
      ],
    );
  }
}
