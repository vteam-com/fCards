import 'package:cards/widgets/buttons/app_selector_buttons.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';

/// Shows a selector of four options, [selected] chosen, in [width].
Future<List<int>> _pump(
  WidgetTester tester, {
  required int selected,
  double width = 377,
}) async {
  final List<int> tapped = <int>[];
  await tester.pumpWidget(
    MaterialApp(
      home: Scaffold(
        body: Center(
          child: SizedBox(
            width: width,
            child: AppSelectorButtons<int>(
              options: <AppSelectorOption<int>>[
                for (int index = 0; index < 4; index++)
                  (
                    value: index,
                    label: 'Option $index',
                    icon: index == 0 ? Icons.public : null,
                    key: Key('option.$index'),
                  ),
              ],
              selected: selected,
              onSelected: tapped.add,
            ),
          ),
        ),
      ),
    ),
  );
  return tapped;
}

void main() {
  testWidgets('tapping a segment reports its value', (
    WidgetTester tester,
  ) async {
    final List<int> tapped = await _pump(tester, selected: 0);

    await tester.tap(find.byKey(const Key('option.2')));
    expect(tapped, <int>[2]);
  });

  testWidgets('only the selected segment is marked selected', (
    WidgetTester tester,
  ) async {
    await _pump(tester, selected: 1);
    final SemanticsHandle semantics = tester.ensureSemantics();

    expect(
      tester.getSemantics(find.byKey(const Key('option.1'))),
      isSemantics(isSelected: true, isButton: true, hasTapAction: true),
    );
    expect(
      tester.getSemantics(find.byKey(const Key('option.0'))),
      isSemantics(isSelected: false),
    );
    semantics.dispose();
  });

  testWidgets('long labels shrink to fit a narrow screen', (
    WidgetTester tester,
  ) async {
    await _pump(tester, selected: 0, width: 280);
    expect(tester.takeException(), isNull);
  });
}
