import 'package:cards/gen/l10n/app_localizations.dart';
import 'package:cards/models/app/constants_layout.dart';
import 'package:cards/models/game/backend_model.dart';
import 'package:cards/models/game/game_model.dart';
import 'package:cards/screens/game/game_screen.dart';
import 'package:cards/widgets/cards/card_pile_widget.dart';
import 'package:cards/widgets/cards/mini_card_widget.dart';
import 'package:cards/widgets/player/mini_player_tile.dart';
import 'package:cards/widgets/player/player_zone_widget.dart';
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

/// Makes it the turn of the player at [index].
Future<void> _giveTurn(
  WidgetTester tester,
  GameModel gameModel,
  int index,
) async {
  gameModel.setActivePlayer(index);
  gameModel.notifyListeners();
  await settle(tester);
}

/// Taps the player at [index] and confirms to play for them.
Future<void> _playFor(WidgetTester tester, int index) async {
  await tester.tap(find.byKey(Key('miniTable.player$index')));
  await settle(tester);
  await tester.tap(find.byKey(const Key('playFor.confirm')));
  await settle(tester);
}

/// Positions of the cards outlined in the mini table.
List<CardModel> _outlinedCards(WidgetTester tester) => tester
    .widgetList<MiniCardWidget>(find.byType(MiniCardWidget))
    .where((MiniCardWidget card) => card.isHighlighted)
    .map((MiniCardWidget card) => card.card)
    .toList();

/// Checks that [text], which is at least 18 points, is never drawn smaller
/// than the app's body text.
void _expectReadable(WidgetTester tester, String text) {
  final Finder finder = find.text(text);
  expect(finder, findsOneWidget);
  final RenderBox box = tester.renderObject<RenderBox>(finder);
  final double scale = tester.getRect(finder).height / box.size.height;
  expect(
    scale * ConstLayout.textSubtitle,
    greaterThanOrEqualTo(ConstLayout.textBody),
  );
}

void main() {
  // The default test font is far wider than the app's, which would wrap and
  // shrink text that fits on a real phone.
  setUpAll(loadAppFonts);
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

  testWidgets('keeps own cards large while others play', (
    WidgetTester tester,
  ) async {
    final GameModel gameModel = await _pumpGame(tester, 3);
    for (final int playing in const <int>[1, 2]) {
      await _giveTurn(tester, gameModel, playing);
      expect(_largePlayer(tester).name, 'SAM');
      expect(find.byKey(const Key('playFor.stop')), findsNothing);
    }

    // LEO is playing, so a tap on MAYA, who waits, does nothing.
    await tester.tap(find.byKey(const Key('miniTable.player1')));
    await settle(tester);
    expect(find.byType(AlertDialog), findsNothing);
    expect(_largePlayer(tester).name, 'SAM');
  });

  testWidgets('plays one turn for someone else once confirmed', (
    WidgetTester tester,
  ) async {
    final GameModel gameModel = await _pumpGame(tester, 3);
    await _giveTurn(tester, gameModel, 1);

    await tester.tap(find.byKey(const Key('miniTable.player1')));
    await settle(tester);
    expect(find.text('Play for MAYA?'), findsOneWidget);
    await tester.tap(find.text('Cancel'));
    await settle(tester);
    expect(_largePlayer(tester).name, 'SAM');

    await _playFor(tester, 1);
    expect(_largePlayer(tester).name, 'MAYA');
    expect(find.text('Playing for MAYA'), findsOneWidget);
    await tester.tap(find.byType(CardPileWidget).first);
    await settle(tester);
    expect(
      gameModel.gameState,
      GameStates.swapTopDeckCardWithAnyCardsInHandOrDiscard,
    );

    await _giveTurn(tester, gameModel, 2);
    expect(_largePlayer(tester).name, 'SAM');
    // It was for one turn only.
    await _giveTurn(tester, gameModel, 1);
    expect(_largePlayer(tester).name, 'SAM');
  });

  for (final Locale locale in AppLocalizations.supportedLocales) {
    testWidgets('fits playing for a long name on a small phone in $locale', (
      WidgetTester tester,
    ) async {
      setScreen(tester, const Size(320, 568));
      final GameModel gameModel = newTestGame(
        names: const <String>['SAM', 'ALEXANDER LONGNAME', 'LEO'],
      );
      await tester.pumpWidget(
        localizedApp(GameScreen(gameModel: gameModel), locale: locale),
      );
      await _giveTurn(tester, gameModel, 1);
      await _playFor(tester, 1);
      expect(tester.takeException(), isNull);
      expect(_largePlayer(tester).name, 'ALEXANDER LONGNAME');
    });
  }

  testWidgets('stops playing for someone else at any time', (
    WidgetTester tester,
  ) async {
    final GameModel gameModel = await _pumpGame(tester, 3);
    await _giveTurn(tester, gameModel, 1);
    for (final String way in const <String>[
      'playFor.stop',
      'miniTable.player0',
    ]) {
      await _playFor(tester, 1);
      expect(_largePlayer(tester).name, 'MAYA');
      await tester.tap(find.byKey(Key(way)));
      await settle(tester);
      expect(_largePlayer(tester).name, 'SAM');
    }
  });

  testWidgets('does not play for someone whose turn ended while asking', (
    WidgetTester tester,
  ) async {
    final GameModel gameModel = await _pumpGame(tester, 3);
    await _giveTurn(tester, gameModel, 1);
    await tester.tap(find.byKey(const Key('miniTable.player1')));
    await settle(tester);
    await _giveTurn(tester, gameModel, 2);
    await tester.tap(find.byKey(const Key('playFor.confirm')));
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

  for (final Locale locale in AppLocalizations.supportedLocales) {
    testWidgets('guides every step at a readable size in $locale', (
      WidgetTester tester,
    ) async {
      setScreen(tester, const Size(360, 740));
      final GameModel gameModel = newTestGame(
        names: const <String>['ALEXANDER LONGNAME', 'MAYA', 'LEO'],
      );
      await tester.pumpWidget(
        localizedApp(GameScreen(gameModel: gameModel), locale: locale),
      );
      await settle(tester);
      final AppLocalizations text = lookupAppLocalizations(locale);
      final Map<GameStates, String> steps = <GameStates, String>{
        GameStates.pickCardFromEitherPiles: text.guideDraw,
        GameStates.swapTopDeckCardWithAnyCardsInHandOrDiscard:
            text.guideSwapOrDiscard,
        GameStates.swapDiscardedCardWithAnyCardsInHand: text.guideSwap,
        GameStates.revealOneHiddenCard: text.guideFlip,
      };
      for (final MapEntry<GameStates, String> step in steps.entries) {
        gameModel.gameState = step.key;
        await settle(tester);
        expect(tester.takeException(), isNull);
        _expectReadable(tester, text.yourTurn);
        _expectReadable(tester, step.value);
      }

      gameModel.setActivePlayer(1);
      gameModel.notifyListeners();
      await settle(tester);
      _expectReadable(tester, text.playerIsPlaying('MAYA'));
      expect(find.text(text.guideFlip), findsNothing);
    });
  }

  testWidgets('titles the screen with the table, not a shrunk message', (
    WidgetTester tester,
  ) async {
    final GameModel gameModel = await _pumpGame(tester, 3);
    _expectReadable(tester, gameModel.tableName);
    expect(find.textContaining("It's your turn"), findsNothing);
  });

  testWidgets('says who to beat in the final round', (
    WidgetTester tester,
  ) async {
    final GameModel gameModel = await _pumpGame(tester, 3);
    gameModel.playerIdAttacking = 2;
    gameModel.notifyListeners();
    await settle(tester);
    expect(find.text('Final round: beat LEO'), findsOneWidget);

    gameModel.playerIdAttacking = 0;
    gameModel.notifyListeners();
    await settle(tester);
    expect(find.text('Final round'), findsOneWidget);
  });

  testWidgets('plays a turn by drawing, discarding and flipping', (
    WidgetTester tester,
  ) async {
    final GameModel gameModel = await _pumpGame(tester, 2);
    await tester.tap(find.byType(CardPileWidget).first);
    await settle(tester);
    expect(
      gameModel.gameState,
      GameStates.swapTopDeckCardWithAnyCardsInHandOrDiscard,
    );
    final CardModel drawn = gameModel.deck.cardsDeckPile.last;

    await tester.tap(find.byType(CardPileWidget).last);
    await settle(tester);
    expect(gameModel.deck.cardsDeckDiscarded.last, same(drawn));
    expect(gameModel.gameState, GameStates.revealOneHiddenCard);
  });
}
