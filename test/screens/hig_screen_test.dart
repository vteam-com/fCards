import 'package:cards/gen/l10n/app_localizations.dart';
import 'package:cards/models/game/backend_model.dart';
import 'package:cards/screens/debug/hig_screen.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  setUp(() => isRunningOffLine = true);
  tearDown(() => isRunningOffLine = false);

  testWidgets('lists every text shape and button style on a phone', (
    WidgetTester tester,
  ) async {
    tester.view.physicalSize = const Size(390, 844);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(
      MaterialApp(
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        home: const HigScreen(),
      ),
    );
    await tester.pump();

    expect(find.text('HIG Styles'), findsOneWidget);
    expect(find.textContaining('TextHero'), findsOneWidget);

    // Scroll through the whole list so every sample is laid out.
    for (final String caption in <String>[
      'TextLabel',
      'TextBody',
      '.danger',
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
