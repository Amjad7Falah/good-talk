import 'dart:math';

import 'package:flutter/material.dart';

import '../core/app_scope.dart';
import '../core/app_store.dart';
import '../core/key_button.dart';
import '../core/models.dart';
import '../core/theme.dart';
import '../l10n/gen/app_localizations.dart';
import '../start/demo_button.dart';
import 'caregiver_called_screen.dart';

/// Shows everything inside it in the resident's language and text direction,
/// whatever the language of the staff screens is (HOME-9).
class ResidentLanguageScope extends StatelessWidget {
  const ResidentLanguageScope({
    super.key,
    required this.language,
    required this.builder,
  });

  final ResidentLanguage language;
  final WidgetBuilder builder;

  @override
  Widget build(BuildContext context) => Localizations.override(
    context: context,
    locale: Locale(language.code),
    child: Builder(builder: builder),
  );
}

/// A large button with a picture and words, pressed with a single tap (NFR-7).
/// With a [drawing] instead of an [icon], the drawing fills the free space.
class ResidentButton extends StatelessWidget {
  const ResidentButton({
    super.key,
    this.icon,
    this.drawing,
    required this.label,
    required this.onTap,
    this.background = AppColors.surface,
    this.foreground = AppColors.ink,
  }) : assert((icon == null) != (drawing == null));

  final IconData? icon;
  final Widget? drawing;
  final String label;
  final VoidCallback onTap;
  final Color background;
  final Color foreground;

  @override
  Widget build(BuildContext context) {
    final text = Text(
      label,
      textAlign: TextAlign.center,
      style: TextStyle(
        fontSize: residentTextSize + 4,
        fontWeight: FontWeight.w600,
        height: 1.15,
        color: foreground,
      ),
    );
    return KeyButton(
      color: background,
      onTap: onTap,
      child: Padding(
        padding: const EdgeInsets.all(12),
        child: LayoutBuilder(
          builder: (context, size) {
            if (drawing case final drawing?) {
              // Low buttons have the words beside the drawing.
              final low = size.maxWidth > size.maxHeight * 1.7;
              return low
                  ? Row(
                      spacing: 14,
                      children: [
                        SizedBox(
                          width: size.maxWidth * 0.4,
                          height: size.maxHeight,
                          child: drawing,
                        ),
                        Expanded(child: Center(child: text)),
                      ],
                    )
                  : Column(
                      spacing: 10,
                      children: [
                        Expanded(
                          child: FractionallySizedBox(
                            widthFactor: 0.74,
                            child: drawing,
                          ),
                        ),
                        // Shrinks only on phones, like the labels below.
                        ConstrainedBox(
                          constraints: BoxConstraints(
                            maxHeight: size.maxHeight * 0.65,
                          ),
                          child: FittedBox(
                            fit: BoxFit.scaleDown,
                            child: ConstrainedBox(
                              constraints: BoxConstraints(
                                maxWidth: size.maxWidth,
                              ),
                              child: text,
                            ),
                          ),
                        ),
                      ],
                    );
            }
            final picture = Icon(icon, size: 44, color: foreground);
            return Center(
              // Long labels wrap. They shrink only on screens smaller than the
              // tablets this is designed for.
              child: FittedBox(
                fit: BoxFit.scaleDown,
                child: size.maxWidth < 170
                    ? Column(children: [picture, text])
                    : ConstrainedBox(
                        constraints: BoxConstraints(maxWidth: size.maxWidth),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          spacing: 16,
                          children: [
                            picture,
                            Flexible(child: text),
                          ],
                        ),
                      ),
              ),
            );
          },
        ),
      ),
    );
  }
}

/// The frame of the home and conversation screens. "Call a caregiver" and the
/// volume buttons are always in the same place at the bottom (CALL-1).
class ResidentFrame extends StatelessWidget {
  const ResidentFrame({
    super.key,
    required this.resident,
    required this.child,
    this.onCall,
    this.onReturn,
  });

  final Resident resident;

  /// Before S-3 opens after a tap on "Call a caregiver", and after it closes.
  final VoidCallback? onCall;
  final VoidCallback? onReturn;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final texts = AppLocalizations.of(context);
    final store = AppScope.of(context).store;
    return Scaffold(
      body: SafeArea(
        child: LayoutBuilder(
          builder: (context, size) {
            final button = min(
              residentButtonHeightOf(context),
              size.maxHeight * 0.2,
            );
            return Padding(
              padding: const EdgeInsetsDirectional.fromSTEB(20, 4, 20, 20),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                spacing: 14,
                children: [
                  const Align(
                    alignment: AlignmentDirectional.topEnd,
                    child: DemoButton(),
                  ),
                  Expanded(child: child),
                  SizedBox(
                    height: button,
                    child: CallCaregiverButton(
                      resident: resident,
                      onCall: onCall,
                      onReturn: onReturn,
                    ),
                  ),
                  SizedBox(
                    height: button,
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      spacing: 14,
                      children: [
                        Expanded(
                          flex: 3,
                          child: ResidentButton(
                            icon: Icons.volume_down_rounded,
                            label: texts.volumeDown,
                            onTap: () => store.changeVolume(-1),
                          ),
                        ),
                        Expanded(
                          flex: 2,
                          child: _VolumeLevel(step: store.volumeStep),
                        ),
                        Expanded(
                          flex: 3,
                          child: ResidentButton(
                            icon: Icons.volume_up_rounded,
                            label: texts.volumeUp,
                            onTap: () => store.changeVolume(1),
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            );
          },
        ),
      ),
    );
  }
}

class _VolumeLevel extends StatelessWidget {
  const _VolumeLevel({required this.step});

  final int step;

  @override
  Widget build(BuildContext context) => Semantics(
    label: AppLocalizations.of(context).volumeLevel(step),
    child: FittedBox(
      fit: BoxFit.scaleDown,
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.end,
        spacing: 8,
        children: [
          for (var bar = 1; bar <= AppStore.maxVolumeStep; bar++)
            Container(
              width: 18,
              height: 20.0 + bar * 10,
              decoration: BoxDecoration(
                color: bar <= step ? AppColors.primary : null,
                border: Border.all(color: AppColors.primary, width: 2.5),
                borderRadius: BorderRadius.circular(9),
              ),
            ),
        ],
      ),
    ),
  );
}

/// Calls for help with one tap, then shows what is happening with the call
/// (CALL-2). It depends on neither speech nor consent.
class CallCaregiverButton extends StatefulWidget {
  const CallCaregiverButton({
    super.key,
    required this.resident,
    this.onCall,
    this.onReturn,
  });

  final Resident resident;
  final VoidCallback? onCall;
  final VoidCallback? onReturn;

  @override
  State<CallCaregiverButton> createState() => _CallCaregiverButtonState();
}

class _CallCaregiverButtonState extends State<CallCaregiverButton> {
  bool _opening = false;

  Future<void> _call() async {
    if (_opening) return;
    _opening = true;
    widget.onCall?.call();
    try {
      await openCaregiverCalled(context, widget.resident);
    } finally {
      _opening = false;
      if (mounted) widget.onReturn?.call();
    }
  }

  @override
  Widget build(BuildContext context) => ResidentButton(
    icon: Icons.notifications_active_rounded,
    label: AppLocalizations.of(context).callCaregiver,
    background: AppColors.help,
    foreground: Colors.white,
    onTap: _call,
  );
}
