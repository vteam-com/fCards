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
      <Color>[Colors.green, Colors.green, Colors.red],
    );
  });
}
