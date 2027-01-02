import 'dart:convert';
import 'dart:math';

import 'package:cards/models/table_game/thirty_one_game.dart';
import 'package:flutter_test/flutter_test.dart';

ThirtyOneGame _game({int players = 3, int seed = 1}) => ThirtyOneGame(
  roomName: 'room',
  tableId: 'table',
  tableName: 'TABLE',
  loginUserName: 'P0',
  names: <String>[for (int i = 0; i < players; i++) 'P$i'],
  random: Random(seed),
)..startGame();

/// A game where nobody was dealt 31, with these [hands].
ThirtyOneGame _with(List<List<String>> hands) {
  final ThirtyOneGame game = _game(players: hands.length);
  game
    ..phase = ThirtyOnePhase.draw
    ..lives = List<int>.filled(hands.length, ThirtyOneGame.startLives)
    ..hands = hands.map(List<String>.of).toList();
  return game;
}

const List<String> _low = <String>['2S', '3H', '4D'];
const List<String> _middle = <String>['9S', '8S', '2D'];
const List<String> _high = <String>['KS', 'QS', '9S'];

/// Takes a card from the stock and throws the same card away.
void _pass(ThirtyOneGame game) {
  game
    ..drawFromStock()
    ..discard(ThirtyOneGame.handSize);
}

void main() {
  test('a deck has 52 different cards', () {
    expect(ThirtyOneCard.deck().toSet(), hasLength(52));
  });

  test('only the best suit counts', () {
    expect(ThirtyOneCard.handPoints(<String>['AS', 'KS', 'XS']), 31);
    expect(ThirtyOneCard.handPoints(<String>['AS', 'KH', '9H']), 19);
    expect(ThirtyOneCard.handPoints(<String>['7S', '7H', '7D']), 7);
    expect(ThirtyOneCard.handPoints(<String>[]), 0);
  });

  test('deals three cards each and opens one', () {
    final ThirtyOneGame game = _game(players: 4);
    expect(
      game.hands.map((List<String> hand) => hand.length),
      everyElement(ThirtyOneGame.handSize),
    );
    expect(game.discards, hasLength(1));
    expect(game.stock, hasLength(52 - 13));
  });

  test('a card from the discard pile may not go straight back', () {
    final ThirtyOneGame game = _with(<List<String>>[_low, _middle, _high])
      ..discards = <String>['5C']
      ..takeDiscard();
    expect(game.canDiscard(ThirtyOneGame.handSize), isFalse);
    game.discard(ThirtyOneGame.handSize);
    expect(game.phase, ThirtyOnePhase.discard);
    game.discard(0);
    expect(game.hands[0], <String>['3H', '4D', '5C']);
    expect(game.discards.last, '2S');
    expect(game.actingIndex, 1);
  });

  test('a card drawn from the stock stays secret', () {
    final ThirtyOneGame game = _with(<List<String>>[_low, _middle, _high])
      ..drawFromStock();
    expect(game.events.single.cards, isEmpty);
  });

  test('after a knock everyone else has one turn', () {
    final ThirtyOneGame game = _with(<List<String>>[_middle, _low, _high])
      ..knock();
    expect(game.canKnock, isFalse);
    game.stock = <String>['2C', '2C', '2C'];
    _pass(game);
    expect(game.isRoundOver, isFalse);
    _pass(game);
    expect(game.phase, ThirtyOnePhase.roundOver);
    expect(game.livesLost, <int>[0, 1, 0]);
    expect(game.lives, <int>[3, 2, 3]);
  });

  test('a knocker who alone is lowest loses two lives', () {
    final ThirtyOneGame game = _with(<List<String>>[_low, _middle])..knock();
    game.stock = <String>['2C'];
    _pass(game);
    expect(game.livesLost, <int>[2, 0]);
  });

  test('a knocker who ties for lowest is safe', () {
    final ThirtyOneGame game = _with(<List<String>>[_low, _low, _high])
      ..knock();
    game.stock = <String>['2C', '2C'];
    _pass(game);
    _pass(game);
    expect(game.livesLost, <int>[0, 1, 0]);
  });

  test('31 ends the round and costs everyone else a life', () {
    final ThirtyOneGame game = _with(<List<String>>[
      _low,
      <String>['AS', 'KS', '2D'],
      _high,
    ])..knock();
    game
      ..stock = <String>['QS']
      ..drawFromStock()
      ..discard(2);
    expect(game.phase, ThirtyOnePhase.roundOver);
    expect(game.livesLost, <int>[1, 0, 1]);
    expect(game.events.single.type, GameEventType.has31);
  });

  test('a player without lives plays until they lose once more', () {
    final ThirtyOneGame game = _with(<List<String>>[_high, _low])
      ..lives = <int>[3, 1]
      ..knock();
    game.stock = <String>['2C'];
    _pass(game);
    expect(game.lives, <int>[3, 0]);
    expect(game.isIn(1), isTrue);
    expect(game.isGameOver, isFalse);

    game
      ..startNextRound()
      ..phase = ThirtyOnePhase.draw
      ..lives = <int>[3, 0]
      ..hands = <List<String>>[_low.toList(), _high.toList()]
      ..knock();
    expect(game.actingIndex, 0, reason: 'the next player starts round two');
    game.hands = <List<String>>[_high.toList(), _low.toList()];
    game.stock = <String>['2C'];
    _pass(game);
    expect(game.isGameOver, isTrue);
    expect(game.winnerIndex, 0);
    expect(game.scores, <int>[3, 0]);
  });

  test('an empty stock is refilled from the discards', () {
    final ThirtyOneGame game = _with(<List<String>>[_low, _middle])
      ..stock = <String>[]
      ..discards = <String>['5C', '6C', '7C']
      ..drawFromStock();
    expect(game.discards, <String>['7C']);
    expect(game.hands[0], hasLength(4));
    expect(game.stock, hasLength(1));
  });

  for (int players = 2; players <= 12; players++) {
    test('$players players finish a game through saved states', () {
      for (int seed = 0; seed < 20; seed++) {
        final Random random = Random(seed);
        ThirtyOneGame game = _game(players: players, seed: seed);
        int moves = 0;
        while (!game.isGameOver) {
          expect(++moves, lessThan(20000));
          if (game.isRoundOver) {
            game.startNextRound();
          } else if (game.phase == ThirtyOnePhase.discard) {
            final int index = random.nextInt(4);
            game.discard(index);
          } else if (random.nextInt(8) == 0 && game.canKnock) {
            game.knock();
          } else if (random.nextBool()) {
            game.drawFromStock();
          } else {
            game.takeDiscard();
          }
          expect(
            game.stock.length +
                game.discards.length +
                game.hands.expand((List<String> hand) => hand).length,
            players > 9 ? 104 : 52,
          );
          expect(game.isIn(game.actingIndex) || game.isRoundOver, isTrue);
          final String saved = jsonEncode(game.toJson());
          game = ThirtyOneGame(
            roomName: 'room',
            tableId: 'table',
            tableName: 'TABLE',
            loginUserName: 'P0',
            names: game.names,
            random: random,
          )..loadJson(jsonDecode(saved) as Map<String, dynamic>);
          expect(jsonEncode(game.toJson()), saved);
        }
        expect(game.lives.where((int count) => count >= 0), hasLength(1));
      }
    });
  }

  test('only an unfinished game of the same players can be resumed', () {
    final ThirtyOneGame game = _game();
    final Map<String, dynamic> saved =
        jsonDecode(jsonEncode(game.toJson())) as Map<String, dynamic>;
    expect(_game().canResume(saved), isTrue);
    expect(_game(players: 2).canResume(saved), isFalse);
    expect(
      _game().canResume(<String, dynamic>{...saved, 'phase': 'gameOver'}),
      isFalse,
    );
    expect(
      _game().canResume(<String, dynamic>{
        'invitees': <String>['P0'],
      }),
      isFalse,
    );
  });
}
