import 'dart:async';
import 'dart:math';

import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter/scheduler.dart';

import '../core/theme.dart';

enum CompanionMood { idle, speaking, listening, thinking, asleep }

/// The companion's face: a small robot built like an old table radio. It is
/// clearly a machine, because the companion never pretends to be human.
///
/// It stands still when the device asks for less movement.
class Companion extends StatefulWidget {
  const Companion({super.key, required this.mood, this.sounding});

  final CompanionMood mood;

  /// Whether the voice can be heard. The mouth moves only then.
  final ValueListenable<bool>? sounding;

  @override
  State<Companion> createState() => _CompanionState();
}

class _CompanionState extends State<Companion>
    with SingleTickerProviderStateMixin {
  static const _blinkLength = 0.18;

  late final Ticker _ticker = createTicker(_tick);
  final _pose = ValueNotifier(const CompanionPose());
  final _random = Random();
  Timer? _nextBlink;
  Duration _last = Duration.zero;
  double _blinkTime = _blinkLength;
  bool _still = true;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _still = MediaQuery.disableAnimationsOf(context);
    if (_still) {
      _nextBlink?.cancel();
      _nextBlink = null;
      _ticker.stop();
      _pose.value = CompanionPose.of(widget.mood);
    } else {
      if (_nextBlink == null) {
        _pose.value = CompanionPose.of(widget.mood);
        _planBlink();
      }
      _start();
    }
  }

  @override
  void didUpdateWidget(Companion oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.mood == widget.mood) return;
    if (_still) {
      _pose.value = CompanionPose.of(widget.mood);
    } else {
      _start();
    }
  }

  void _planBlink() {
    _nextBlink = Timer(
      Duration(milliseconds: 2400 + _random.nextInt(3200)),
      () {
        _blinkTime = 0;
        _start();
        _planBlink();
      },
    );
  }

  void _start() {
    if (_ticker.isActive) return;
    _last = Duration.zero;
    _ticker.start();
  }

  void _tick(Duration elapsed) {
    final step = min((elapsed - _last).inMicroseconds / 1e6, 0.1);
    _last = elapsed;
    _blinkTime += step;
    final blink = _blinkTime < _blinkLength
        ? sin(pi * _blinkTime / _blinkLength)
        : 0.0;
    final target = CompanionPose.of(widget.mood);
    final next = _pose.value.toward(
      target,
      step: step,
      blink: blink,
      talking: widget.sounding?.value ?? false,
    );
    _pose.value = next;
    // At rest there is nothing to draw until the next blink. This screen is on
    // all day.
    final resting =
        widget.mood == CompanionMood.idle ||
        widget.mood == CompanionMood.asleep;
    if (resting && blink == 0 && next.isNear(target)) _ticker.stop();
  }

  @override
  void dispose() {
    _nextBlink?.cancel();
    _ticker.dispose();
    _pose.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => ExcludeSemantics(
    child: RepaintBoundary(
      child: AspectRatio(
        aspectRatio: CompanionPainter.width / CompanionPainter.height,
        child: CustomPaint(painter: CompanionPainter(_pose)),
      ),
    ),
  );
}

/// How the robot stands at one moment. Every value goes from 0 to 1, except
/// [time], in seconds.
@immutable
class CompanionPose {
  const CompanionPose({
    this.time = 0,
    this.blink = 0,
    this.mouth = 0,
    this.speaking = 0,
    this.listening = 0,
    this.thinking = 0,
    this.asleep = 0,
  });

  factory CompanionPose.of(CompanionMood mood) => CompanionPose(
    speaking: mood == CompanionMood.speaking ? 1 : 0,
    listening: mood == CompanionMood.listening ? 1 : 0,
    thinking: mood == CompanionMood.thinking ? 1 : 0,
    asleep: mood == CompanionMood.asleep ? 1 : 0,
  );

  final double time;
  final double blink;
  final double mouth;
  final double speaking;
  final double listening;
  final double thinking;
  final double asleep;

  /// The next moment on the way to [target], so that moods blend.
  CompanionPose toward(
    CompanionPose target, {
    required double step,
    required double blink,
    required bool talking,
  }) {
    final slow = 1 - exp(-7 * step);
    final quick = 1 - exp(-28 * step);
    double ease(double from, double to, double pace) =>
        from + (to - from) * pace;
    final now = time + step;
    // About four syllables a second, with some louder than others.
    final syllable =
        sin(pi * 4.1 * now).abs() * (0.62 + 0.38 * sin(now * 2.3 + sin(now)));
    return CompanionPose(
      time: now,
      blink: blink,
      mouth: ease(mouth, talking ? 0.15 + 0.85 * syllable : 0, quick),
      speaking: ease(speaking, target.speaking, slow),
      listening: ease(listening, target.listening, slow),
      thinking: ease(thinking, target.thinking, slow),
      asleep: ease(asleep, target.asleep, slow),
    );
  }

  bool isNear(CompanionPose target) =>
      mouth < 0.01 &&
      (speaking - target.speaking).abs() < 0.01 &&
      (listening - target.listening).abs() < 0.01 &&
      (thinking - target.thinking).abs() < 0.01 &&
      (asleep - target.asleep).abs() < 0.01;
}

class CompanionPainter extends CustomPainter {
  CompanionPainter(this.pose) : super(repaint: pose);

  static const width = 220.0;
  static const height = 200.0;

  static const _bodyShade = Color(0xFFDD9F22);
  static const _cheek = Color(0xFFE58672);

  final ValueListenable<CompanionPose> pose;

  @override
  void paint(Canvas canvas, Size size) {
    final p = pose.value;
    canvas.save();
    canvas.scale(size.width / width, size.height / height);

    final fill = Paint()..isAntiAlias = true;
    Paint line(Color color, double thickness) => Paint()
      ..color = color
      ..style = PaintingStyle.stroke
      ..strokeWidth = thickness
      ..strokeCap = StrokeCap.round;
    RRect box(double l, double t, double r, double b, double radius) =>
        RRect.fromLTRBR(l, t, r, b, Radius.circular(radius));

    canvas.drawOval(
      const Rect.fromLTRB(48, 184, 172, 197),
      fill..color = AppColors.ink.withValues(alpha: 0.14),
    );
    for (final x in [72.0, 124.0]) {
      canvas.drawRRect(
        box(x, 168, x + 24, 190, 8),
        fill..color = AppColors.primary,
      );
    }

    // Everything above the feet moves together.
    final breath = sin(p.time * 1.9) * 0.9;
    final bob = breath - p.mouth * 2.6;
    final tilt =
        -0.075 * p.listening +
        0.05 * p.thinking +
        0.018 * p.speaking * sin(p.time * 2.4);
    canvas
      ..translate(110, 178 + bob)
      ..rotate(tilt)
      ..translate(-110, -178);

    // Aerial. Its tip moves a little behind the body.
    final sway = sin(p.time * 3.1) * (2 + 3 * p.thinking + 2 * p.speaking);
    final tip = Offset(164 + sway, 14 + 8 * p.asleep);
    canvas.drawPath(
      Path()
        ..moveTo(142, 56)
        ..quadraticBezierTo(148, 34, tip.dx, tip.dy),
      line(AppColors.primary, 5),
    );
    canvas.drawCircle(
      tip,
      8 + 1.6 * p.listening * (1 + sin(p.time * 4)) / 2,
      fill..color = Color.lerp(_cheek, const Color(0xFF4C9A4A), p.listening)!,
    );

    // Carrying handle.
    canvas.drawPath(
      Path()
        ..moveTo(74, 54)
        ..cubicTo(74, 28, 126, 28, 126, 54),
      line(AppColors.primary, 7),
    );

    // Arms. One hand goes up to the ear while listening, and to the chin while
    // thinking. Both move while speaking.
    final wave = sin(p.time * 2.9) * 7 * p.speaking;
    void arm(Offset shoulder, Offset elbow, Offset hand) {
      canvas
        ..drawPath(
          Path()
            ..moveTo(shoulder.dx, shoulder.dy)
            ..quadraticBezierTo(elbow.dx, elbow.dy, hand.dx, hand.dy),
          line(_bodyShade, 11),
        )
        ..drawCircle(hand, 9.5, fill..color = AppColors.primary);
    }

    final down = Offset(20, 148 - 14 * p.speaking + wave);
    arm(
      const Offset(44, 122),
      Offset.lerp(const Offset(22, 124), const Offset(-2, 116), p.listening)!,
      Offset.lerp(down, const Offset(30, 80), p.listening)!,
    );
    arm(
      const Offset(176, 122),
      Offset.lerp(const Offset(198, 124), const Offset(212, 132), p.thinking)!,
      Offset.lerp(
        Offset(200, 148 - 14 * p.speaking - wave),
        const Offset(176, 154),
        p.thinking,
      )!,
    );

    // Cabinet, with a darker lower edge like the buttons.
    canvas
      ..drawRRect(box(38, 50, 182, 178, 32), fill..color = _bodyShade)
      ..drawRRect(box(38, 50, 182, 171, 32), fill..color = AppColors.marigold);

    // Loudspeaker slots and two knobs.
    for (final y in [148.0, 157.0]) {
      canvas.drawLine(Offset(84, y), Offset(136, y), line(_bodyShade, 4));
    }
    for (final x in [62.0, 158.0]) {
      final turn = x == 62 ? -0.8 : 0.5 + 0.5 * sin(p.time * 1.3) * p.thinking;
      canvas
        ..drawCircle(Offset(x, 152), 9, fill..color = AppColors.primary)
        ..drawLine(
          Offset(x, 152),
          Offset(x + 6 * sin(turn), 152 - 6 * cos(turn)),
          line(AppColors.marigold, 2.6),
        );
    }

    _face(canvas, p, fill, line);
    if (p.listening > 0.05) _soundWaves(canvas, p, line);
    canvas.restore();
  }

  void _face(
    Canvas canvas,
    CompanionPose p,
    Paint fill,
    Paint Function(Color, double) line,
  ) {
    canvas.drawRRect(
      RRect.fromLTRBR(52, 64, 168, 137, const Radius.circular(24)),
      fill..color = AppColors.primary,
    );
    for (final x in [66.0, 154.0]) {
      canvas.drawOval(
        Rect.fromCenter(center: Offset(x, 113), width: 15, height: 9),
        fill..color = _cheek,
      );
    }

    final closed = max(p.blink, p.asleep);
    final look = Offset(
      3.5 * p.thinking - 2 * p.listening,
      -4.5 * p.thinking + 1 * p.speaking * sin(p.time * 0.9),
    );
    for (final x in [87.0, 133.0]) {
      final center = Offset(x, 91);
      if (closed > 0.85) {
        canvas.drawArc(
          Rect.fromCenter(center: center, width: 24, height: 12),
          0.25,
          pi - 0.5,
          false,
          line(Colors.white, 4.5),
        );
        continue;
      }
      final open = 1 - closed;
      final eye = Rect.fromCenter(
        center: center,
        width: 27 + 2 * p.listening,
        height: (29 + 3 * p.listening) * open,
      );
      canvas
        ..drawOval(eye, fill..color = Colors.white)
        ..save()
        ..clipPath(Path()..addOval(eye))
        ..drawCircle(center + look, 8.2, fill..color = AppColors.ink)
        ..drawCircle(
          center + look + const Offset(2.8, -3),
          2.7,
          fill..color = Colors.white,
        )
        ..restore();
    }

    const mouth = Offset(110, 117);
    if (p.mouth > 0.06) {
      final rect = Rect.fromCenter(
        center: mouth,
        width: 27 - 6 * p.mouth,
        height: 4 + 17 * p.mouth,
      );
      final shape = RRect.fromRectAndRadius(rect, const Radius.circular(11));
      canvas
        ..drawRRect(shape, fill..color = Colors.white)
        ..save()
        ..clipRRect(shape.deflate(2.4))
        ..drawRect(rect, fill..color = AppColors.ink)
        ..drawOval(
          Rect.fromCenter(
            center: rect.bottomCenter,
            width: 17,
            height: 11 * p.mouth,
          ),
          fill..color = _cheek,
        )
        ..restore();
      return;
    }
    // A smile, flatter while thinking or asleep.
    final smile = 9 - 7 * max<double>(p.thinking, p.asleep);
    canvas.drawPath(
      Path()
        ..moveTo(97, 114)
        ..quadraticBezierTo(110, 114 + 2 * smile, 123, 114),
      line(Colors.white, 4.5),
    );
  }

  /// Sound arriving at the raised hand.
  void _soundWaves(
    Canvas canvas,
    CompanionPose p,
    Paint Function(Color, double) line,
  ) {
    for (var i = 0; i < 2; i++) {
      final strength = (0.6 + 0.4 * sin(p.time * 4 + i * 1.6)) * p.listening;
      canvas.drawArc(
        Rect.fromCircle(center: const Offset(30, 78), radius: 18 + i * 9),
        pi - 0.62,
        1.24,
        false,
        line(AppColors.primary.withValues(alpha: strength), 4),
      );
    }
  }

  @override
  bool shouldRepaint(CompanionPainter oldDelegate) => oldDelegate.pose != pose;
}
