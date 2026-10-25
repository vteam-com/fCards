import 'dart:ui';

import 'package:cards/gen/l10n/app_localizations.dart';
import 'package:cards/models/game/backend_model.dart';
import 'package:cards/models/game/game_styles.dart';
import 'package:cards/models/game/golf_score_model.dart';
import 'package:cards/models/game/memory_table_store.dart';
import 'package:cards/models/game/score_sheet_setup.dart';
import 'package:cards/models/game/table_service.dart';
import 'package:cards/screens/keepscore/golf_score_screen.dart';
import 'package:cards/widgets/helpers/input_keyboard.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// Lets async work finish; the tabletop background animates forever, so
/// pumpAndSettle would never return.
Future<void> _settle(WidgetTester tester) async {
  for (int i = 0; i < 8; i++) {
    await tester.pump(const Duration(milliseconds: 100));
  }
}

/// Sizes the test window in logical pixels, with optional display features.
void _setScreen(
  WidgetTester tester,
  Size size, {
  List<DisplayFeature> features = const <DisplayFeature>[],
}) {
  tester.view.physicalSize = size;
  tester.view.devicePixelRatio = 1.0;
  tester.view.displayFeatures = features;
  addTearDown(tester.view.reset);
}

/// Opens a two-player score sheet and adds a round, which shows the keypad.
Future<void> _openKeypad(WidgetTester tester) async {
  await tester.pumpWidget(
    MaterialApp(
      localizationsDelegates: AppLocalizations.localizationsDelegates,
      supportedLocales: AppLocalizations.supportedLocales,
      home: const GolfScoreScreen(
        setup: ScoreSheetSetup(
          gameType: GameStyles.frenchCards9,
          tableName: 'LUCKY FOX',
          players: <String>['BOB', 'SUE'],
        ),
      ),
    ),
  );
  await _settle(tester);
  await tester.tap(find.byIcon(Icons.add));
  await _settle(tester);
}

/// Finds the keypad when it scrolls with the rounds instead of in a pane.
Finder _inlineKeypad() => find.descendant(
  of: find.byType(SingleChildScrollView),
  matching: find.byType(InputKeyboard),
);

void main() {
  setUp(() {
    isRunningOffLine = true;
    TableService.store = MemoryTableStore();
    SharedPreferences.setMockInitialValues(<String, Object>{});
  });
  tearDown(() => isRunningOffLine = false);

  testWidgets('adding a round selects its first cell for typing', (
    WidgetTester tester,
  ) async {
    await tester.pumpWidget(
      MaterialApp(
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        home: const GolfScoreScreen(
          setup: ScoreSheetSetup(
            gameType: GameStyles.frenchCards9,
            tableName: 'LUCKY FOX',
            players: <String>['BOB', 'SUE'],
          ),
        ),
      ),
    );
    await _settle(tester);
    expect(find.byType(InputKeyboard), findsNothing);

    await tester.tap(find.byIcon(Icons.add));
    await _settle(tester);

    expect(find.byType(InputKeyboard), findsOneWidget);
    await tester.tap(find.text('7'));
    await _settle(tester);

    final GolfScoreModel saved = await GolfScoreModel.load();
    expect(saved.scores, <List<int>>[
      <int>[0, 0],
      <int>[7, 0],
    ]);
  });

  testWidgets('shows the keypad under the rounds on a phone held upright', (
    WidgetTester tester,
  ) async {
    _setScreen(tester, const Size(390, 844));
    await _openKeypad(tester);

    expect(_inlineKeypad(), findsOneWidget);
  });

  testWidgets('shows the keypad in a pane beside the sheet in landscape', (
    WidgetTester tester,
  ) async {
    _setScreen(tester, const Size(844, 390));
    await _openKeypad(tester);

    expect(find.byType(InputKeyboard), findsOneWidget);
    expect(_inlineKeypad(), findsNothing);
    expect(
      tester.getRect(find.byType(InputKeyboard)).left,
      greaterThan(tester.getRect(find.byType(SingleChildScrollView)).right),
    );
  });

  testWidgets('shows the keypad across a book fold from the sheet', (
    WidgetTester tester,
  ) async {
    _setScreen(
      tester,
      const Size(820, 1000),
      features: const <DisplayFeature>[
        DisplayFeature(
          bounds: Rect.fromLTWH(405, 0, 10, 1000),
          type: DisplayFeatureType.hinge,
          state: DisplayFeatureState.postureHalfOpened,
        ),
      ],
    );
    await _openKeypad(tester);

    expect(_inlineKeypad(), findsNothing);
    expect(
      tester.getRect(find.byType(SingleChildScrollView)).right,
      lessThanOrEqualTo(405),
    );
    expect(
      tester.getRect(find.byType(InputKeyboard)).left,
      greaterThanOrEqualTo(415),
    );
  });
}
