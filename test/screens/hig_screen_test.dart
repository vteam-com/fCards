import 'package:cards/models/game/backend_model.dart';
import 'package:cards/screens/debug/hig_screen.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';

import '../helpers/test_helpers.dart';

void main() {
  setUp(() => isRunningOffLine = true);
  tearDown(() => isRunningOffLine = false);

  testWidgets('lists every text shape and button style on a phone', (
    WidgetTester tester,
  ) async {
    setScreen(tester, const Size(390, 844));

    await tester.pumpWidget(localizedApp(const HigScreen()));
    await tester.pump();

    expect(find.text('HIG'), findsOneWidget);
    expect(find.textContaining('TextHero'), findsOneWidget);

    // Scroll through the whole list so every sample is laid out.
    for (final String caption in <String>[
      'TextLabel',
      'TextBody',
      '.danger',
      'ButtonIconLabel in a narrow button',
      '.menu',
      'size: iconL with text (keypad key)',
    ]) {
      await tester.scrollUntilVisible(
        find.textContaining(caption),
        200,
        scrollable: find.byType(Scrollable).last,
      );
      expect(find.textContaining(caption), findsOneWidget);
    }
    expect(tester.takeException(), isNull);
  });
}
