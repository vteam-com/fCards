import 'dart:convert';
import 'dart:math';

import 'package:cards/models/table_game/flip7_game.dart';
import 'package:flutter_test/flutter_test.dart';

Flip7Game _newGame(int players, Random random) => Flip7Game(
  roomName: 'room',
  tableId: 'table',
  tableName: 'TABLE',
  loginUserName: 'P0',
  names: <String>[for (int i = 0; i < players; i++) 'P$i'],
  random: random,
);

/// A game whose players were dealt [dealt] in turn, and who will then flip
/// [next] in this order.
Flip7Game _with(List<String> dealt, [List<String> next = const <String>[]]) {
  final _StackedGame game = _StackedGame(dealt.length, <String>[
    ...dealt,
    ...next,
  ])..startGame();
  return game;
}

/// A game with a known order of cards.
class _StackedGame extends Flip7Game {
  _StackedGame(int players, this.order)
    : super(
        roomName: 'room',
        tableId: 'table',
        tableName: 'TABLE',
        loginUserName: 'P0',
        names: <String>[for (int i = 0; i < players; i++) 'P$i'],
      );

  final List<String> order;

  @override
  void resetPlayers() {
    super.resetPlayers();
    stock = <String>[...stock, ...order.reversed];
  }
}

void main() {
  test('a deck has the 94 cards of the game', () {
    final List<String> deck = Flip7Card.deck();
    expect(deck, hasLength(94));
    expect(deck.where(Flip7Card.isNumber), hasLength(79));
    expect(deck.where((String card) => card == '12'), hasLength(12));
    expect(deck.where((String card) => card == '0'), hasLength(1));
    expect(deck.where(Flip7Card.actions.contains), hasLength(9));
  });

  test('only the numbers double, then bonuses are added', () {
    expect(Flip7Card.points(<String>['5', '10', 'x2', '+4']), 34);
    expect(Flip7Card.points(<String>['x2']), 0);
    expect(Flip7Card.points(<String>['+10']), 10);
    expect(
      Flip7Card.points(<String>['0', '1', '2', '3', '4', '5', '6', 'x2']),
      57,
    );
    expect(Flip7Card.points(<String>['8', Flip7Card.secondChance]), 8);
  });

  test('deals one card each and starts with the first player', () {
    final Flip7Game game = _with(<String>['5', '+4', '7']);
    expect(game.hands, <List<String>>[
      <String>['5'],
      <String>['+4'],
      <String>['7'],
    ]);
    expect(game.actingIndex, 0);
    expect(game.phase, Flip7Phase.play);
  });

  test('a repeated number busts, staying keeps the points', () {
    final Flip7Game game = _with(<String>['5', '6'], <String>['5', '9'])
      ..flip();
    expect(game.statuses[0], Flip7Status.busted);
    expect(game.pointsOf(0), 0);
    expect(game.actingIndex, 1);
    game
      ..flip()
      ..stay();
    expect(game.phase, Flip7Phase.roundOver);
    expect(game.totals, <int>[0, 15]);
  });

  test('a second chance saves its player once', () {
    final Flip7Game game = _with(
      <String>['5', '6'],
      <String>[Flip7Card.secondChance, '7', '5', '8', '5'],
    );
    for (int i = 0; i < 3; i++) {
      game.flip();
    }
    expect(game.hands[0], <String>['5']);
    expect(game.statuses[0], Flip7Status.playing);
    game
      ..flip()
      ..flip();
    expect(game.statuses[0], Flip7Status.busted);
  });

  test('a second second chance goes to somebody else', () {
    final Flip7Game game = _with(
      <String>['5', '6', '7'],
      <String>[Flip7Card.secondChance, '1', '2', Flip7Card.secondChance],
    );
    for (int i = 0; i < 4; i++) {
      game.flip();
    }
    expect(game.phase, Flip7Phase.chooseTarget);
    expect(game.actingIndex, 0);
    expect(game.targets, <int>[1, 2]);
    game.chooseTarget(2);
    expect(game.hands[2], contains(Flip7Card.secondChance));
    expect(game.actingIndex, 1);
  });

  test('freeze stops a player who keeps the points', () {
    final Flip7Game game = _with(
      <String>['5', '6', '7'],
      <String>[Flip7Card.freeze],
    )..flip();
    expect(game.targets, <int>[0, 1, 2]);
    game.chooseTarget(1);
    expect(game.statuses[1], Flip7Status.frozen);
    expect(game.pointsOf(1), 6);
    expect(game.actingIndex, 2);
  });

  test('the last player gets their own action card', () {
    final Flip7Game game =
        _with(<String>['5', '6'], <String>['1', Flip7Card.freeze])
          ..stay()
          ..flip()
          ..flip();
    expect(game.statuses[1], Flip7Status.frozen);
    expect(game.totals, <int>[5, 7]);
  });

  test('flip three plays its action cards afterwards', () {
    final Flip7Game game = _with(
      <String>['5', '6', '7'],
      <String>[Flip7Card.flipThree, '1', Flip7Card.freeze, '2'],
    )..flip();
    game.chooseTarget(1);
    expect(game.hands[1], <String>['6', '1', '2']);
    expect(game.phase, Flip7Phase.chooseTarget);
    expect(game.pendingCard, Flip7Card.freeze);
    expect(game.actingIndex, 1);
    game.chooseTarget(0);
    expect(game.statuses[0], Flip7Status.frozen);
    expect(game.actingIndex, 1);
  });

  test('flip three stops at a bust and drops its action cards', () {
    final Flip7Game game = _with(
      <String>['5', '6', '7'],
      <String>[Flip7Card.flipThree, Flip7Card.freeze, '6', '9'],
    )..flip();
    game.chooseTarget(1);
    expect(game.statuses[1], Flip7Status.busted);
    expect(game.phase, Flip7Phase.play);
    expect(game.stock.last, '9');
  });

  test('action cards are played during the deal', () {
    final Flip7Game game = _with(<String>[Flip7Card.freeze, '6', '7']);
    expect(game.phase, Flip7Phase.chooseTarget);
    expect(game.actingIndex, 0);
    game.chooseTarget(1);
    expect(game.hands, <List<String>>[
      <String>[],
      <String>[],
      <String>['6'],
    ]);
    expect(game.actingIndex, 0);
    expect(game.canStay, isFalse);
  });

  test('seven different numbers end the round for everyone', () {
    final Flip7Game game = _with(
      <String>['1', '12'],
      <String>['2', '3', '4', '5', '6', '7'],
    );
    game.flip();
    game.stay();
    for (int i = 0; i < 5; i++) {
      game.flip();
    }
    expect(game.phase, Flip7Phase.roundOver);
    expect(game.totals, <int>[43, 12]);
    expect(game.events.last.type, GameEventType.flippedSeven);
  });

  test('a tie at the top plays another round', () {
    final Flip7Game game = _with(<String>['5', '5'])
      ..totals = <int>[200, 200]
      ..stay()
      ..stay();
    expect(game.phase, Flip7Phase.roundOver);
    final Flip7Game decided = _with(<String>['5', '6'])
      ..totals = <int>[200, 200]
      ..stay()
      ..stay();
    expect(decided.isGameOver, isTrue);
    expect(decided.winnerIndex, 1);
  });

  for (int players = 2; players <= 14; players++) {
    test('$players players finish a game through saved states', () {
      for (int seed = 0; seed < 20; seed++) {
        final Random random = Random(seed);
        Flip7Game game = _newGame(players, random)..startGame();
        final int cardCount = players > 12 ? 188 : 94;
        int moves = 0;
        while (!game.isGameOver) {
          expect(++moves, lessThan(20000));
          if (game.isRoundOver) {
            game.startNextRound();
          } else if (game.phase == Flip7Phase.chooseTarget) {
            game.chooseTarget(
              game.targets[random.nextInt(game.targets.length)],
            );
          } else if (game.canStay && random.nextInt(4) == 0) {
            game.stay();
          } else {
            game.flip();
          }
          final Map<String, dynamic> saved =
              jsonDecode(jsonEncode(game.toJson())) as Map<String, dynamic>;
          // Every card is somewhere.
          expect(_countCards(saved), cardCount);
          if (!game.isRoundOver) {
            expect(game.statuses[game.actingIndex], Flip7Status.playing);
          }
          game = _newGame(players, random)..loadJson(saved);
          expect(jsonEncode(game.toJson()), jsonEncode(saved));
        }
      }
    });
  }
}

int _countCards(Map<String, dynamic> saved) {
  int count(Object? cards) => GameEvent.splitCards(cards).length;
  int total =
      count(saved['stock']) + count(saved['discards']) + count(saved['card']);
  for (final dynamic player in saved['players'] as List<dynamic>) {
    total += count((player as Map<String, dynamic>)['cards']);
  }
  for (final dynamic flips in saved['forced'] as List<dynamic>) {
    total += count((flips as Map<String, dynamic>)['deferred']);
  }
  return total + (saved['waiting'] as List<dynamic>).length;
}
