import 'package:flutter/material.dart';

import '../core/theme.dart';

/// What the companion says, in a bubble that points at it: up when the
/// companion is above, or to the start when it is beside the bubble.
class SpeechBubble extends StatelessWidget {
  const SpeechBubble({super.key, required this.child, this.beside = false});

  static const _tail = 22.0;

  final Widget child;
  final bool beside;

  /// The space the bubble itself takes around the words.
  static EdgeInsetsDirectional paddingFor({required bool beside}) =>
      EdgeInsetsDirectional.fromSTEB(
        beside ? 48 + _tail : 26,
        beside ? 14 : 14 + _tail,
        beside ? 48 : 26,
        16,
      );

  @override
  Widget build(BuildContext context) => CustomPaint(
    painter: _BubblePainter(
      beside: beside,
      direction: Directionality.of(context),
    ),
    child: Padding(
      padding: paddingFor(beside: beside),
      child: child,
    ),
  );
}

class _BubblePainter extends CustomPainter {
  const _BubblePainter({required this.beside, required this.direction});

  final bool beside;
  final TextDirection direction;

  @override
  void paint(Canvas canvas, Size size) {
    const tail = SpeechBubble._tail;
    const radius = Radius.circular(30);
    if (beside && direction == TextDirection.rtl) {
      canvas
        ..translate(size.width, 0)
        ..scale(-1, 1);
    }
    final paint = Paint()..color = AppColors.surface;
    final middle = beside ? size.height / 2 : size.width / 2;
    final tip = Path();
    if (beside) {
      tip
        ..moveTo(tail + 4, middle - 18)
        ..quadraticBezierTo(tail * 0.6, middle, 0, middle + 4)
        ..quadraticBezierTo(tail * 0.8, middle + 14, tail + 4, middle + 16);
    } else {
      tip
        ..moveTo(middle - 20, tail + 4)
        ..quadraticBezierTo(middle - 2, tail * 0.6, middle + 4, 0)
        ..quadraticBezierTo(middle + 12, tail * 0.8, middle + 18, tail + 4);
    }
    canvas
      ..drawRRect(
        RRect.fromLTRBR(
          beside ? tail : 0,
          beside ? 0 : tail,
          size.width,
          size.height,
          radius,
        ),
        paint,
      )
      ..drawPath(tip, paint);
  }

  @override
  bool shouldRepaint(_BubblePainter oldDelegate) =>
      oldDelegate.beside != beside || oldDelegate.direction != direction;
}
