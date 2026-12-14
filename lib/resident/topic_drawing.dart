import 'dart:math';

import 'package:flutter/material.dart';

import '../core/models.dart';
import '../core/theme.dart';

/// A small drawing for each topic: photos, a flower pot, a glass of tea and two
/// speech bubbles. The words beside it say the same.
class TopicDrawing extends StatelessWidget {
  const TopicDrawing(this.topic, {super.key});

  final Topic topic;

  @override
  Widget build(BuildContext context) => ExcludeSemantics(
    child: FittedBox(
      child: CustomPaint(
        size: const Size(140, 120),
        painter: _TopicPainter(topic),
      ),
    ),
  );
}

class _TopicPainter extends CustomPainter {
  const _TopicPainter(this.topic);

  static const _ink = AppColors.ink;
  static const _teal = AppColors.primary;
  static const _red = Color(0xFFC6453F);
  static const _green = Color(0xFF3E7F4B);
  static const _orange = Color(0xFFE08A2B);

  final Topic topic;

  Paint _fill(Color color) => Paint()..color = color;

  Paint _line(Color color, double width) => Paint()
    ..color = color
    ..style = PaintingStyle.stroke
    ..strokeWidth = width
    ..strokeCap = StrokeCap.round
    ..strokeJoin = StrokeJoin.round;

  @override
  void paint(Canvas canvas, Size size) => switch (topic) {
    Topic.past => _photos(canvas),
    Topic.interests => _flowers(canvas),
    Topic.listening => _tea(canvas),
    Topic.free => _bubbles(canvas),
  };

  void _photos(Canvas canvas) {
    void photo(Offset center, double angle, void Function() picture) {
      canvas
        ..save()
        ..translate(center.dx, center.dy)
        ..rotate(angle)
        ..drawRect(
          const Rect.fromLTRB(-37, -38, 41, 46),
          _fill(_ink.withValues(alpha: 0.22)),
        )
        ..drawRect(const Rect.fromLTRB(-39, -42, 39, 42), _fill(Colors.white))
        ..clipRect(const Rect.fromLTRB(-32, -35, 32, 24));
      picture();
      canvas.restore();
    }

    photo(const Offset(46, 58), -0.2, () {
      canvas
        ..drawPaint(_fill(AppColors.rose))
        ..drawCircle(const Offset(-8, 2), 11, _fill(_teal))
        ..drawOval(const Rect.fromLTRB(-28, 14, 12, 50), _fill(_teal));
    });
    photo(const Offset(92, 62), 0.1, () {
      canvas
        ..drawPaint(_fill(AppColors.sky))
        ..drawCircle(const Offset(17, -20), 8, _fill(AppColors.marigold))
        ..drawOval(const Rect.fromLTRB(-58, 0, 22, 60), _fill(_green))
        ..drawOval(const Rect.fromLTRB(-8, 8, 70, 60), _fill(AppColors.leaf))
        ..drawRect(const Rect.fromLTRB(-18, -6, 6, 13), _fill(Colors.white))
        ..drawPath(
          Path()
            ..moveTo(-23, -5)
            ..lineTo(-6, -20)
            ..lineTo(11, -5)
            ..close(),
          _fill(_red),
        )
        ..drawRect(const Rect.fromLTRB(-9, 2, -2, 13), _fill(_teal));
    });
  }

  void _flowers(Canvas canvas) {
    void stem(double x, double y, double bend) => canvas.drawPath(
      Path()
        ..moveTo(70, 84)
        ..quadraticBezierTo(bend, 62, x, y),
      _line(_green, 4.5),
    );
    void leaf(Offset at, double angle) {
      canvas
        ..save()
        ..translate(at.dx, at.dy)
        ..rotate(angle)
        ..drawPath(
          Path()
            ..quadraticBezierTo(12, -11, 27, 0)
            ..quadraticBezierTo(12, 11, 0, 0),
          _fill(_green),
        )
        ..restore();
    }

    void flower(Offset at, double radius, Color petals, Color middle) {
      for (var i = 0; i < 6; i++) {
        final angle = i * pi / 3 + 0.3;
        canvas.drawCircle(
          at + Offset(cos(angle), sin(angle)) * radius,
          radius * 0.68,
          _fill(petals),
        );
      }
      canvas.drawCircle(at, radius * 0.62, _fill(middle));
    }

    stem(38, 44, 64);
    stem(71, 24, 70);
    stem(104, 46, 76);
    leaf(const Offset(68, 76), -2.5);
    leaf(const Offset(72, 74), -0.55);
    flower(const Offset(38, 42), 12, _red, AppColors.marigold);
    flower(const Offset(71, 22), 14, Colors.white, _orange);
    flower(const Offset(104, 44), 12, AppColors.marigold, _red);
    canvas
      ..drawPath(
        Path()
          ..moveTo(44, 86)
          ..lineTo(96, 86)
          ..lineTo(89, 118)
          ..lineTo(51, 118)
          ..close(),
        _fill(_teal),
      )
      ..drawRRect(
        RRect.fromLTRBR(39, 79, 101, 91, const Radius.circular(4)),
        _fill(_ink),
      );
  }

  void _tea(Canvas canvas) {
    for (final (x, top) in [(56.0, 8.0), (72.0, 2.0), (88.0, 8.0)]) {
      canvas.drawPath(
        Path()
          ..moveTo(x, top + 24)
          ..cubicTo(x - 9, top + 17, x + 9, top + 9, x, top),
        _line(Colors.white, 4.5),
      );
    }
    final glass = Path()
      ..moveTo(45, 36)
      ..lineTo(99, 36)
      ..cubicTo(97, 62, 99, 78, 91, 104)
      ..lineTo(53, 104)
      ..cubicTo(45, 78, 47, 62, 45, 36)
      ..close();
    canvas
      ..drawArc(
        const Rect.fromLTRB(80, 50, 120, 86),
        -pi / 2,
        pi,
        false,
        _line(_teal, 6),
      )
      ..drawOval(const Rect.fromLTRB(26, 99, 118, 117), _fill(_teal))
      ..drawOval(const Rect.fromLTRB(34, 98, 110, 110), _fill(Colors.white))
      ..drawPath(glass, _fill(Colors.white))
      ..save()
      ..clipPath(glass)
      ..drawRect(const Rect.fromLTRB(50, 48, 94, 99), _fill(_orange))
      ..drawRect(const Rect.fromLTRB(57, 54, 63, 94), _fill(AppColors.marigold))
      ..restore();
    // Mint.
    for (final (x, y, angle) in [(70.0, 50.0, -0.5), (74.0, 51.0, -2.3)]) {
      canvas
        ..save()
        ..translate(x, y)
        ..rotate(angle)
        ..drawPath(
          Path()
            ..quadraticBezierTo(11, -10, 24, 0)
            ..quadraticBezierTo(11, 10, 0, 0),
          _fill(_green),
        )
        ..restore();
    }
  }

  void _bubbles(Canvas canvas) {
    void bubble(Rect box, List<Offset> tail, Color color) => canvas
      ..drawRRect(
        RRect.fromRectAndRadius(box, const Radius.circular(22)),
        _fill(color),
      )
      ..drawPath(Path()..addPolygon(tail, true), _fill(color));

    bubble(const Rect.fromLTRB(8, 10, 90, 66), const [
      Offset(22, 54),
      Offset(18, 84),
      Offset(48, 62),
    ], _teal);
    bubble(const Rect.fromLTRB(50, 46, 132, 100), const [
      Offset(118, 88),
      Offset(123, 117),
      Offset(92, 96),
    ], Colors.white);
    for (final x in [73.0, 91.0, 109.0]) {
      canvas.drawCircle(Offset(x, 73), 5, _fill(_red));
    }
    canvas.drawPath(
      Path()
        ..moveTo(26, 34)
        ..lineTo(70, 34),
      _line(AppColors.marigold, 5),
    );
  }

  @override
  bool shouldRepaint(_TopicPainter oldDelegate) => oldDelegate.topic != topic;
}
