import 'package:cards/widgets/helpers/edit_box.dart';
import 'package:cards/widgets/helpers/input_keyboard.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';

Finder findBackspaceKey() => find.byWidgetPredicate(
  (widget) =>
      (widget is Icon &&
          (widget.icon == Icons.backspace ||
              widget.icon == Icons.backspace_outlined)) ||
      (widget is Text && widget.data == keyBackspace),
  description: 'backspace key',
);

void main() {
  group('EditBox virtual keyboard', () {
    late TextEditingController controller;

    setUp(() {
      controller = TextEditingController();
    });

    tearDown(() {
      controller.dispose();
    });

    Widget buildSubject({Function(String)? onChanged}) {
      return MaterialApp(
        home: Scaffold(
          body: SingleChildScrollView(
            child: EditBox(
              controller: controller,
              onSubmitted: () {},
              errorStatus: '',
              rightSideChild: null,
              onChanged: onChanged,
            ),
          ),
        ),
      );
    }

    testWidgets('always displays virtual keyboard', (
      WidgetTester tester,
    ) async {
      await tester.pumpWidget(buildSubject());
      expect(find.byType(InputKeyboard), findsOneWidget);
    });

    testWidgets('appends letter to controller via virtual key', (
      WidgetTester tester,
    ) async {
      await tester.pumpWidget(buildSubject());
      await tester.tap(find.byType(TextField));
      await tester.pump();

      await tester.tap(find.text('A'));
      await tester.pump();

      expect(controller.text, 'A');
    });

    testWidgets('appends space via SPACE key', (WidgetTester tester) async {
      controller.text = 'JP';
      await tester.pumpWidget(buildSubject());
      await tester.tap(find.byType(TextField));
      await tester.pump();

      await tester.tap(find.text(keySpaceLabel));
      await tester.pump();

      expect(controller.text, 'JP ');
    });

    testWidgets('removes last character via backspace key', (
      WidgetTester tester,
    ) async {
      controller.text = 'AB';
      await tester.pumpWidget(buildSubject());
      await tester.tap(find.byType(TextField));
      await tester.pump();

      await tester.tap(findBackspaceKey());
      await tester.pump();

      expect(controller.text, 'A');
    });

    testWidgets('backspace on empty controller does nothing', (
      WidgetTester tester,
    ) async {
      await tester.pumpWidget(buildSubject());
      await tester.tap(find.byType(TextField));
      await tester.pump();

      await tester.tap(findBackspaceKey());
      await tester.pump();

      expect(controller.text, '');
    });

    testWidgets('virtual key fires onChanged callback', (
      WidgetTester tester,
    ) async {
      final List<String> changes = [];
      await tester.pumpWidget(buildSubject(onChanged: changes.add));
      await tester.tap(find.byType(TextField));
      await tester.pump();

      await tester.tap(find.text('J'));
      await tester.pump();
      await tester.tap(find.text('P'));
      await tester.pump();

      expect(changes, ['J', 'JP']);
    });
  });

  testWidgets('a long label leaves the field room to type', (
    WidgetTester tester,
  ) async {
    final TextEditingController controller = TextEditingController();
    addTearDown(controller.dispose);
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: SingleChildScrollView(
            child: EditBox(
              label: 'Find a table by name',
              controller: controller,
              onSubmitted: () {},
              errorStatus: '',
              rightSideChild: IconButton(
                icon: const Icon(Icons.search),
                onPressed: () {},
              ),
            ),
          ),
        ),
      ),
    );

    expect(tester.takeException(), isNull);
    expect(tester.getSize(find.byType(TextField)).width, greaterThan(100));
  });
}
