import 'package:cards/models/app/app_theme.dart';
import 'package:cards/models/app/constants_animation.dart';
import 'package:cards/models/app/constants_layout.dart';
import 'package:cards/widgets/helpers/app_divider.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  testWidgets('draws a 1-point line in the divider color', (
    WidgetTester tester,
  ) async {
    await tester.pumpWidget(
      const MaterialApp(home: Scaffold(body: AppDivider())),
    );
    final Divider divider = tester.widget<Divider>(find.byType(Divider));
    expect(divider.color, AppTheme.dividerColor);
    expect(divider.thickness, ConstLayout.strokeXS);
  });

  test('stays visible on the tinted table (WCAG 3:1 for graphics)', () {
    // Lightest table-top color measured on a device, before the dark tint.
    const Color lightestTable = Color.fromARGB(255, 80, 140, 60);
    final Color background = Color.alphaBlend(
      Colors.black.withAlpha(ConstAnimation.tableTopScrimAlpha),
      lightestTable,
    );
    final Color line = Color.alphaBlend(AppTheme.dividerColor, background);
    final double hi = line.computeLuminance();
    final double lo = background.computeLuminance();
    expect((hi + 0.05) / (lo + 0.05), greaterThanOrEqualTo(3));
  });
}
