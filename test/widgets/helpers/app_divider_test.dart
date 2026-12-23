import 'package:cards/models/app/app_theme.dart';
import 'package:cards/models/app/constants_layout.dart';
import 'package:cards/widgets/helpers/app_divider.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../helpers/test_helpers.dart';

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
    expect(
      contrastOnTintedTable(AppTheme.dividerColor),
      greaterThanOrEqualTo(3),
    );
  });
}
