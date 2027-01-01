import 'package:cards/models/game/game_history.dart';
import 'package:cards/models/game/backend_model.dart';
import 'package:cards/models/game/game_model.dart';
import 'package:cards/models/game/game_styles.dart';
import 'package:flutter_test/flutter_test.dart';

import 'golf_game_model_test.dart';

void main() {
  final testPlayers = ['Player1', 'Player2'];

  GameModel getNewSkyjoInstance() {
    return GameModel(
      gameStyle: GameStyles.skyjo,
      roomName: 'testRoom',
      roomHistory: [],
      loginUserName: testPlayers.first,
      names: testPlayers,
      cardsToDeal: 12,
      deck: DeckModel(numberOfDecks: 1, gameStyle: GameStyles.skyjo),
      isNewGame: true,
    );
  }

  GameModel getNewInstanceFrench9Cards() {
    return GameModel(
      gameStyle: GameStyles.frenchCards9,
      roomName: 'testRoom',
      roomHistory: [],
      loginUserName: testPlayers.first,
      names: testPlayers,
      cardsToDeal: 9,
      deck: DeckModel(numberOfDecks: 1, gameStyle: GameStyles.frenchCards9),
      isNewGame: true,
    );
  }

  group('GameModel Initialization', () {
    test('should initialize with correct number of players', () {
      final gameModel = getNewSkyjoInstance();
      expect(gameModel.players.length, equals(2));
      expect(gameModel.getPlayersNames(), equals(testPlayers));
    });

    test('should start with correct game state', () {
      final gameModel = getNewSkyjoInstance();
      expect(gameModel.gameState, equals(GameStates.pickCardFromEitherPiles));
    });

    test('should deal correct number of cards to players', () {
      final gameModel = getNewSkyjoInstance();
      for (var player in gameModel.players) {
        expect(player.hand.length, equals(12));
      }
    });

    test('gameModel == gameModel, hash, toString', () {
      final gameModel1 = getNewSkyjoInstance();
      final gameModel2 = getNewInstanceFrench9Cards();

      expect(gameModel1 == gameModel1, true);
      expect(gameModel2 == gameModel2, true);
      expect(gameModel1 == gameModel2, false);

      expect(gameModel1.hashCode == gameModel1.hashCode, true);
      expect(gameModel2.hashCode == gameModel2.hashCode, true);
      expect(gameModel1.hashCode == gameModel2.hashCode, false);

      expect(gameModel1.toString() == gameModel1.toString(), true);
      expect(gameModel2.toString() == gameModel2.toString(), true);
      expect(gameModel1.toString() == gameModel2.toString(), false);
    });
  });

  group('Game State Management', () {
    test('should notify listeners for online game state changes', () {
      final gameModel = getNewSkyjoInstance();
      final bool previousIsRunningOffLine = isRunningOffLine;
      final bool previousBackendReady = backendReady;
      int notificationCount = 0;

      isRunningOffLine = false;
      backendReady = false;
      gameModel.addListener(() {
        notificationCount += 1;
      });

      gameModel.gameState =
          GameStates.swapTopDeckCardWithAnyCardsInHandOrDiscard;

      expect(
        notificationCount,
        1,
        reason: 'Local listeners should rebuild before backend sync completes',
      );

      isRunningOffLine = previousIsRunningOffLine;
      backendReady = previousBackendReady;
    });

    test('should properly track active player', () {
      final gameModel = getNewSkyjoInstance();
      expect(gameModel.playerIdPlaying, equals(0));
      gameModel.setActivePlayer(1);
      expect(gameModel.playerIdPlaying, equals(1));

      final win1 = GameHistory.fromJson({
        'date': DateTime.now(),
        'playersNames': [testPlayers.first],
      });
      gameModel.roomHistory.add(win1);
      final List<DateTime> wins = gameModel.getWinsForPlayerName(
        testPlayers.first,
      );
      expect(wins.length, 1);
    });

    test('should correctly identify final turn state', () {
      final gameModel = getNewSkyjoInstance();
      expect(gameModel.isFinalTurn, isFalse);
      gameModel.playerIdAttacking = 1;
      expect(gameModel.isFinalTurn, isTrue);
    });

    test('Player status', () {
      final gameModel = getNewSkyjoInstance();
      gameModel.updatePlayerStatus(
        gameModel.players.first,
        PlayerStatus(emoji: '', phrase: 'test'),
      );
      expect(gameModel.players.first.status.phrase, 'test');
    });
  });

  group('JSON Serialization', () {
    test('should correctly serialize to JSON', () {
      final gameModel = getNewSkyjoInstance();
      final json = gameModel.toJson();

      expect(json['players'], isNotNull);
      expect(json['deck'], isNotNull);
      expect(json['playerIdPlaying'], equals(gameModel.playerIdPlaying));
      expect(json['state'], equals(gameModel.gameState.toString()));
    });

    test('should accept whole numbers sent as doubles by WebAssembly', () {
      final gameModel = getNewSkyjoInstance();
      gameModel.fromJson({
        'deck': {
          'numberOfDecks': 2.0,
          'cardsDeckPile': [
            {'rank': '-2', 'suit': '', 'value': -2.0},
          ],
        },
        'playerIdPlaying': 1.0,
        'playerIdAttacking': 0.0,
        'players': [
          for (final String name in testPlayers)
            {
              'name': name,
              'hand': [
                {'rank': '12', 'suit': '', 'value': 12.0},
              ],
            },
        ],
      });

      expect(gameModel.deck.numberOfDecks, 2);
      expect(gameModel.deck.cardsDeckPile.single.value, -2);
      expect(gameModel.playerIdPlaying, 1);
      expect(gameModel.playerIdAttacking, 0);
      expect(gameModel.players.first.hand.first.value, 12);
    });

    test('should correctly deserialize from JSON', () {
      final newGameModel = GameModel(
        gameStyle: GameStyles.skyjo,
        roomName: 'testRoom',
        roomHistory: [],
        loginUserName: testPlayers.first,
        names: testPlayers,
        cardsToDeal: 9,
        deck: DeckModel(numberOfDecks: 1, gameStyle: GameStyles.skyjo),
      );

      newGameModel.fromJson({
        'deck': {
          'cardsDeckDiscarded': [
            {'rank': 'K', 'suit': '♥️', 'value': 0},
            {'rank': '7', 'suit': '♣️'},
            {'rank': '5', 'suit': '♠️'},
            {'rank': '4', 'suit': '♦️'},
            {'rank': '6', 'suit': '♦️'},
            {'rank': '7', 'suit': '♦️'},
            {'rank': 'J', 'suit': '♦️', 'value': 11},
            {'rank': 'Q', 'suit': '♠️', 'value': 12},
            {'rank': '9', 'suit': '♥️'},
            {'rank': '9', 'suit': '♦️'},
            {'isRevealed': true, 'rank': '3', 'suit': '♠️'},
            {'isRevealed': true, 'rank': '5', 'suit': '♦️'},
          ],
          'cardsDeckPile': [
            {'rank': 'K', 'suit': '♦️', 'value': 0},
            {'rank': 'X', 'suit': '♣️', 'value': 10},
            {'rank': '3', 'suit': '♥️'},
            {'rank': '7', 'suit': '♥️'},
            {'rank': '2', 'suit': '♣️'},
            {'rank': '3', 'suit': '♦️'},
            {'rank': 'A', 'suit': '♦️', 'value': 1},
            {'rank': 'J', 'suit': '♣️', 'value': 11},
            {'rank': '2', 'suit': '♥️'},
            {'rank': '5', 'suit': '♥️'},
            {'rank': 'A', 'suit': '♥️', 'value': 1},
            {'rank': '4', 'suit': '♠️'},
            {'rank': 'Q', 'suit': '♣️', 'value': 12},
            {'rank': '2', 'suit': '♦️'},
            {'rank': 'J', 'suit': '♠️', 'value': 11},
            {'rank': '8', 'suit': '♣️'},
            {'rank': '8', 'suit': '♥️'},
            {'rank': 'K', 'suit': '♠️', 'value': 0},
            {'rank': '4', 'suit': '♣️'},
            {'rank': '4', 'suit': '♥️'},
            {'rank': '9', 'suit': '♣️'},
            {'rank': '8', 'suit': '♦️'},
            {'rank': 'X', 'suit': '♦️', 'value': 10},
            {'rank': '6', 'suit': '♥️'},
          ],
          'numberOfDecks': 1,
        },
        'invitees': ['JP', 'GILLES'],
        'playerIdAttacking': -1,
        'playerIdPlaying': 1,
        'players': [
          {
            'hand': [
              {'isRevealed': true, 'rank': 'K', 'suit': '♣️', 'value': 0},
              {'isRevealed': true, 'rank': 'J', 'suit': '♥️', 'value': 11},
              {'rank': 'X', 'suit': '♥️', 'value': 10},
              {'isRevealed': true, 'rank': 'Q', 'suit': '♥️', 'value': 12},
              {'isRevealed': true, 'rank': '§', 'suit': '*', 'value': -2},
              {'isRevealed': true, 'rank': 'Q', 'suit': '♦️', 'value': 12},
              {'isRevealed': true, 'rank': '8', 'suit': '♠️'},
              {'isRevealed': true, 'rank': 'A', 'suit': '♠️', 'value': 1},
              {'rank': '9', 'suit': '♠️'},
            ],
            'name': 'JP',
            'status': {'emoji': '', 'phrase': ''},
          },
          {
            'hand': [
              {'isRevealed': true, 'rank': 'X', 'suit': '♠️', 'value': 10},
              {'isRevealed': true, 'rank': '5', 'suit': '♣️'},
              {'isRevealed': true, 'rank': '3', 'suit': '♣️'},
              {'isRevealed': true, 'rank': '§', 'suit': '*', 'value': -2},
              {'isRevealed': true, 'rank': 'A', 'suit': '♣️', 'value': 1},
              {'isRevealed': true, 'rank': '7', 'suit': '♠️'},
              {'isRevealed': true, 'rank': '6', 'suit': '♣️'},
              {'rank': '2', 'suit': '♠️'},
              {'rank': '6', 'suit': '♠️'},
            ],
            'name': 'GILLES',
            'status': {'emoji': '', 'phrase': ''},
          },
        ],
        'state': 'GameStates.pickCardFromEitherPiles',
      });

      final gameModel = getNewSkyjoInstance();
      expect(newGameModel.players.length, equals(gameModel.players.length));
      expect(newGameModel.gameState, equals(gameModel.gameState));
      expect(newGameModel.players.first.sumOfRevealedCards, 42);

      final context = MockBuildContext();

      // Move top card of the deck pile to the first card of the first player
      newGameModel.onDropCardOnCard(
        context,
        newGameModel.deck.cardsDeckPile.last,
        newGameModel.players.first.hand.first,
      );

      // flip first card
      // gameModel.moveToNextPlayer(context);
      newGameModel.players.first.isActivePlayer = true;
      newGameModel.deck.cardsDeckPile.last.isRevealed = true;
      newGameModel.gameState = GameStates.revealOneHiddenCard;
      newGameModel.players.first.hand.first.isRevealed = false;

      newGameModel.swapCardWithTopPile(newGameModel.players.first, 0);
      newGameModel.swapDragCardOnPlayersTargetCard(
        context,
        newGameModel.players.first.hand.first,
      );

      // execute the "reveal card" code
      newGameModel.players.first.hand.first.isRevealed = false;
      newGameModel.revealCard(context, newGameModel.players.first, 0);
      final output = newGameModel.toString();
      expect(output.isEmpty, isFalse);
    });
  });

  group('Game Link Generation', () {
    test('should generate correct game link', () {
      final gameModel = getNewSkyjoInstance();
      // because this is running in a none-browser mode the expected url will be empty
      expect(gameModel.getLinkToGame(), equals(''));
    });
  });

  group('Player Management', () {
    test('should get correct player name', () {
      final gameModel = getNewSkyjoInstance();
      expect(gameModel.getPlayerName(0), equals('Player1'));
      expect(gameModel.getPlayerName(1), equals('Player2'));
      expect(gameModel.getPlayerName(-1), equals('No one'));
    });

    test('should track revealed cards correctly', () {
      final gameModel = getNewSkyjoInstance();
      final PlayerModel player = gameModel.players.first;
      player.hand.revealAllCards();

      expect(gameModel.areAllCardRevealed(0), isTrue);
    });
  });
}
