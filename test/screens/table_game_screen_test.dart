import 'dart:math';

import 'package:cards/models/app/app_theme.dart';
import 'package:cards/models/game/backend_model.dart';
import 'package:cards/models/game/memory_table_store.dart';
import 'package:cards/models/game/table_service.dart';
import 'package:cards/models/table_game/flip7_game.dart';
import 'package:cards/models/table_game/thirty_one_game.dart';
import 'package:cards/screens/table_game/table_game_screen.dart';
import 'package:cards/widgets/cards/round_card.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../helpers/test_helpers.dart';

const List<String> _names = <String>[
  'SAM',
  'MAYA',
  'LEO',
  'PRIYA',
  'JONAS',
  'ALEXANDER',
  'INES',
  'THEO',
];

const List<Size> _screens = <Size>[
  Size(320, 568),
  Size(390, 844),
  Size(844, 390),
  Size(1280, 800),
];

ThirtyOneGame _thirtyOne({int players = 2, String me = 'SAM'}) => ThirtyOneGame(
  roomName: 'room',
  tableId: 'table',
  tableName: 'TABLE',
  loginUserName: me,
  names: _names.sublist(0, players),
  random: Random(3),
);

Flip7Game _flip7({int players = 2, int seed = 3}) => Flip7Game(
  roomName: 'room',
  tableId: 'table',
  tableName: 'TABLE',
  loginUserName: 'SAM',
  names: _names.sublist(0, players),
  random: Random(seed),
);

Future<void> _pump(
  WidgetTester tester,
  TableGame game, {
  Size size = const Size(390, 844),
  Locale? locale,
}) async {
  setScreen(tester, size);
  await tester.pumpWidget(
    Theme(
      data: AppTheme.theme,
      child: localizedApp(TableGameScreen(game: game), locale: locale),
    ),
  );
  await settle(tester);
}

Future<void> _tap(WidgetTester tester, String key) async {
  await tester.tap(find.byKey(Key(key)));
  await settle(tester);
}

/// Cards shown at [height] or larger, face up.
Iterable<String> _openCards(WidgetTester tester) => tester
    .widgetList<RoundCard>(find.byType(RoundCard))
    .map((RoundCard card) => card.card)
    .nonNulls;

/// The button a person who sees only the screen would tap next.
Finder _nextMove(TableGame game) {
  for (final String key in <String>[
    'playFor.confirm',
    'tableGame.nextRound',
    'tableGame.playFor',
    if (game is Flip7Game && game.targets.isNotEmpty)
      'flip7.target${game.targets.last}',
    if (game is Flip7Game && game.pointsOf(game.actingIndex) > 20) 'flip7.stay',
    'flip7.flip',
    if (game is ThirtyOneGame && game.phase == ThirtyOnePhase.discard)
      'thirtyOne.card0',
    if (game is ThirtyOneGame && game.canKnock && game.revision.isEven)
      'thirtyOne.knock',
    'thirtyOne.stock',
  ]) {
    final Finder button = find.byKey(Key(key));
    if (button.evaluate().isNotEmpty) {
      return button;
    }
  }
  return find.byKey(const Key('none'));
}

void main() {
  setUpAll(loadAppFonts);
  setUp(() {
    isRunningOffLine = true;
    TableService.store = MemoryTableStore();
    SharedPreferences.setMockInitialValues(<String, Object>{});
  });
  tearDown(() => isRunningOffLine = false);

  for (final Size size in _screens) {
    for (final int players in const <int>[2, 4, 8]) {
      testWidgets('31 fits $players players on $size in every step', (
        WidgetTester tester,
      ) async {
        final ThirtyOneGame game = _thirtyOne(players: players);
        await _pump(tester, game, size: size, locale: const Locale('fr'));
        expect(tester.takeException(), isNull);

        game.drawFromStock();
        await settle(tester);
        expect(tester.takeException(), isNull);
        game.discard(0);
        for (int i = 1; i < players && !game.isRoundOver; i++) {
          if (game.canKnock) {
            game.knock();
          } else {
            game
              ..takeDiscard()
              ..discard(0);
          }
          await settle(tester);
          expect(tester.takeException(), isNull);
        }
      });

      testWidgets('Flip 7 fits $players players on $size in every step', (
        WidgetTester tester,
      ) async {
        final Flip7Game game = _flip7(players: players);
        await _pump(tester, game, size: size, locale: const Locale('fr'));
        for (int i = 0; i < 40; i++) {
          if (game.isRoundOver) {
            game.startNextRound();
          } else if (game.phase == Flip7Phase.chooseTarget) {
            game.chooseTarget(game.targets.last);
          } else {
            game.flip();
          }
          await tester.pump();
          expect(tester.takeException(), isNull);
        }
      });
    }
  }

  testWidgets('a turn of 31 is played with taps', (WidgetTester tester) async {
    final ThirtyOneGame game = _thirtyOne();
    await _pump(tester, game);
    expect(game.actingIndex, 0);

    await _tap(tester, 'thirtyOne.discards');
    expect(game.hands[0], hasLength(4));
    // The card just taken has to stay.
    await _tap(tester, 'thirtyOne.card3');
    expect(game.hands[0], hasLength(4));
    await _tap(tester, 'thirtyOne.card0');
    expect(game.hands[0], hasLength(3));
    expect(game.actingIndex, 1);
  });

  testWidgets('hands of the others stay hidden until the round is over', (
    WidgetTester tester,
  ) async {
    final ThirtyOneGame game = _thirtyOne();
    await _pump(tester, game);
    expect(_openCards(tester), <String>[game.discards.last, ...game.hands[0]]);

    await _tap(tester, 'thirtyOne.knock');
    game
      ..drawFromStock()
      ..discard(0);
    await settle(tester);
    expect(game.isRoundOver, isTrue);
    expect(_openCards(tester), containsAll(game.hands[1]));

    await _tap(tester, 'tableGame.nextRound');
    expect(game.round, 2);
  });

  testWidgets('a turn can be played for somebody who is away', (
    WidgetTester tester,
  ) async {
    final ThirtyOneGame game = _thirtyOne();
    await _pump(tester, game);
    await _tap(tester, 'thirtyOne.stock');
    await _tap(tester, 'thirtyOne.card0');
    expect(game.actingIndex, 1);

    await _tap(tester, 'thirtyOne.stock');
    expect(game.hands[1], hasLength(3), reason: 'it is not their turn');
    expect(find.text('Waiting for MAYA to draw or knock.'), findsOneWidget);

    await _tap(tester, 'tableGame.playFor');
    await _tap(tester, 'playFor.confirm');
    await _tap(tester, 'tableGame.stopPlayFor');
    await _tap(tester, 'thirtyOne.stock');
    expect(game.hands[1], hasLength(3), reason: 'playing for MAYA stopped');

    await _tap(tester, 'tableGame.seat1');
    await _tap(tester, 'playFor.confirm');
    await _tap(tester, 'thirtyOne.stock');
    await _tap(tester, 'thirtyOne.card0');
    expect(game.actingIndex, 0);
    expect(_openCards(tester), <String>[game.discards.last, ...game.hands[0]]);
  });

  testWidgets('a turn of Flip 7 is played with taps', (
    WidgetTester tester,
  ) async {
    final Flip7Game game = _flip7(seed: 1);
    await _pump(tester, game);
    game
      ..hands = <List<String>>[
        <String>['5'],
        <String>['6'],
      ]
      ..stock = <String>['9', Flip7Card.freeze]
      ..notifyListeners();
    await settle(tester);

    await _tap(tester, 'flip7.flip');
    expect(find.text('Who has to stop now?'), findsOneWidget);
    await _tap(tester, 'flip7.target1');
    expect(find.text('Frozen'), findsOneWidget);
    await _tap(tester, 'flip7.flip');
    expect(find.text('This round: 14'), findsOneWidget);
    await _tap(tester, 'flip7.stay');
    expect(game.totals, <int>[14, 6]);
    expect(find.text('Round over'), findsOneWidget);
  });

  for (final String card in <String>[
    Flip7Card.freeze,
    Flip7Card.flipThree,
    Flip7Card.secondChance,
  ]) {
    testWidgets('a $card can be given for somebody who is away', (
      WidgetTester tester,
    ) async {
      // A game everybody left right after MAYA turned the card over.
      final Flip7Game saved = _flip7(players: 3, seed: 1)
        ..startGame()
        ..hands = <List<String>>[
          <String>['5'],
          <String>['6', if (card == Flip7Card.secondChance) card],
          <String>['7'],
        ]
        ..stock = <String>['0', '1', '2', '3', '4', card, '8']
        ..flip()
        ..flip();
      expect(saved.phase, Flip7Phase.chooseTarget);
      expect(saved.actingIndex, 1);
      await TableService.store.write('rooms/room', saved.toJson());

      final Flip7Game game = _flip7(players: 3);
      await _pump(tester, game);
      expect(find.textContaining('Waiting for MAYA to choose'), findsOneWidget);
      await _tap(tester, 'tableGame.playFor');
      await _tap(tester, 'playFor.confirm');
      await _tap(tester, 'flip7.target2');
      expect(game.phase, Flip7Phase.play);
      expect(game.actingIndex, isNot(1));
    });
  }

  testWidgets('one person can play a whole game for everyone', (
    WidgetTester tester,
  ) async {
    for (final TableGame game in <TableGame>[
      _flip7(players: 5),
      _thirtyOne(players: 5),
    ]) {
      TableService.store = MemoryTableStore();
      await tester.pumpWidget(const SizedBox.shrink());
      await _pump(tester, game);
      for (int i = 0; i < 2000 && !game.isGameOver; i++) {
        final Finder move = _nextMove(game);
        expect(move, findsOneWidget, reason: 'step $i has a way on');
        await tester.tap(move);
        await tester.pumpAndSettle();
      }
      expect(game.isGameOver, isTrue);
    }
  });

  testWidgets('the winner is shown first, and everyone can play again', (
    WidgetTester tester,
  ) async {
    final ThirtyOneGame game = _thirtyOne();
    await _pump(tester, game);
    game
      ..lives = <int>[0, 2]
      ..hands = <List<String>>[
        <String>['2S', '3H', '4D'],
        <String>['KS', 'QS', '9S'],
      ]
      ..stock = <String>['2C']
      ..knock()
      ..drawFromStock()
      ..discard(3);
    await settle(tester);

    expect(find.text('Game Over'), findsWidgets);
    expect(find.text('Lives Left'), findsOneWidget);
    expect(
      tester.getTopLeft(find.text('MAYA').last).dy,
      lessThan(tester.getTopLeft(find.text('SAM').last).dy),
    );
    // Leaving the results must not leave the table without a way on.
    await tester.tap(find.text('Exit'));
    await settle(tester);
    await _tap(tester, 'tableGame.playAgain');
    expect(game.isGameOver, isFalse);
    expect(game.lives, <int>[3, 3]);
  });
}
