import 'package:cards/gen/l10n/app_localizations.dart';
import 'package:cards/models/game/backend_model.dart';
import 'package:cards/models/game/game_history.dart';
import 'package:cards/models/game/game_model.dart';
import 'package:cards/models/game/game_styles.dart';
import 'package:cards/screens/game/game_screen.dart';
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

GameModel _newGame() => GameModel(
  gameStyle: GameStyles.frenchCards9,
  roomName: 'testRoom',
  roomHistory: <GameHistory>[],
  loginUserName: 'BOB',
  names: <String>['BOB', 'SUE'],
  cardsToDeal: 9,
  deck: DeckModel(numberOfDecks: 1, gameStyle: GameStyles.frenchCards9),
  isNewGame: true,
);

Future<void> _pumpGame(WidgetTester tester, GameModel gameModel) async {
  await tester.pumpWidget(
    MaterialApp(
      localizationsDelegates: AppLocalizations.localizationsDelegates,
      supportedLocales: AppLocalizations.supportedLocales,
      home: GameScreen(gameModel: gameModel),
    ),
  );
  await _settle(tester);
}

void main() {
  setUp(() {
    isRunningOffLine = true;
    SharedPreferences.setMockInitialValues(<String, Object>{});
  });
  tearDown(() => isRunningOffLine = false);

  testWidgets('the results fit a phone screen', (WidgetTester tester) async {
    tester.view.physicalSize = const Size(390, 844);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.reset);
    final GameModel gameModel = _newGame();
    await _pumpGame(tester, gameModel);

    gameModel.gameState = GameStates.gameOver;
    await _settle(tester);

    expect(find.text('Game Over'), findsOneWidget);
    expect(find.text('Games Won'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('the last move made on this device declares the winner once', (
    WidgetTester tester,
  ) async {
    tester.view.physicalSize = const Size(820, 1000);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.reset);
    final GameModel gameModel = _newGame();
    await _pumpGame(tester, gameModel);
    await _settle(tester);
    expect(find.text('Game Over'), findsNothing);

    gameModel.gameState = GameStates.gameOver;
    await _settle(tester);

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
    await _settle(tester);
    expect(find.text('Game Over'), findsOneWidget);
  });
}
