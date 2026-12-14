import 'package:flutter/material.dart';

import '../core/app_scope.dart';
import '../core/conversation/conversation_controller.dart';
import '../core/models.dart';
import '../core/theme.dart';
import '../l10n/gen/app_localizations.dart';
import 'caregiver_called_screen.dart';
import 'resident_widgets.dart';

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
      background: AppColors.topicFree,
      onTap: controller.sayGoodbye,
    );
    final sentence = Center(
      child: Semantics(
        liveRegion: true,
        child: _FittingText(
          noMicrophone ? texts.microphoneOff : controller.text,
        ),
      ),
    );
    return LayoutBuilder(
      builder: (context, size) {
        // Wide screens: the circle and Goodbye beside the sentence.
        final wide = size.maxWidth > size.maxHeight * 1.5;
        final circle = _Circle(phase: phase, size: wide ? 150 : 190);
        if (wide) {
          return Row(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            spacing: 24,
            children: [
              SizedBox(
                width: 260,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  spacing: 14,
                  children: [
                    Expanded(child: FittedBox(child: circle)),
                    SizedBox(height: residentButtonHeight, child: goodbye),
                  ],
                ),
              ),
              Expanded(child: sentence),
            ],
          );
        }
        return Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          spacing: 14,
          children: [
            SizedBox(
              height: size.maxHeight * 0.36,
              child: FittedBox(fit: BoxFit.scaleDown, child: circle),
            ),
            Expanded(child: sentence),
            SizedBox(height: residentButtonHeight, child: goodbye),
          ],
        );
      },
    );
  }
}

/// The sentence in the largest size that fits, never below the smallest text a
/// resident may see (NFR-7).
class _FittingText extends StatelessWidget {
  const _FittingText(this.text);

  static const _sizes = [46.0, 42.0, 38.0, 34.0, 31.0];

  final String text;

  @override
  Widget build(BuildContext context) => LayoutBuilder(
    builder: (context, size) {
      TextStyle style(double fontSize) => TextStyle(
        fontSize: fontSize,
        height: 1.35,
        fontWeight: FontWeight.w700,
        color: AppColors.ink,
      );
      final defaults = DefaultTextStyle.of(context).style;
      final fitting = _sizes.firstWhere((fontSize) {
        final painter = TextPainter(
          text: TextSpan(text: text, style: defaults.merge(style(fontSize))),
          textDirection: Directionality.of(context),
          textScaler: MediaQuery.textScalerOf(context),
        )..layout(maxWidth: size.maxWidth);
        final fits = painter.height <= size.maxHeight;
        painter.dispose();
        return fits;
      }, orElse: () => residentTextSize);
      return Text(text, textAlign: TextAlign.center, style: style(fitting));
    },
  );
}

/// Shows in shape, color and one word whether the companion is speaking or
/// listening.
class _Circle extends StatelessWidget {
  const _Circle({required this.phase, required this.size});

  final ConversationPhase phase;
  final double size;

  @override
  Widget build(BuildContext context) {
    final texts = AppLocalizations.of(context);
    final (icon, word, fill, ink) = switch (phase) {
      ConversationPhase.listening => (
        Icons.mic_rounded,
        texts.conversationListening,
        AppColors.topicInterests,
        AppColors.ink,
      ),
      ConversationPhase.noMicrophone => (
        Icons.mic_off_rounded,
        '',
        AppColors.helpTint,
        AppColors.help,
      ),
      ConversationPhase.thinking => (
        Icons.more_horiz_rounded,
        texts.conversationThinking,
        AppColors.primary,
        Colors.white,
      ),
      ConversationPhase.starting || ConversationPhase.speaking => (
        Icons.graphic_eq_rounded,
        phase == ConversationPhase.starting ? '' : texts.conversationSpeaking,
        AppColors.primary,
        Colors.white,
      ),
    };
    return Column(
      mainAxisSize: MainAxisSize.min,
      spacing: 8,
      children: [
        Container(
          width: size,
          height: size,
          decoration: BoxDecoration(color: fill, shape: BoxShape.circle),
          child: Icon(icon, size: size * 0.55, color: ink),
        ),
        Text(
          word,
          style: const TextStyle(
            fontSize: 34,
            fontWeight: FontWeight.w700,
            color: AppColors.ink,
          ),
        ),
      ],
    );
  }
}
