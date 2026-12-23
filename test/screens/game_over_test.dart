import 'package:cards/models/game/backend_model.dart';
import 'package:cards/models/game/game_model.dart';
import 'package:cards/screens/game/game_screen.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../helpers/test_helpers.dart';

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
    await _pumpGame(tester, gameModel);
    await settle(tester);
    expect(find.text('Game Over'), findsNothing);

    gameModel.gameState = GameStates.gameOver;
    await settle(tester);

    expect(find.text('Game Over'), findsOneWidget);
    expect(
      gameModel.players.where((PlayerModel player) => player.isWinner),
      hasLength(1),
    );

    // Later updates of the finished game do not stack more dialogs.
    gameModel.updatePlayerStatus(
      gameModel.players.first,
      gameModel.players.first.status,
    );
    await settle(tester);
    expect(find.text('Game Over'), findsOneWidget);
  });
}
