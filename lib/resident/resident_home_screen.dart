import 'package:flutter/material.dart';

import '../core/app_scope.dart';
import '../core/conversation/prepared_replies.dart';
import '../core/conversation/welcome_controller.dart';
import '../core/israel_time.dart';
import '../core/models.dart';
import '../core/theme.dart';
import '../l10n/gen/app_localizations.dart';
import 'balanced_text.dart';
import 'caregiver_called_screen.dart';
import 'companion.dart';
import 'companion_and_state.dart';
import 'conversation_screen.dart';
import 'fitting_text.dart';
import 'resident_widgets.dart';
import 'room.dart';
import 'topic_drawing.dart';

/// S-1: the screen a resident always comes back to (PRD 5).
class ResidentHomeScreen extends StatefulWidget {
  const ResidentHomeScreen({super.key, required this.residentId});

  static const route = '/resident-home';

  static Route<void> open(String residentId) => MaterialPageRoute(
    settings: const RouteSettings(name: route),
    builder: (_) => ResidentHomeScreen(residentId: residentId),
  );

  final String residentId;

  @override
  State<ResidentHomeScreen> createState() => _ResidentHomeScreenState();
}

class _ResidentHomeScreenState extends State<ResidentHomeScreen> {
  WelcomeController? _welcome;
  bool _opening = false;

  /// The companion speaks once, when the screen opens. Coming back from a
  /// conversation or a call doesn't create the screen again (HOME-13).
  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final scope = AppScope.read(context);
    final resident = scope.store.residentById(widget.residentId);
    if (_welcome != null || resident == null) return;
    _welcome = WelcomeController(
      resident: resident,
      store: scope.store,
      alerts: scope.alerts,
      speechIn: scope.speechIn,
      speechOut: scope.speechOut,
      showCall: (call) {
        if (mounted) openCaregiverCalled(context, resident, call: call);
      },
      openTopic: _open,
    )..start();
  }

  @override
  void dispose() {
    _welcome
      ?..close()
      ..dispose();
    super.dispose();
  }

  /// Opens one conversation, however many times a topic is tapped, and whether
  /// it was tapped or said (HOME-4, HOME-14).
  Future<void> _open(Topic topic, [String? sentence]) async {
    final resident = AppScope.read(context).store
        .residentById(widget.residentId);
    if (_opening || !mounted || resident == null) return;
    _opening = true;
    _welcome!.stop();
    final welcomed = _welcome!.takeOver(sentence);
    await Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) => ConversationScreen(
          resident: resident,
          topic: topic,
          welcomed: welcomed,
        ),
      ),
    );
    _opening = false;
  }

  @override
  Widget build(BuildContext context) {
    final scope = AppScope.of(context);
    final store = scope.store;
    final resident = store.residentById(widget.residentId);
    if (resident == null) return const Scaffold();
    final welcome = _welcome!;
    final ready = resident.hasValidConsent;
    final dayPart = IsraelTime.dayPart(store.now());
    return PopScope(
      // Quiet at once, before the screen has finished sliding away.
      onPopInvokedWithResult: (didPop, _) {
        if (didPop) welcome.close();
      },
      child: ResidentLanguageScope(
        language: resident.language,
        builder: (context) => ResidentFrame(
          resident: resident,
          onCall: welcome.stop,
          child: LayoutBuilder(
            builder: (context, size) {
              final texts = AppLocalizations.of(context);
              // The companion stands in the middle, above everything that can be
              // pressed, in the same place as in a conversation.
              final wide = size.maxWidth > size.maxHeight * 1.5;
              final phone = MediaQuery.sizeOf(context).shortestSide < 600;
              return Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                spacing: 14,
                children: [
                  SizedBox(
                    height:
                        size.maxHeight * (wide ? 0.46 : (phone ? 0.4 : 0.44)),
                    child: ready
                        ? ListenableBuilder(
                            listenable: welcome,
                            builder: (context, _) => CompanionAndState(
                              phase: welcome.phase,
                              sounding: scope.speechOut.sounding,
                              dayPart: dayPart,
                              onWake: welcome.start,
                              wakeWords: texts.touchToTalk(
                                resident.addressForm.name,
                              ),
                            ),
                          )
                        : Room(
                            dayPart: dayPart,
                            companion: const Companion(
                              mood: CompanionMood.asleep,
                            ),
                          ),
                  ),
                  // Always the same size, so the buttons never move.
                  SizedBox(
                    height: wide ? 92 : (phone ? 96 : 128),
                    child: ListenableBuilder(
                      listenable: welcome,
                      builder: (context, _) => Semantics(
                        liveRegion: true,
                        child: FittingText(
                          welcome.text.isNotEmpty
                              ? welcome.text
                              : PreparedReplies.greetingFor(
                                  texts,
                                  dayPart,
                                  resident.nameToUse,
                                ),
                          largest: 50,
                        ),
                      ),
                    ),
                  ),
                  Expanded(
                    child: ready ? _Topics(open: _open) : const _NotReady(),
                  ),
                ],
              );
            },
          ),
        ),
      ),
    );
  }
}

class _Topics extends StatelessWidget {
  const _Topics({required this.open});

  final void Function(Topic topic) open;

  @override
  Widget build(BuildContext context) {
    final texts = AppLocalizations.of(context);
    Widget button(Topic topic) {
      final (label, color) = switch (topic) {
        Topic.past => (texts.topicPast, AppColors.marigold),
        Topic.interests => (texts.topicInterests, AppColors.leaf),
        Topic.listening => (texts.topicListening, AppColors.sky),
        Topic.free => (texts.topicFree, AppColors.rose),
      };
      return Expanded(
        child: ResidentButton(
          drawing: TopicDrawing(topic),
          label: label,
          background: color,
          onTap: () => open(topic),
        ),
      );
    }

    Widget row(List<Topic> topics) => Expanded(
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: 14,
        children: [for (final topic in topics) button(topic)],
      ),
    );

    return LayoutBuilder(
      builder: (context, size) {
        final twoRows = size.maxWidth < size.maxHeight * 2.4;
        return Column(
          spacing: 14,
          children: twoRows
              ? [
                  row([Topic.past, Topic.interests]),
                  row([Topic.listening, Topic.free]),
                ]
              : [row(Topic.values)],
        );
      },
    );
  }
}

/// Shown instead of the topics when there is no valid consent (HOME-8).
class _NotReady extends StatelessWidget {
  const _NotReady();

  @override
  Widget build(BuildContext context) => Center(
    child: BalancedText(
      AppLocalizations.of(context).companionNotReady,
      style: const TextStyle(fontSize: 42, height: 1.35, color: AppColors.ink),
    ),
  );
}
