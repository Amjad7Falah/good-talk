import 'package:flutter/material.dart';

import '../core/app_scope.dart';
import '../core/israel_time.dart';
import '../core/models.dart';
import '../core/theme.dart';
import '../l10n/gen/app_localizations.dart';
import 'conversation_screen.dart';
import 'resident_widgets.dart';

/// S-1: the screen a resident always comes back to (PRD 5).
class ResidentHomeScreen extends StatelessWidget {
  const ResidentHomeScreen({super.key, required this.residentId});

  static const route = '/resident-home';

  static Route<void> open(String residentId) => MaterialPageRoute(
    settings: const RouteSettings(name: route),
    builder: (_) => ResidentHomeScreen(residentId: residentId),
  );

  final String residentId;

  @override
  Widget build(BuildContext context) {
    final store = AppScope.of(context).store;
    final resident = store.residentById(residentId);
    if (resident == null) return const Scaffold();
    return ResidentLanguageScope(
      language: resident.language,
      builder: (context) => ResidentFrame(
        resident: resident,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          spacing: 14,
          children: [
            _Greeting(resident: resident, now: store.now()),
            Expanded(
              child: resident.hasValidConsent
                  ? _Topics(resident: resident)
                  : const _NotReady(),
            ),
          ],
        ),
      ),
    );
  }
}

class _Greeting extends StatelessWidget {
  const _Greeting({required this.resident, required this.now});

  final Resident resident;
  final DateTime now;

  @override
  Widget build(BuildContext context) {
    final texts = AppLocalizations.of(context);
    final name = resident.nameToUse;
    return Text(
      switch (IsraelTime.dayPart(now)) {
        DayPart.morning => texts.greetingMorning(name),
        DayPart.afternoon => texts.greetingAfternoon(name),
        DayPart.evening => texts.greetingEvening(name),
        DayPart.night => texts.greetingNight(name),
      },
      textAlign: TextAlign.center,
      maxLines: 2,
      overflow: TextOverflow.ellipsis,
      style: const TextStyle(
        fontSize: 46,
        height: 1.2,
        fontWeight: FontWeight.w800,
        color: AppColors.ink,
      ),
    );
  }
}

class _Topics extends StatefulWidget {
  const _Topics({required this.resident});

  final Resident resident;

  @override
  State<_Topics> createState() => _TopicsState();
}

class _TopicsState extends State<_Topics> {
  bool _opening = false;

  /// Opens one conversation, however many times a topic is tapped (HOME-4).
  Future<void> _open(Topic topic) async {
    if (_opening) return;
    _opening = true;
    await Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) =>
            ConversationScreen(resident: widget.resident, topic: topic),
      ),
    );
    _opening = false;
  }

  @override
  Widget build(BuildContext context) {
    final texts = AppLocalizations.of(context);
    Widget button(Topic topic) {
      final (icon, label, color) = switch (topic) {
        Topic.past => (
          Icons.photo_album_rounded,
          texts.topicPast,
          AppColors.topicPast,
        ),
        Topic.interests => (
          Icons.local_florist_rounded,
          texts.topicInterests,
          AppColors.topicInterests,
        ),
        Topic.listening => (
          Icons.hearing_rounded,
          texts.topicListening,
          AppColors.topicListening,
        ),
        Topic.free => (
          Icons.chat_rounded,
          texts.topicFree,
          AppColors.topicFree,
        ),
      };
      return Expanded(
        child: ResidentButton(
          icon: icon,
          label: label,
          background: color,
          vertical: true,
          onTap: () => _open(topic),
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
        final twoRows = size.maxHeight >= residentButtonHeight * 2 + 14;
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
    child: Text(
      AppLocalizations.of(context).companionNotReady,
      textAlign: TextAlign.center,
      style: const TextStyle(fontSize: 34, height: 1.35, color: AppColors.ink),
    ),
  );
}
