import 'package:cards/models/app/app_theme.dart';
import 'package:cards/models/game/backend_model.dart';
import 'package:cards/models/game/game_model.dart';
import 'package:cards/screens/game/game_screen.dart';
import 'package:cards/widgets/player/player_zone_widget.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../helpers/test_helpers.dart';

/// Gives each player one revealed card worth the matching value of [scores].
void _dealScores(GameModel gameModel, List<int> scores) {
  for (final (int index, PlayerModel player) in gameModel.players.indexed) {
    player.hand = HandModel(1, 1, <CardModel>[
      CardModel(
        suit: '♥️',
        rank: '${scores[index]}',
        value: scores[index],
        isRevealed: true,
      ),
    ]);
  }
}

/// Names of the players the finished game shows as winners.
List<String> _winnerNames(GameModel gameModel) => gameModel.players
    .where(gameModel.isWinner)
    .map((PlayerModel player) => player.name)
    .toList();

Future<void> _pumpGame(WidgetTester tester, GameModel gameModel) async {
  await tester.pumpWidget(localizedApp(GameScreen(gameModel: gameModel)));
  await settle(tester);
}

void main() {
  setUp(() {
    isRunningOffLine = true;
    SharedPreferences.setMockInitialValues(<String, Object>{});
  });
  tearDown(() => isRunningOffLine = false);

  testWidgets('the results fit a phone screen', (WidgetTester tester) async {
    setScreen(tester, const Size(390, 844));

    final GameModel gameModel = newTestGame();
    await _pumpGame(tester, gameModel);

    gameModel.gameState = GameStates.gameOver;
    await settle(tester);

    expect(find.text('Game Over'), findsOneWidget);
    expect(find.text('Games Won'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('the last move made on this device declares the winner once', (
    WidgetTester tester,
  ) async {
    setScreen(tester, const Size(820, 1000));

    final GameModel gameModel = newTestGame();
    _dealScores(gameModel, <int>[9, 4]);
    await _pumpGame(tester, gameModel);
    await settle(tester);
    expect(_winnerNames(gameModel), isEmpty);
    expect(find.text('Game Over'), findsNothing);

    gameModel.gameState = GameStates.gameOver;
    await settle(tester);

    expect(find.text('Game Over'), findsOneWidget);
    expect(_winnerNames(gameModel), <String>['SUE']);

    // Later updates of the finished game do not stack more dialogs.
    gameModel.updatePlayerStatus(
      gameModel.players.first,
      gameModel.players.first.status,
    );
    await settle(tester);
    expect(find.text('Game Over'), findsOneWidget);
  });

  testWidgets('players who tie for the lowest score all win', (
    WidgetTester tester,
  ) async {
    setScreen(tester, const Size(820, 1000));

    final GameModel gameModel = newTestGame(
      names: <String>['BOB', 'SUE', 'TOM'],
    );
    _dealScores(gameModel, <int>[4, 9, 4]);
    await _pumpGame(tester, gameModel);

    gameModel.gameState = GameStates.gameOver;
    await settle(tester);

    expect(_winnerNames(gameModel), <String>['BOB', 'TOM']);
    expect(
      <Color>[
        for (final PlayerModel player in gameModel.players)
          playerBorderColor(gameModel, player),
      ],
      <Color>[AppTheme.paint, AppTheme.paint, AppTheme.alert],
    );
  });

  group('the player who starts the final round', () {
    for (final (
          String outcome,
          List<int> dealt,
          List<int> scores,
          List<String> winners,
        )
        in <(String, List<int>, List<int>, List<String>)>[
          (
            'keeps their points when they beat everyone',
            <int>[9, 4, 7],
            <int>[9, 4, 7],
            <String>['SUE'],
          ),
          (
            'doubles their points when someone beats them',
            <int>[9, 6, 5],
            <int>[9, 12, 5],
            <String>['TOM'],
          ),
          (
            'doubles their points when they only tie for the lowest',
            <int>[9, 6, 6],
            <int>[9, 12, 6],
            <String>['TOM'],
          ),
          (
            'never gains from doubling points below zero',
            <int>[9, -2, -2],
            <int>[9, -2, -2],
            <String>['SUE', 'TOM'],
          ),
        ]) {
      test(outcome, () {
        final GameModel gameModel = newTestGame(
          names: <String>['BOB', 'SUE', 'TOM'],
        );
        _dealScores(gameModel, dealt);
        gameModel.playerIdAttacking = 1;
        expect(gameModel.players.map(gameModel.scoreOf), dealt);

        gameModel.gameState = GameStates.gameOver;
        expect(gameModel.players.map(gameModel.scoreOf), scores);
        expect(_winnerNames(gameModel), winners);

        // Sorting the results keeps the penalty on the same player.
        gameModel.sortPlayersByScore();
        expect(
          gameModel.players.map(gameModel.scoreOf),
          List<int>.of(scores)..sort(),
        );
        expect(_winnerNames(gameModel), unorderedEquals(winners));
      });
    }

    testWidgets('sees the doubled points in the results', (
      WidgetTester tester,
    ) async {
      setScreen(tester, const Size(820, 1000));
      final GameModel gameModel = newTestGame();
      _dealScores(gameModel, <int>[21, 20]);
      await _pumpGame(tester, gameModel);

      gameModel.playerIdAttacking = 0;
      gameModel.gameState = GameStates.gameOver;
      await settle(tester);

      expect(
        find.descendant(of: find.byType(Dialog), matching: find.text('42')),
        findsOneWidget,
      );
      expect(_winnerNames(gameModel), <String>['SUE']);
    });
  });
}
