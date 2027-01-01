import 'package:cards/models/game/backend_model.dart';
import 'package:cards/models/game/game_model.dart';
import 'package:cards/screens/game/game_screen.dart';
import 'package:cards/widgets/cards/card_pile_widget.dart';
import 'package:cards/widgets/cards/mini_card_widget.dart';
import 'package:cards/widgets/player/mini_player_tile.dart';
import 'package:cards/widgets/player/player_zone_widget.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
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

/// Shows a game between the first [playerCount] names on a phone.
Future<GameModel> _pumpGame(
  WidgetTester tester,
  int playerCount, {
  Size size = const Size(390, 844),
}) async {
  setScreen(tester, size);
  final GameModel gameModel = newTestGame(
    names: _names.sublist(0, playerCount),
  );
  await tester.pumpWidget(localizedApp(GameScreen(gameModel: gameModel)));
  await settle(tester);
  return gameModel;
}

/// The player whose cards are shown at full size.
PlayerModel _largePlayer(WidgetTester tester) =>
    tester.widget<PlayerZoneWidget>(find.byType(PlayerZoneWidget)).player;

/// Positions of the cards outlined in the mini table.
List<CardModel> _outlinedCards(WidgetTester tester) => tester
    .widgetList<MiniCardWidget>(find.byType(MiniCardWidget))
    .where((MiniCardWidget card) => card.isHighlighted)
    .map((MiniCardWidget card) => card.card)
    .toList();

void main() {
  setUp(() {
    isRunningOffLine = true;
    SharedPreferences.setMockInitialValues(<String, Object>{});
  });
  tearDown(() => isRunningOffLine = false);

  for (final Size size in const <Size>[
    Size(320, 568),
    Size(390, 844),
    Size(440, 956),
  ]) {
    for (final int playerCount in const <int>[2, 4, 5, 8]) {
      testWidgets('fits $playerCount players on $size without scrolling', (
        WidgetTester tester,
      ) async {
        final GameModel gameModel = await _pumpGame(
          tester,
          playerCount,
          size: size,
        );

        expect(tester.takeException(), isNull);
        expect(find.byType(MiniPlayerTile), findsNWidgets(playerCount));
        expect(
          find.byType(MiniCardWidget),
          findsNWidgets(playerCount * gameModel.players.first.hand.length),
        );
        expect(find.byType(Scrollable), findsNothing);
        final Rect screen = Offset.zero & size;
        for (final Element card in find.byType(MiniCardWidget).evaluate()) {
          final Rect rect = tester.getRect(find.byWidget(card.widget));
          expect(screen.contains(rect.topLeft), isTrue);
          expect(screen.contains(rect.bottomRight), isTrue);
        }
        final Rect zone = tester.getRect(find.byType(PlayerZoneWidget));
        expect(zone.bottom, lessThanOrEqualTo(size.height));
      });
    }
  }

  testWidgets('shows a tapped player at full size and returns', (
    WidgetTester tester,
  ) async {
    await _pumpGame(tester, 4);
    expect(_largePlayer(tester).name, 'SAM');
    expect(find.byKey(const Key('phoneTable.myCards')), findsNothing);

    await tester.tap(find.byKey(const Key('miniTable.player2')));
    await settle(tester);
    expect(_largePlayer(tester).name, 'LEO');

    await tester.tap(find.byKey(const Key('phoneTable.myCards')));
    await settle(tester);
    expect(_largePlayer(tester).name, 'SAM');
  });

  testWidgets('returns to own cards when the own turn starts', (
    WidgetTester tester,
  ) async {
    final GameModel gameModel = await _pumpGame(tester, 3);
    gameModel.setActivePlayer(1);
    gameModel.notifyListeners();
    await settle(tester);
    await tester.tap(find.byKey(const Key('miniTable.player1')));
    await settle(tester);

    gameModel.setActivePlayer(2);
    gameModel.notifyListeners();
    await settle(tester);
    expect(_largePlayer(tester).name, 'MAYA');

    gameModel.setActivePlayer(0);
    gameModel.notifyListeners();
    await settle(tester);
    expect(_largePlayer(tester).name, 'SAM');
  });

  testWidgets('keeps both piles in view while waiting', (
    WidgetTester tester,
  ) async {
    final GameModel gameModel = await _pumpGame(tester, 3);
    gameModel.setActivePlayer(1);
    gameModel.notifyListeners();
    await settle(tester);

    expect(find.text('MAYA is playing'), findsOneWidget);
    expect(find.byType(CardPileWidget), findsNWidgets(2));
    expect(gameModel.deck.cardsDeckPile.last.isRevealed, isFalse);
    expect(gameModel.deck.cardsDeckDiscarded.last.isRevealed, isTrue);

    // Tapping a pile out of turn draws nothing.
    final int cardsLeft = gameModel.deck.cardsDeckPile.length;
    await tester.tap(find.byType(CardPileWidget).first);
    await settle(tester);
    expect(gameModel.deck.cardsDeckPile, hasLength(cardsLeft));
    expect(gameModel.gameState, GameStates.pickCardFromEitherPiles);
  });

  testWidgets('outlines the card that changed last', (
    WidgetTester tester,
  ) async {
    final GameModel gameModel = await _pumpGame(tester, 2);
    expect(_outlinedCards(tester), isEmpty);

    final HandModel hand = gameModel.players[1].hand;
    final int hidden = List<int>.generate(
      hand.length,
      (int i) => i,
    ).firstWhere((int i) => !hand[i].isRevealed);
    hand[hidden].isRevealed = true;
    gameModel.notifyListeners();
    await settle(tester);

    expect(_outlinedCards(tester), <CardModel>[hand[hidden]]);
  });

  testWidgets('announces who is playing', (WidgetTester tester) async {
    final SemanticsHandle handle = tester.ensureSemantics();
    final GameModel gameModel = await _pumpGame(tester, 2);
    final int points = gameModel.players[0].sumOfRevealedCards;
    expect(find.bySemanticsLabel('SAM is playing, $points'), findsOneWidget);
    handle.dispose();
  });
}
