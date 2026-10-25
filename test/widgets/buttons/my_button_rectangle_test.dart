import 'package:cards/widgets/buttons/my_button_rectangle.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  testWidgets('centers each line of a label that wraps', (
    WidgetTester tester,
  ) async {
    await tester.pumpWidget(
      MaterialApp(
        home: Center(
          child: MyButtonRectangle(
            width: 89,
            height: 55,
            onTap: () {},
            child: const Text('Jogar novamente'),
          ),
        ),
      ),
    );

    final RichText label = tester.widget<RichText>(
      find.descendant(
        of: find.text('Jogar novamente'),
        matching: find.byType(RichText),
      ),
    );
    expect(label.textAlign, TextAlign.center);
  });

  testWidgets('keeps menu labels aligned to the start', (
    WidgetTester tester,
  ) async {
    await tester.pumpWidget(
      MaterialApp(
        home: Center(
          child: MyButtonRectangle.menu(
            icon: Icons.add,
            label: 'Start a table',
            onTap: () {},
          ),
        ),
      ),
    );

    final RichText label = tester.widget<RichText>(
      find.descendant(
        of: find.text('Start a table'),
        matching: find.byType(RichText),
      ),
    );
    expect(label.textAlign, TextAlign.start);
  });
}
