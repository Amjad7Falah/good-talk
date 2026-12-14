import 'package:flutter/material.dart';

import '../core/theme.dart';
import 'balanced_text.dart';

/// The sentence in the largest size that fits. On a tablet it is never below the
/// smallest text a resident may see (NFR-7); phones are only for development.
class FittingText extends StatelessWidget {
  const FittingText(this.text, {super.key, this.largest = 62});

  static const _sizes = [62.0, 58.0, 54.0, 50.0, 46.0, 42.0, 38.0, 34.0, 31.0];
  static const _phoneSizes = [28.0, 25.0, 22.0, 19.0];

  final String text;
  final double largest;

  @override
  Widget build(BuildContext context) => LayoutBuilder(
    builder: (context, size) {
      TextStyle style(double fontSize) => TextStyle(
        fontSize: fontSize,
        height: 1.35,
        fontWeight: FontWeight.w600,
        color: AppColors.ink,
      );
      final defaults = DefaultTextStyle.of(context).style;
      final phone = MediaQuery.sizeOf(context).shortestSide < 600;
      final sizes = [
        ..._sizes.where((size) => size <= largest),
        if (phone) ..._phoneSizes,
      ];
      final fitting = sizes.firstWhere((fontSize) {
        final painter = TextPainter(
          text: TextSpan(text: text, style: defaults.merge(style(fontSize))),
          textDirection: Directionality.of(context),
          textScaler: MediaQuery.textScalerOf(context),
        )..layout(maxWidth: size.maxWidth);
        final fits = painter.height <= size.maxHeight;
        painter.dispose();
        return fits;
      }, orElse: () => phone ? _phoneSizes.last : residentTextSize);
      return BalancedText(text, style: style(fitting));
    },
  );
}
