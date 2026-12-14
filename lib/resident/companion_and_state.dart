import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';

import '../core/conversation/conversation_controller.dart';
import '../core/israel_time.dart';
import '../core/theme.dart';
import '../l10n/gen/app_localizations.dart';
import 'companion.dart';
import 'room.dart';

/// The companion, and one word that says whether it is speaking or listening.
/// While it is quiet, a touch makes it speak (HOME-16).
class CompanionAndState extends StatelessWidget {
  const CompanionAndState({
    super.key,
    required this.phase,
    required this.sounding,
    required this.dayPart,
    this.onWake,
    this.wakeWords = '',
  });

  final DayPart dayPart;

  /// Null while the companion is quiet.
  final ConversationPhase? phase;
  final ValueListenable<bool> sounding;
  final VoidCallback? onWake;
  final String wakeWords;

  @override
  Widget build(BuildContext context) {
    final texts = AppLocalizations.of(context);
    final (mood, word, color) = switch (phase) {
      null => (CompanionMood.idle, wakeWords, AppColors.surface),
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
    final view = Column(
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
    if (phase != null || onWake == null) return view;
    return Semantics(
      button: true,
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: onWake,
        child: view,
      ),
    );
  }
}
