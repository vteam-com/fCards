import 'dart:ui' as ui;

import 'package:cards/models/app/app_theme.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  testWidgets('yellow and cream text read on the lightest grain of the rail', (
    WidgetTester tester,
  ) async {
    final ByteData pixels = (await tester.runAsync<ByteData?>(() async {
      final ByteData file = await rootBundle.load('assets/images/wood.webp');
      final ui.Codec codec = await ui.instantiateImageCodec(
        file.buffer.asUint8List(),
      );
      final ui.FrameInfo frame = await codec.getNextFrame();
      return frame.image.toByteData();
    }))!;

    double lightest = 0;
    for (int i = 0; i < pixels.lengthInBytes; i += 4) {
      final double luminance = Color.fromARGB(
        255,
        pixels.getUint8(i),
        pixels.getUint8(i + 1),
        pixels.getUint8(i + 2),
      ).computeLuminance();
      if (luminance > lightest) {
        lightest = luminance;
      }
    }

    for (final Color text in [AppTheme.paint, AppTheme.cream]) {
      expect(
        (text.computeLuminance() + 0.05) / (lightest + 0.05),
        greaterThanOrEqualTo(4.5),
      );
    }
  });
}
