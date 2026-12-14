import 'dart:math';

import 'package:flutter/material.dart';

import '../core/models.dart';
import '../core/theme.dart';

/// What is happening with a call, as a drawing: the button beside the bed, the
/// staff's list, a caregiver at the door, and a call that is done. The sentence
/// below it says the same.
class CallDrawing extends StatelessWidget {
  const CallDrawing(this.status, {super.key});

  final AlertStatus status;

  @override
  Widget build(BuildContext context) => ExcludeSemantics(
    child: FittedBox(
      child: CustomPaint(
        size: const Size(240, 200),
        painter: _CallPainter(status),
      ),
    ),
  );
}

class _CallPainter extends CustomPainter {
  const _CallPainter(this.status);

  static const _teal = AppColors.primary;
  static const _skin = Color(0xFFE9B48E);
  static const _wood = Color(0xFFDD9F22);

  final AlertStatus status;

  Paint _fill(Color color) => Paint()..color = color;

  Paint _line(Color color, double width) => Paint()
    ..color = color
    ..style = PaintingStyle.stroke
    ..strokeWidth = width
    ..strokeCap = StrokeCap.round
    ..strokeJoin = StrokeJoin.round;

  RRect _box(double l, double t, double r, double b, double radius) =>
      RRect.fromLTRBR(l, t, r, b, Radius.circular(radius));

  @override
  void paint(Canvas canvas, Size size) => switch (status) {
    AlertStatus.pending => _bedsideButton(canvas),
    AlertStatus.sent => _list(canvas),
    AlertStatus.acknowledged => _caregiver(canvas),
    AlertStatus.handled => _done(canvas),
  };

  void _bedsideButton(Canvas canvas) {
    canvas
      // The cord, up to the wall.
      ..drawPath(
        Path()
          ..moveTo(120, 60)
          ..cubicTo(120, 20, 178, 46, 178, -4),
        _line(_teal, 7),
      )
      ..drawRRect(_box(68, 50, 172, 196, 34), _fill(const Color(0xFFD9B9B9)))
      ..drawRRect(_box(68, 44, 172, 189, 34), _fill(Colors.white))
      ..drawCircle(const Offset(120, 104), 37, _fill(const Color(0xFF6B0C21)))
      ..drawCircle(const Offset(120, 98), 37, _fill(AppColors.help));
    _bell(canvas, const Offset(120, 97), 0.82, Colors.white);
    for (final y in [154.0, 166.0]) {
      canvas.drawLine(
        Offset(102, y),
        Offset(138, y),
        _line(const Color(0xFFD9B9B9), 4),
      );
    }
    for (final (x, side) in [(50.0, pi), (190.0, 0.0)]) {
      for (var i = 0; i < 2; i++) {
        canvas.drawArc(
          Rect.fromCircle(
            center: Offset(x + (side == 0 ? -10 : 10), 98),
            radius: 16 + i * 15,
          ),
          side - 0.6,
          1.2,
          false,
          _line(AppColors.help, 6),
        );
      }
    }
  }

  void _bell(Canvas canvas, Offset center, double scale, Color color) {
    canvas
      ..save()
      ..translate(center.dx, center.dy)
      ..scale(scale)
      ..drawPath(
        Path()
          ..moveTo(-24, 14)
          ..cubicTo(-14, 6, -20, -22, 0, -22)
          ..cubicTo(20, -22, 14, 6, 24, 14)
          ..close(),
        _line(color, 4),
      )
      ..drawPath(
        Path()
          ..moveTo(-24, 14)
          ..cubicTo(-14, 6, -20, -22, 0, -22)
          ..cubicTo(20, -22, 14, 6, 24, 14)
          ..close(),
        _fill(color),
      )
      ..drawCircle(const Offset(0, -25), 4.5, _fill(color))
      ..drawCircle(const Offset(0, 22), 6, _fill(color))
      ..restore();
  }

  void _list(Canvas canvas) {
    canvas
      ..drawRRect(_box(48, 20, 192, 200, 18), _fill(const Color(0xFFB97F13)))
      ..drawRRect(_box(48, 14, 192, 193, 18), _fill(_wood))
      ..drawRRect(_box(60, 30, 180, 182, 6), _fill(Colors.white))
      ..drawRRect(_box(92, 4, 148, 34, 10), _fill(_teal))
      ..drawCircle(const Offset(120, 14), 5, _fill(_wood))
      // The resident's call, first on the list.
      ..drawRRect(_box(50, 48, 190, 100, 14), _fill(AppColors.help));
    _bell(canvas, const Offset(162, 73), 0.62, Colors.white);
    canvas
      ..drawLine(
        const Offset(68, 66),
        const Offset(134, 66),
        _line(Colors.white, 7),
      )
      ..drawLine(
        const Offset(92, 82),
        const Offset(134, 82),
        _line(Colors.white, 7),
      );
    for (final (y, end) in [(122.0, 84.0), (143.0, 100.0), (164.0, 90.0)]) {
      canvas
        ..drawCircle(Offset(164, y), 6, _fill(AppColors.line))
        ..drawLine(Offset(end, y), Offset(146, y), _line(AppColors.line, 7));
    }
  }

  void _caregiver(Canvas canvas) {
    final doorway = _box(66, 8, 174, 194, 6);
    canvas
      ..drawRRect(_box(54, -4, 186, 194, 10), _fill(Colors.white))
      ..drawRRect(doorway, _fill(const Color(0xFFFCE6AE)))
      // The open door.
      ..drawPath(
        Path()
          ..moveTo(174, 8)
          ..lineTo(212, 24)
          ..lineTo(212, 208)
          ..lineTo(174, 194)
          ..close(),
        _fill(const Color(0xFF2F7A74)),
      )
      ..drawCircle(const Offset(183, 112), 4.5, _fill(AppColors.marigold))
      ..drawOval(
        const Rect.fromLTRB(70, 186, 162, 202),
        _fill(AppColors.ink.withValues(alpha: 0.16)),
      )
      // Legs.
      ..drawLine(
        const Offset(107, 150),
        const Offset(105, 188),
        _line(AppColors.ink, 15),
      )
      ..drawLine(
        const Offset(127, 150),
        const Offset(130, 188),
        _line(AppColors.ink, 15),
      )
      // The arm that waves hello.
      ..drawPath(
        Path()
          ..moveTo(94, 98)
          ..quadraticBezierTo(66, 100, 62, 66),
        _line(_teal, 15),
      )
      ..drawCircle(const Offset(61, 56), 9.5, _fill(_skin))
      ..drawPath(
        Path()
          ..moveTo(141, 98)
          ..quadraticBezierTo(156, 116, 148, 140),
        _line(_teal, 15),
      )
      ..drawCircle(const Offset(147, 147), 8.5, _fill(_skin))
      ..drawPath(
        Path()
          ..moveTo(88, 164)
          ..cubicTo(90, 120, 84, 84, 106, 82)
          ..lineTo(130, 82)
          ..cubicTo(152, 84, 146, 120, 148, 164)
          ..close(),
        _fill(_teal),
      )
      ..drawPath(
        Path()
          ..moveTo(107, 81)
          ..lineTo(118, 97)
          ..lineTo(129, 81)
          ..close(),
        _fill(_skin),
      )
      ..drawRRect(_box(124, 106, 140, 118, 3), _fill(Colors.white))
      // Head and hair.
      ..drawCircle(const Offset(118, 48), 27, _fill(const Color(0xFF5A3A2A)))
      ..drawRRect(_box(110, 66, 126, 88, 8), _fill(_skin))
      ..drawOval(const Rect.fromLTRB(98, 31, 138, 77), _fill(_skin))
      ..drawPath(
        Path()
          ..moveTo(95, 50)
          ..quadraticBezierTo(98, 26, 120, 27)
          ..quadraticBezierTo(140, 28, 141, 50)
          ..quadraticBezierTo(128, 48, 121, 37)
          ..quadraticBezierTo(112, 48, 95, 50),
        _fill(const Color(0xFF5A3A2A)),
      )
      ..drawCircle(const Offset(110, 55), 2.6, _fill(AppColors.ink))
      ..drawCircle(const Offset(126, 55), 2.6, _fill(AppColors.ink))
      ..drawPath(
        Path()
          ..moveTo(110, 64)
          ..quadraticBezierTo(118, 71, 126, 64),
        _line(const Color(0xFF8E3B33), 2.8),
      );
  }

  void _done(Canvas canvas) {
    canvas
      ..drawCircle(const Offset(120, 106), 88, _fill(const Color(0xFF6FA262)))
      ..drawCircle(const Offset(120, 98), 88, _fill(AppColors.leaf))
      ..drawPath(
        Path()
          ..moveTo(78, 100)
          ..lineTo(108, 130)
          ..lineTo(164, 68),
        _line(_teal, 19),
      );
  }

  @override
  bool shouldRepaint(_CallPainter oldDelegate) => oldDelegate.status != status;
}
