import 'package:cards/models/app/constants_layout.dart';
import 'package:cards/widgets/buttons/button_icon_label.dart';
import 'package:cards/widgets/buttons/my_button_rectangle.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  testWidgets('a long label wraps onto two lines before shrinking', (
    WidgetTester tester,
  ) async {
    const String label = 'Invite with QR';
    await tester.pumpWidget(
      MaterialApp(
        home: Center(
          child: MyButtonRectangle.secondary(
            width: ConstLayout.skyjoCardWidth,
            height: ConstLayout.dialogButtonHeight,
            onTap: () {},
            child: const ButtonIconLabel(icon: Icons.qr_code, label: label),
          ),
        ),
      ),
    );

    expect(tester.takeException(), isNull);
    // Two lines at full size, not one line scaled down.
    expect(
      tester.getRect(find.text(label)).height,
      greaterThanOrEqualTo(ConstLayout.textLabel * 2),
    );
  });
}
