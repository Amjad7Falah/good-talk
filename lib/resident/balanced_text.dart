import 'package:flutter/material.dart';

/// Centered text with lines of about the same length, so that the last word
/// doesn't stand alone on a line.
class BalancedText extends StatelessWidget {
  const BalancedText(this.text, {super.key, required this.style});

  final String text;
  final TextStyle style;

  @override
  Widget build(BuildContext context) => LayoutBuilder(
    builder: (context, size) {
      final painter = TextPainter(
        text: TextSpan(
          text: text,
          style: DefaultTextStyle.of(context).style.merge(style),
        ),
        textDirection: Directionality.of(context),
        textScaler: MediaQuery.textScalerOf(context),
      )..layout(maxWidth: size.maxWidth);
      final lines = painter.computeLineMetrics().length;
      var width = size.maxWidth;
      if (lines > 1 && width.isFinite) {
        // The narrowest width that needs no more lines.
        var tooNarrow = width / lines * 0.8;
        while (width - tooNarrow > 4) {
          final middle = (width + tooNarrow) / 2;
          painter.layout(maxWidth: middle);
          if (painter.computeLineMetrics().length > lines ||
              painter.minIntrinsicWidth > middle) {
            tooNarrow = middle;
          } else {
            width = middle;
          }
        }
      }
      painter.dispose();
      return Center(
        widthFactor: 1,
        heightFactor: 1,
        child: ConstrainedBox(
          constraints: BoxConstraints(maxWidth: width.ceilToDouble()),
          child: Text(text, textAlign: TextAlign.center, style: style),
        ),
      );
    },
  );
}
