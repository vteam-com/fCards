import 'package:cards/models/app/app_theme.dart';
import 'package:cards/models/app/constants_animation.dart';
import 'package:cards/models/app/constants_layout.dart';
import 'package:cards/widgets/buttons/my_button_rectangle.dart';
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

  /// Shows [button] and returns its background gradient colors.
  Future<List<Color>> gradientOf(WidgetTester tester, Widget button) async {
    await tester.pumpWidget(MaterialApp(home: Center(child: button)));
    final DecoratedBox box = tester.widget<DecoratedBox>(
      find.descendant(
        of: find.byType(MyButtonRectangle),
        matching: find.byType(DecoratedBox),
      ),
    );
    return ((box.decoration as ShapeDecoration).gradient! as LinearGradient)
        .colors;
  }

  testWidgets('a disabled button turns grey and dims its label', (
    WidgetTester tester,
  ) async {
    final List<Color> colors = await gradientOf(
      tester,
      const MyButtonRectangle.primary(onTap: null, child: Text('Off')),
    );
    expect(
      colors.first,
      AppTheme.buttonDisabledTop.withAlpha(ConstLayout.alphaFull),
    );
    final Opacity label = tester.widget<Opacity>(
      find.ancestor(of: find.text('Off'), matching: find.byType(Opacity)),
    );
    expect(label.opacity, ConstAnimation.disabledOpacity);
  });

  testWidgets('secondary is an outline, info keeps the blue fill', (
    WidgetTester tester,
  ) async {
    final List<Color> secondary = await gradientOf(
      tester,
      MyButtonRectangle.secondary(onTap: () {}, child: const Text('S')),
    );
    expect(
      secondary.every(
        (Color color) =>
            (color.a * 255).round() == ConstAnimation.buttonOutlineFillAlpha,
      ),
      isTrue,
    );

    final List<Color> info = await gradientOf(
      tester,
      MyButtonRectangle.info(onTap: () {}, child: const Text('I')),
    );
    expect(
      info.first,
      AppTheme.buttonInfoTop.withAlpha(ConstAnimation.buttonGradientAlpha),
    );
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
