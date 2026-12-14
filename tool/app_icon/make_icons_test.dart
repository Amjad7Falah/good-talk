// Draws the app icons from the companion, in the size of every existing icon.
// Run: flutter test tool/app_icon/make_icons_test.dart
import 'dart:io';
import 'dart:math';
import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:good_talk/core/theme.dart';
import 'package:good_talk/resident/companion.dart';

void main() {
  testWidgets('make icons', (tester) async {
    await tester.runAsync(() async {
      final files = [
        File('web/favicon.png'),
        for (final folder in [
          'web/icons',
          'android/app/src/main/res',
          'ios/Runner/Assets.xcassets/AppIcon.appiconset',
        ])
          ...Directory(folder)
              .listSync(recursive: true)
              .whereType<File>()
              .where((file) => file.path.endsWith('.png')),
      ];
      for (final file in files) {
        final old = await decodeImageFromList(file.readAsBytesSync());
        final side = old.width.toDouble();
        final recorder = ui.PictureRecorder();
        final canvas = Canvas(recorder)
          ..drawRect(
            Rect.fromLTWH(0, 0, side, side),
            Paint()..color = AppColors.sky,
          );
        // Room around it, because devices cut icons into circles.
        final width = side * (file.path.contains('maskable') ? 0.66 : 0.82);
        final size = Size(
          width,
          width * CompanionPainter.height / CompanionPainter.width,
        );
        canvas.translate((side - size.width) / 2, (side - size.height) / 2);
        CompanionPainter(const AlwaysStoppedAnimation(CompanionPose()))
            .paint(canvas, size);
        final image = await recorder.endRecording().toImage(
          max(1, old.width),
          max(1, old.height),
        );
        final bytes = await image.toByteData(format: ui.ImageByteFormat.png);
        file.writeAsBytesSync(bytes!.buffer.asUint8List());
      }
    });
  });
}
