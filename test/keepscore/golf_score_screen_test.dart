import 'dart:ui';

import 'package:cards/models/game/backend_model.dart';
import 'package:cards/models/game/game_styles.dart';
import 'package:cards/models/game/golf_score_model.dart';
import 'package:cards/models/game/memory_table_store.dart';
import 'package:cards/models/game/score_sheet_setup.dart';
import 'package:cards/models/game/table_service.dart';
import 'package:cards/screens/keepscore/golf_score_screen.dart';
import 'package:cards/widgets/helpers/input_keyboard.dart';
import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../helpers/test_helpers.dart';

/// Opens a two-player score sheet and adds a round, which shows the keypad.
Future<void> _openKeypad(WidgetTester tester) async {
  await tester.pumpWidget(
    localizedApp(
      const GolfScoreScreen(
        setup: ScoreSheetSetup(
          gameType: GameStyles.frenchCards9,
          tableName: 'LUCKY FOX',
          players: <String>['BOB', 'SUE'],
        ),
      ),
    ),
  );
  await settle(tester);
  await tester.tap(find.byIcon(Icons.add));
  await settle(tester);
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
      localizedApp(
        const GolfScoreScreen(
          setup: ScoreSheetSetup(
            gameType: GameStyles.frenchCards9,
            tableName: 'LUCKY FOX',
            players: <String>['BOB', 'SUE'],
          ),
        ),
      ),
    );
    await settle(tester);
    expect(find.byType(InputKeyboard), findsNothing);

    await tester.tap(find.byIcon(Icons.add));
    await settle(tester);

    expect(find.byType(InputKeyboard), findsOneWidget);
    await tester.tap(find.text('7'));
    await settle(tester);

    final GolfScoreModel saved = await GolfScoreModel.load();
    expect(saved.scores, <List<int>>[
      <int>[0, 0],
      <int>[7, 0],
    ]);
  });

  for (final (String name, LogicalKeyboardKey key, int score)
      in <(String, LogicalKeyboardKey, int)>[
        ('Backspace removes the last digit', LogicalKeyboardKey.backspace, 1),
        ('minus changes the sign', LogicalKeyboardKey.minus, -12),
      ]) {
    testWidgets('on a physical keyboard, $name', (WidgetTester tester) async {
      await _openKeypad(tester);

      for (final LogicalKeyboardKey pressed in <LogicalKeyboardKey>[
        LogicalKeyboardKey.digit1,
        LogicalKeyboardKey.digit2,
        key,
      ]) {
        await tester.sendKeyEvent(pressed);
        await settle(tester);
      }

      final GolfScoreModel saved = await GolfScoreModel.load();
      expect(saved.scores, <List<int>>[
        <int>[0, 0],
        <int>[score, 0],
      ]);
    });
  }

  testWidgets('shows the keypad under the rounds on a phone held upright', (
    WidgetTester tester,
  ) async {
    setScreen(tester, const Size(390, 844));
    await _openKeypad(tester);

    expect(_inlineKeypad(), findsOneWidget);
  });

  testWidgets('shows the keypad in a pane beside the sheet in landscape', (
    WidgetTester tester,
  ) async {
    setScreen(tester, const Size(844, 390));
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
    setScreen(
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

  testWidgets('the table name is the title; one pencil edits the sheet', (
    WidgetTester tester,
  ) async {
    setScreen(tester, const Size(390, 844));
    await tester.pumpWidget(
      localizedApp(
        const GolfScoreScreen(
          setup: ScoreSheetSetup(
            gameType: GameStyles.frenchCards9,
            tableName: 'LUCKY FOX',
            players: <String>['BOB', 'SUE'],
          ),
        ),
      ),
    );
    await settle(tester);

    expect(find.text('"LUCKY FOX"'), findsOneWidget);
    expect(find.text('Table: "LUCKY FOX"'), findsNothing);
    expect(find.byIcon(Icons.edit), findsOneWidget);
    expect(find.byKey(const Key('scoreKeeper.renameTable')), findsNothing);

    await tester.tap(find.byKey(const Key('scoreKeeper.edit')));
    await settle(tester);
    expect(find.byKey(const Key('scoreKeeper.renameTable')), findsOneWidget);
  });

  testWidgets('edit mode fits a phone in landscape; back keeps the edits', (
    WidgetTester tester,
  ) async {
    setScreen(tester, const Size(844, 390));
    tester.view.padding = const FakeViewPadding(bottom: 21);
    await tester.pumpWidget(
      localizedApp(
        const GolfScoreScreen(
          setup: ScoreSheetSetup(
            gameType: GameStyles.frenchCards9,
            tableName: 'LUCKY FOX',
            players: <String>['BOB', 'SUE', 'ANN', 'TOM'],
          ),
        ),
      ),
    );
    await settle(tester);
    await tester.tap(find.byKey(const Key('scoreKeeper.edit')));
    await settle(tester);

    expect(tester.takeException(), isNull);
    // No Cancel / Apply and no Done: going back keeps the changes. Renaming
    // is a small pencil by the title.
    expect(find.text('Cancel'), findsNothing);
    expect(find.byIcon(Icons.check), findsNothing);
    expect(
      find.descendant(
        of: find.byType(AppBar),
        matching: find.byKey(const Key('scoreKeeper.renameTable')),
      ),
      findsOneWidget,
    );
    // The player cards are compact, so the add actions fit on screen.
    expect(
      tester.getRect(find.byKey(const Key('scoreKeeper.addPlayer'))).bottom,
      lessThanOrEqualTo(390),
    );

    await tester.tap(find.byType(BackButton));
    await settle(tester);
    expect(find.byKey(const Key('scoreKeeper.renameTable')), findsNothing);
    expect(find.byKey(const Key('scoreKeeper.edit')), findsOneWidget);
  });
}
