import 'package:flutter/material.dart';

import 'theme.dart';

/// A button shaped like the key of an old radio: it stands up from the screen
/// and sinks while it is pressed, so it is clear what can be pressed.
class KeyButton extends StatefulWidget {
  const KeyButton({
    super.key,
    required this.onTap,
    required this.child,
    this.color = AppColors.surface,
    this.depth = 7,
    this.radius = 20,
  });

  final VoidCallback onTap;
  final Widget child;
  final Color color;
  final double depth;
  final double radius;

  @override
  State<KeyButton> createState() => _KeyButtonState();
}

class _KeyButtonState extends State<KeyButton> {
  bool _pressed = false;
  bool _focused = false;

  @override
  Widget build(BuildContext context) {
    final radius = BorderRadius.circular(widget.radius);
    final sunk = _pressed ? widget.depth * 0.75 : 0.0;
    final keyboard =
        FocusManager.instance.highlightMode == FocusHighlightMode.traditional;
    return Semantics(
      button: true,
      child: Material(
        type: MaterialType.transparency,
        child: InkWell(
          onTap: widget.onTap,
          onHighlightChanged: (pressed) => setState(() => _pressed = pressed),
          onFocusChange: (focused) => setState(() => _focused = focused),
          borderRadius: radius,
          splashFactory: NoSplash.splashFactory,
          overlayColor: const WidgetStatePropertyAll(Colors.transparent),
          child: AnimatedContainer(
            duration: MediaQuery.disableAnimationsOf(context)
                ? Duration.zero
                : const Duration(milliseconds: 110),
            curve: Curves.easeOutCubic,
            padding: EdgeInsets.only(top: sunk, bottom: widget.depth - sunk),
            foregroundDecoration: _focused && keyboard
                ? BoxDecoration(
                    borderRadius: radius,
                    border: Border.all(color: AppColors.ink, width: 4),
                  )
                : null,
            child: DecoratedBox(
              decoration: BoxDecoration(
                color: widget.color,
                borderRadius: radius,
                boxShadow: [
                  // The side of the key: solid, without blur.
                  BoxShadow(
                    color: Color.lerp(
                      widget.color,
                      AppColors.ink,
                      widget.color == AppColors.surface ? 0.3 : 0.42,
                    )!,
                    offset: Offset(0, widget.depth - sunk),
                  ),
                ],
              ),
              child: widget.child,
            ),
          ),
        ),
      ),
    );
  }
}
