import 'package:flutter/material.dart';

import '../core/app_scope.dart';
import '../core/conversation/conversation_controller.dart';
import '../core/israel_time.dart';
import '../core/models.dart';
import '../core/theme.dart';
import '../l10n/gen/app_localizations.dart';
import 'caregiver_called_screen.dart';
import 'companion_and_state.dart';
import 'fitting_text.dart';
import 'resident_widgets.dart';
import 'speech_bubble.dart';

/// S-2: a spoken conversation about one topic (PRD 1).
class ConversationScreen extends StatefulWidget {
  const ConversationScreen({
    super.key,
    required this.resident,
    required this.topic,
    this.welcomed,
  });

  final Resident resident;
  final Topic topic;

  /// What was said on the home screen just before, so it isn't said again.
  final Welcomed? welcomed;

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
      welcomed: widget.welcomed,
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
          child: FittingText(
            noMicrophone ? texts.microphoneOff : controller.text,
          ),
        ),
      ),
    );
    final companion = CompanionAndState(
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
