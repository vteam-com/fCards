import 'package:cards/models/app/app_theme.dart';
import 'package:cards/models/app/constants_animation.dart';
import 'package:cards/widgets/buttons/my_button_rectangle.dart';
import 'package:cards/widgets/text/app_text.dart';
import 'package:material_ui/material_ui.dart';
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

  /// Shows [button] and returns the color inside its line.
  Future<Color?> fillOf(WidgetTester tester, Widget button) async {
    await tester.pumpWidget(MaterialApp(home: Center(child: button)));
    return tester
        .widget<Material>(
          find.descendant(
            of: find.byType(MyButtonRectangle),
            matching: find.byType(Material),
          ),
        )
        .color;
  }

  testWidgets('a disabled button turns grey and dims its label', (
    WidgetTester tester,
  ) async {
    expect(
      await fillOf(
        tester,
        const MyButtonRectangle.primary(onTap: null, child: Text('Off')),
      ),
      AppTheme.buttonDisabled,
    );
    final Opacity label = tester.widget<Opacity>(
      find.ancestor(of: find.text('Off'), matching: find.byType(Opacity)),
    );
    expect(label.opacity, ConstAnimation.disabledOpacity);
  });

  testWidgets('secondary is only a line, info keeps the blue fill', (
    WidgetTester tester,
  ) async {
    expect(
      await fillOf(
        tester,
        MyButtonRectangle.secondary(onTap: () {}, child: const Text('S')),
      ),
      Colors.transparent,
    );
    expect(
      await fillOf(
        tester,
        MyButtonRectangle.info(onTap: () {}, child: const Text('I')),
      ),
      AppTheme.buttonInfo,
    );
  });

  testWidgets('a label on yellow paint turns dark', (
    WidgetTester tester,
  ) async {
    await tester.pumpWidget(
      MaterialApp(
        theme: AppTheme.theme,
        home: Column(
          children: [
            MyButtonRectangle.primary(
              onTap: () {},
              child: const TextLabel('Painted'),
            ),
            MyButtonRectangle(onTap: () {}, child: const TextLabel('Felt')),
          ],
        ),
      ),
    );
    Color? colorOf(String text) =>
        tester.widget<Text>(find.text(text)).style?.color;
    expect(colorOf('Painted'), AppTheme.onPaint);
    expect(colorOf('Felt'), AppTheme.cream);
  });

  testWidgets('a menu button has one line around it', (
    WidgetTester tester,
  ) async {
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: MyButtonRectangle.menu(
            icon: Icons.info,
            label: 'Label',
            onTap: () {},
          ),
        ),
      ),
    );

    final Iterable<DecoratedBox> bordered = tester
        .widgetList<DecoratedBox>(
          find.descendant(
            of: find.byType(MyButtonRectangle),
            matching: find.byType(DecoratedBox),
          ),
        )
        .where(
          (DecoratedBox box) =>
              box.decoration is BoxDecoration &&
              (box.decoration as BoxDecoration).border != null,
        );
    expect(bordered, isEmpty, reason: 'the button shape draws the only line');
  });

  testWidgets('menu buttons show a chevron unless they perform an action', (
    WidgetTester tester,
  ) async {
    await tester.pumpWidget(
      MaterialApp(
        home: Column(
          children: [
            MyButtonRectangle.menu(
              icon: Icons.add,
              label: 'Opens a screen',
              onTap: () {},
            ),
            MyButtonRectangle.menu(
              icon: Icons.clear,
              label: 'Clears scores',
              showChevron: false,
              onTap: () {},
            ),
          ],
        ),
      ),
    );

    expect(find.byIcon(Icons.chevron_right), findsOneWidget);
  });
}
