import 'dart:math';

import 'package:flutter/material.dart';

import '../core/israel_time.dart';
import '../core/theme.dart';

/// The companion on a windowsill, with the hills of the Galilee behind it. The
/// sky shows the real time of day, like a window in the resident's own room.
///
/// The sill and the lower half of the wall reach the edges of the screen, past
/// the space of this widget. So it comes first among its neighbors, which are
/// then drawn on the wall, and the screen around it is a [RoomScaffold].
class Room extends StatelessWidget {
  const Room({
    super.key,
    required this.dayPart,
    required this.companion,
    this.companionShare = 0.86,
  });

  final DayPart dayPart;
  final Widget companion;

  /// How much of the window's height the companion takes.
  final double companionShare;

  @override
  Widget build(BuildContext context) => CustomPaint(
    painter: RoomPainter(dayPart),
    child: Align(
      alignment: Alignment.bottomCenter,
      child: FractionallySizedBox(
        heightFactor: companionShare,
        child: Align(alignment: Alignment.bottomCenter, child: companion),
      ),
    ),
  );
}

/// A screen with a wall, cut at its edges while it slides in and out.
class RoomScaffold extends StatelessWidget {
  const RoomScaffold({super.key, required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) => Scaffold(
    body: ClipRect(child: SafeArea(child: child)),
  );
}

class RoomPainter extends CustomPainter {
  const RoomPainter(this.dayPart);

  /// The part of the height that the top of the sill takes.
  static const _sillDepth = 0.075;
  static const _sillFront = 9.0;
  static const _far = 4000.0;

  static const _frame = Color(0xFFFFFFFF);
  static const _frameShade = Color(0xFFB4C9BE);
  static const _roof = Color(0xFFC6453F);

  final DayPart dayPart;

  @override
  void paint(Canvas canvas, Size size) {
    final fill = Paint();
    final sill = size.height * (1 - _sillDepth);

    // A row of arches, as in the old houses of the Galilee: one when the space is
    // narrow, and three or five when it is wide. The middle one is the largest.
    final shape = size.width / size.height;
    final beside = shape > 2.3 ? 2 : (shape > 1.35 ? 1 : 0);
    final gap = beside == 0 ? 0.0 : size.width * 0.022;
    final middle = size.width * const [1.0, 0.4, 0.28][beside];
    final side = beside == 0 ? 0.0 : (size.width - middle) / 2 / beside - gap;
    final top = size.height * 0.14;
    final start = (size.width - middle) / 2;
    final arches = [
      Rect.fromLTRB(start, 0, start + middle, sill),
      for (var i = 0; i < beside; i++) ...[
        Rect.fromLTWH(start - (i + 1) * (side + gap), top, side, sill - top),
        Rect.fromLTWH(
          start + middle + gap + i * (side + gap),
          top,
          side,
          sill - top,
        ),
      ],
    ];
    final thick = (size.shortestSide * 0.032).clamp(6.0, 14.0);
    final glass = Path();
    for (final arch in arches) {
      canvas
        ..drawPath(
          _arch(arch).shift(Offset(0, thick * 0.45)),
          fill..color = _frameShade,
        )
        ..drawPath(_arch(arch), fill..color = _frame);
      glass.addPath(
        _arch(
          Rect.fromLTRB(
            arch.left + thick,
            arch.top + thick,
            arch.right - thick,
            arch.bottom,
          ),
        ),
        Offset.zero,
      );
    }
    canvas
      ..save()
      ..clipPath(glass);
    _view(canvas, Size(size.width, sill), wide: beside == 2);
    for (final arch in arches) {
      canvas.drawRect(
        Rect.fromLTWH(
          arch.left,
          arch.top + _rise(arch) + thick,
          arch.width,
          thick * 0.5,
        ),
        fill..color = _frame,
      );
    }
    canvas
      ..restore()
      // The lower half of the wall, down to the end of the screen.
      ..drawRect(
        Rect.fromLTRB(-_far, size.height, _far, _far),
        fill..color = AppColors.wall,
      )
      ..drawRect(
        Rect.fromLTRB(-_far, sill, _far, size.height),
        fill..color = _frame,
      )
      ..drawRect(
        Rect.fromLTRB(-_far, size.height, _far, size.height + _sillFront),
        fill..color = _frameShade,
      );
  }

  static double _rise(Rect arch) => min(arch.width / 2, arch.height * 0.42);

  static Path _arch(Rect arch) => Path()
    ..moveTo(arch.left, arch.bottom)
    ..lineTo(arch.left, arch.top + _rise(arch))
    ..arcToPoint(
      Offset(arch.right, arch.top + _rise(arch)),
      radius: Radius.elliptical(arch.width / 2, _rise(arch)),
    )
    ..lineTo(arch.right, arch.bottom)
    ..close();

  void _view(Canvas canvas, Size size, {required bool wide}) {
    final look = _looks[dayPart]!;
    final fill = Paint();
    final w = size.width;
    final h = size.height;
    Offset at(double x, double y) => Offset(w * x, h * y);

    canvas.drawRect(
      Offset.zero & size,
      Paint()
        ..shader = LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [look.skyTop, look.skyLow],
          stops: const [0.05, 0.62],
        ).createShader(Offset.zero & size),
    );

    final night = dayPart == DayPart.night;
    if (night) {
      for (final (x, y, r) in const [
        (0.07, 0.36, 2.2),
        (0.16, 0.27, 1.6),
        (0.24, 0.42, 2.0),
        (0.36, 0.22, 1.6),
        (0.44, 0.09, 2.2),
        (0.57, 0.12, 1.6),
        (0.66, 0.30, 2.0),
        (0.76, 0.40, 1.6),
        (0.93, 0.44, 2.2),
      ]) {
        canvas.drawCircle(at(x, y), r, fill..color = look.light);
      }
    }
    // In the middle of a window, not behind the wall between two.
    final sun = wide
        ? at(look.sun.dx < 0.5 ? 0.265 : 0.735, look.sun.dy + 0.04)
        : at(look.sun.dx, look.sun.dy);
    final disc = Path()
      ..addOval(Rect.fromCircle(center: sun, radius: h * 0.075));
    canvas.drawPath(
      night
          ? Path.combine(
              PathOperation.difference,
              disc,
              Path()..addOval(
                Rect.fromCircle(
                  center: sun + Offset(h * 0.038, -h * 0.016),
                  radius: h * 0.066,
                ),
              ),
            )
          : disc,
      fill..color = look.light,
    );
    if (!night) {
      void cloud(Offset center, double size) {
        for (final (x, y, r) in const [
          (-1.0, 0.1, 0.5),
          (-0.2, -0.25, 0.75),
          (0.7, 0.05, 0.55),
        ]) {
          canvas.drawCircle(
            center + Offset(x, y) * size,
            r * size,
            fill..color = look.cloud,
          );
        }
        canvas.drawRRect(
          RRect.fromLTRBR(
            center.dx - 1.5 * size,
            center.dy,
            center.dx + 1.25 * size,
            center.dy + 0.6 * size,
            Radius.circular(0.3 * size),
          ),
          fill,
        );
      }

      if (wide) {
        cloud(at(0.075, 0.36), h * 0.05);
        cloud(at(0.41, 0.24), h * 0.042);
        cloud(at(0.91, 0.34), h * 0.045);
      } else {
        cloud(at(0.14, 0.38), h * 0.05);
        cloud(at(0.42, 0.17), h * 0.042);
      }
    }

    // A very wide view has the same land twice. Its ends meet behind the
    // companion.
    final times = wide ? 2 : 1;
    for (var i = 0; i < times; i++) {
      canvas
        ..save()
        ..translate(w / times * i, 0);
      _land(canvas, Size(w / times, h), look);
      canvas.restore();
    }
  }

  void _land(Canvas canvas, Size size, _Look look) {
    final night = dayPart == DayPart.night;
    final fill = Paint();
    final w = size.width;
    final h = size.height;
    Offset at(double x, double y) => Offset(w * x, h * y);

    // Three rows of hills, each nearer and darker.
    void hills(Color color, List<double> heights) {
      final step = w / (heights.length - 1);
      final path = Path()
        ..moveTo(0, h)
        ..lineTo(0, h * heights.first);
      for (var i = 1; i < heights.length; i++) {
        path.cubicTo(
          step * (i - 0.5),
          h * heights[i - 1],
          step * (i - 0.5),
          h * heights[i],
          step * i,
          h * heights[i],
        );
      }
      canvas.drawPath(
        path
          ..lineTo(w, h)
          ..close(),
        fill..color = color,
      );
    }

    hills(look.far, const [0.56, 0.47, 0.58, 0.50, 0.60, 0.48, 0.56]);
    hills(look.middle, const [0.72, 0.60, 0.68, 0.74, 0.62, 0.72]);

    // A village on the slope.
    for (final (x, y, s, roof) in const [
      (0.075, 0.685, 1.0, true),
      (0.125, 0.660, 0.8, false),
      (0.165, 0.655, 1.0, true),
      (0.205, 0.680, 0.9, false),
      (0.480, 0.715, 0.9, false),
      (0.525, 0.725, 1.0, true),
      (0.570, 0.735, 0.8, false),
      (0.830, 0.670, 0.9, false),
      (0.875, 0.675, 1.0, true),
      (0.925, 0.695, 0.8, false),
    ]) {
      final unit = h * 0.05 * s;
      final base = at(x, y);
      canvas.drawRect(
        Rect.fromLTWH(base.dx - unit * 0.6, base.dy - unit, unit * 1.2, unit),
        fill..color = look.house,
      );
      if (roof) {
        canvas.drawPath(
          Path()
            ..moveTo(base.dx - unit * 0.8, base.dy - unit)
            ..lineTo(base.dx, base.dy - unit * 1.65)
            ..lineTo(base.dx + unit * 0.8, base.dy - unit)
            ..close(),
          fill..color = Color.lerp(_roof, look.near, night ? 0.45 : 0)!,
        );
      }
      canvas.drawRect(
        Rect.fromLTWH(
          base.dx - unit * 0.16,
          base.dy - unit * 0.72,
          unit * 0.32,
          unit * 0.36,
        ),
        fill..color = look.windows,
      );
    }

    hills(look.near, const [0.80, 0.86, 0.78, 0.88, 0.78, 0.80]);

    void cypress(double x, double y, double s) => canvas.drawPath(
      Path()
        ..moveTo(w * x, h * (y - 0.23 * s))
        ..quadraticBezierTo(
          w * x + h * 0.052 * s,
          h * (y - 0.06 * s),
          w * x + h * 0.02 * s,
          h * y,
        )
        ..lineTo(w * x - h * 0.02 * s, h * y)
        ..quadraticBezierTo(
          w * x - h * 0.052 * s,
          h * (y - 0.06 * s),
          w * x,
          h * (y - 0.23 * s),
        ),
      fill..color = look.cypress,
    );
    void olive(double x, double y, double s) {
      final base = at(x, y);
      final r = h * 0.042 * s;
      canvas.drawRect(
        Rect.fromLTWH(base.dx - r * 0.14, base.dy - r, r * 0.28, r * 1.2),
        fill..color = look.cypress,
      );
      for (final (dx, dy, q) in const [
        (-0.7, -1.3, 0.75),
        (0.0, -1.75, 0.95),
        (0.75, -1.35, 0.75),
      ]) {
        canvas.drawCircle(
          base + Offset(dx * r, dy * r),
          q * r,
          fill..color = look.olive,
        );
      }
    }

    cypress(0.035, 0.87, 1.0);
    cypress(0.255, 0.85, 0.8);
    cypress(0.42, 0.84, 0.9);
    cypress(0.65, 0.89, 1.0);
    cypress(0.785, 0.85, 0.95);
    cypress(0.965, 0.83, 1.1);
    olive(0.10, 0.92, 1.0);
    olive(0.19, 0.97, 1.25);
    olive(0.48, 0.92, 1.0);
    olive(0.57, 0.96, 1.2);
    olive(0.87, 0.93, 1.2);
  }

  @override
  bool shouldRepaint(RoomPainter oldDelegate) => oldDelegate.dayPart != dayPart;

  static const _looks = {
    DayPart.morning: _Look(
      skyTop: Color(0xFFB4DAEC),
      skyLow: Color(0xFFFCEBC8),
      light: Color(0xFFFBD45F),
      sun: Offset(0.2, 0.44),
      cloud: Color(0xFFFFFFFF),
      far: Color(0xFFA9CFCB),
      middle: Color(0xFF8DBF8C),
      near: Color(0xFF65A268),
      cypress: Color(0xFF2E6647),
      olive: Color(0xFF8FB088),
      house: Color(0xFFFFFFFF),
      windows: Color(0xFF5C8791),
    ),
    DayPart.afternoon: _Look(
      skyTop: Color(0xFF8CC6E6),
      skyLow: Color(0xFFDDF0F4),
      light: Color(0xFFFFDE6B),
      sun: Offset(0.84, 0.28),
      cloud: Color(0xFFFFFFFF),
      far: Color(0xFF9CC7C6),
      middle: Color(0xFF93C47F),
      near: Color(0xFF63A35C),
      cypress: Color(0xFF2B6443),
      olive: Color(0xFF96B582),
      house: Color(0xFFFFFFFF),
      windows: Color(0xFF5C8791),
    ),
    DayPart.evening: _Look(
      skyTop: Color(0xFF8E9FCB),
      skyLow: Color(0xFFFBC195),
      light: Color(0xFFF58A5B),
      sun: Offset(0.16, 0.5),
      cloud: Color(0xFFF1CFC6),
      far: Color(0xFFA596B8),
      middle: Color(0xFF7C9A86),
      near: Color(0xFF507E66),
      cypress: Color(0xFF28524A),
      olive: Color(0xFF75957F),
      house: Color(0xFFFCE9DA),
      windows: Color(0xFFE8963A),
    ),
    DayPart.night: _Look(
      skyTop: Color(0xFF3B5684),
      skyLow: Color(0xFF7D9BC0),
      light: Color(0xFFFFF1C2),
      sun: Offset(0.86, 0.3),
      cloud: Color(0x00FFFFFF),
      far: Color(0xFF587A99),
      middle: Color(0xFF45697A),
      near: Color(0xFF315862),
      cypress: Color(0xFF1C3F47),
      olive: Color(0xFF4A7274),
      house: Color(0xFFA9BDCB),
      windows: Color(0xFFFFD36B),
    ),
  };
}

/// The colors of the view at one part of the day.
class _Look {
  const _Look({
    required this.skyTop,
    required this.skyLow,
    required this.light,
    required this.sun,
    required this.cloud,
    required this.far,
    required this.middle,
    required this.near,
    required this.cypress,
    required this.olive,
    required this.house,
    required this.windows,
  });

  final Color skyTop;
  final Color skyLow;

  /// The sun, or the moon and stars, and where it stands.
  final Color light;
  final Offset sun;
  final Color cloud;
  final Color far;
  final Color middle;
  final Color near;
  final Color cypress;
  final Color olive;
  final Color house;
  final Color windows;
}
