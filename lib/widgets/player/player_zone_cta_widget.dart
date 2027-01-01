import 'package:cards/gen/l10n/app_localizations.dart';
import 'package:cards/models/app/constants_layout.dart';
import 'package:cards/models/game/game_model.dart';
import 'package:cards/widgets/cards/card_pile_widget.dart';
import 'package:cards/widgets/text/app_text.dart';
import 'package:material_ui/material_ui.dart';

///
class PlayerZoneCtaWidget extends StatelessWidget {
  /// Constructs a [PlayerZoneCtaWidget] with the given [player] and [gameModel].
  ///
  /// The [player] parameter represents the player associated with this widget.
  /// The [gameModel] parameter represents the game model associated with this widget.
  const PlayerZoneCtaWidget({
    super.key,
    required this.player,
    required this.gameModel,
    required this.showPilesWhileWaiting,
  });

  ///
  final GameModel gameModel;

  ///
  final PlayerModel player;

  /// Whether the piles stay in view, next to the name of the player playing,
  /// while this player waits.
  final bool showPilesWhileWaiting;
  @override
  Widget build(BuildContext context) {
    // Piles and instructions shrink together when the zone is too narrow.
    return Center(
      child: FittedBox(fit: BoxFit.scaleDown, child: buildContent(context)),
    );
  }

  ///
  Widget buildContent(BuildContext context) {
    final AppLocalizations localizations = AppLocalizations.of(context);
    if (player.isActivePlayer) {
      switch (gameModel.gameState) {
        //
        case GameStates.notStarted:
          return TextBody(localizations.starting);

        /// Player has to choose to Reveal the Top Deck card or Take the Discarded Card
        /// if chose to reveal deck card >>> [swapWithAnyCardsInHandOrDiscard]
        /// selected the discard card >>> [GameStates.swapDiscardedCardWithAnyCardsInHand]
        case GameStates.pickCardFromEitherPiles:
          return ctaPickCardFromPiles(context);

        // Use has chosen to reveal the top deck card
        // now either:
        // 1) swap with any of the players card > Move to next players [pickCardFromEitherPiles]
        // 2) discard > this will move the state to >>> [revealOneHiddenCard]
        case GameStates.swapTopDeckCardWithAnyCardsInHandOrDiscard:
          return ctaSwapTopDeckCardWithAnyCardsInHandOrDiscard(context);

        // swap the discarded card with any of the players card >>>> Move to next players [pickCardFromEitherPiles]
        case GameStates.swapDiscardedCardWithAnyCardsInHand:
          return ctaSwapDiscardedCardWithAnyCardsInHand(context);

        // after this it goes to next player >>> [pickCardFromEitherPiles]
        case GameStates.revealOneHiddenCard:
          return ctaFlipOneOfYourHiddenCards(context);

        //
        case GameStates.gameOver:
          return TextBody(localizations.gameOverTitle);
      }
    } else {
      return buildWaitingForTurnContent(context);
    }
  }

  ///
  Widget buildWaitingForTurnContent(BuildContext context) {
    if (showPilesWhileWaiting && gameModel.gameState != GameStates.gameOver) {
      return _buildWaitingPiles(context);
    }
    final AppLocalizations localizations = AppLocalizations.of(context);
    return buildMiniInstructions(
      player.isActivePlayer,
      player.areAllCardsRevealed()
          ? localizations.youAreDone
          : localizations.waitForYourTurnSmiley,
      TextAlign.center,
    );
  }

  ///
  Widget ctaFlipOneOfYourHiddenCards(BuildContext context) {
    final AppLocalizations localizations = AppLocalizations.of(context);
    return buildMiniInstructions(
      true,
      localizations.flipOpenOneHiddenCard,
      TextAlign.center,
    );
  }

  ///
  /// Draw Card [DECK]   [DISCARD] or here
  ///  here ->                     <-
  ///
  Widget ctaPickCardFromPiles(BuildContext context) {
    final AppLocalizations localizations = AppLocalizations.of(context);
    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      mainAxisSize: MainAxisSize.max,
      children: [
        if (GameStates.swapTopDeckCardWithAnyCardsInHandOrDiscard !=
            gameModel.gameState)
          buildMiniInstructions(
            true,
            localizations.drawCardHere,
            TextAlign.left,
          ),
        const SizedBox(width: ConstLayout.sizeM),
        CardPileWidget(
          cards: gameModel.deck.cardsDeckPile,
          scale: 1.00,
          wiggleTopCard: true,
          cardsAreHidden: true,
          revealTopDeckCard:
              gameModel.gameState ==
              GameStates.swapTopDeckCardWithAnyCardsInHandOrDiscard,
          isDragSource: false,
          isDropTarget: false,
          onDragDropped: null,
          onDraw: () => gameModel.selectTopCardOfDeck(
            context,
            fromDiscardPile: false,
            notYourTurnMessage: localizations.notYourTurn,
            noCardsAvailableMessage: localizations.noCardsAvailableToDraw,
          ),
        ),
        CardPileWidget(
          cards: gameModel.deck.cardsDeckDiscarded,
          scale: 1.00,
          wiggleTopCard: true,
          cardsAreHidden: false,
          revealTopDeckCard: true,
          isDragSource: false,
          isDropTarget: false,
          onDragDropped: null,
          onDraw: () => gameModel.selectTopCardOfDeck(
            context,
            fromDiscardPile: true,
            notYourTurnMessage: localizations.notYourTurn,
            noCardsAvailableMessage: localizations.noCardsAvailableToDraw,
          ),
        ),
        const SizedBox(width: ConstLayout.sizeM),
        buildMiniInstructions(true, localizations.orHereLeft, TextAlign.right),
      ],
    );
  }

  ///
  /// [DECK] (instructions)[DISCARD]<<Active
  ///
  Widget ctaSwapDiscardedCardWithAnyCardsInHand(BuildContext context) {
    final AppLocalizations localizations = AppLocalizations.of(context);
    gameModel.deck.cardsDeckDiscarded.last.isSelectable = false;
    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        // left Pile
        CardPileWidget(
          cards: gameModel.deck.cardsDeckPile,
          scale: ConstLayout.scaleSmall,
          wiggleTopCard: false,
          cardsAreHidden: true,
          revealTopDeckCard: false,
          isDragSource: false,
          isDropTarget: false,
          onDragDropped: null,
        ),

        // Let them know what to do
        buildMiniInstructions(
          true,
          localizations.swapThisWith,
          TextAlign.center,
        ),

        // Right Discarded pile
        CardPileWidget(
          cards: gameModel.deck.cardsDeckDiscarded,
          scale: 1.0,
          wiggleTopCard: false,
          cardsAreHidden: false,
          revealTopDeckCard: true,
          isDragSource: true,
          isDropTarget: false,
          onDragDropped: null,
          onDraw: () => gameModel.selectTopCardOfDeck(
            context,
            fromDiscardPile: true,
            notYourTurnMessage: localizations.notYourTurn,
            noCardsAvailableMessage: localizations.noCardsAvailableToDraw,
          ),
        ),
      ],
    );
  }

  ///
  /// [DECK]   [DISCARDED]
  ///
  Widget ctaSwapTopDeckCardWithAnyCardsInHandOrDiscard(BuildContext context) {
    final AppLocalizations localizations = AppLocalizations.of(context);
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceEvenly,
      children: [
        CardPileWidget(
          cards: gameModel.deck.cardsDeckPile,
          scale: 1.0,
          wiggleTopCard: false,
          cardsAreHidden: true,
          revealTopDeckCard: true,
          isDragSource: true,
          isDropTarget: false,
          onDragDropped: (cardSource, cardTarget, targetCenter) =>
              gameModel.onDropCardOnCard(
                context,
                cardSource,
                cardTarget,
                swapOrigin: targetCenter,
              ),
        ),
        buildMiniInstructions(
          true,
          localizations.discardOrSwap,
          TextAlign.center,
        ),
        CardPileWidget(
          cards: gameModel.deck.cardsDeckDiscarded,
          scale: ConstLayout.scaleTiny,
          onDraw: () {
            // Player has discard the top deck revealed card
            // they now have to turn over one of their hidden card
            gameModel.deck.cardsDeckDiscarded.add(
              gameModel.deck.cardsDeckPile.removeLast(),
            );
            gameModel.gameState = GameStates.revealOneHiddenCard;
          },
          cardsAreHidden: false,
          wiggleTopCard: true,
          revealTopDeckCard: true,
          isDragSource: false,
          isDropTarget: true,
          onDragDropped: (cardSource, cardTarget, targetCenter) =>
              gameModel.onDropCardOnCard(
                context,
                cardSource,
                cardTarget,
                swapOrigin: targetCenter,
              ),
        ),
      ],
    );
  }

  /// Builds a pile that only shows its top card.
  Widget _buildIdlePile(List<CardModel> cards, {required bool isTopCardOpen}) {
    return CardPileWidget(
      cards: cards,
      scale: 1.0,
      wiggleTopCard: false,
      cardsAreHidden: !isTopCardOpen,
      revealTopDeckCard: isTopCardOpen,
      isDragSource: false,
      isDropTarget: false,
      onDragDropped: null,
    );
  }

  /// Builds the piles as the active player sees them, without any action.
  Widget _buildWaitingPiles(BuildContext context) {
    final AppLocalizations localizations = AppLocalizations.of(context);
    return Row(
      spacing: ConstLayout.sizeM,
      children: [
        // Large, because the whole row shrinks to fit the zone.
        TextSubtitle(
          localizations.playerIsPlaying(
            gameModel.getPlayerName(gameModel.playerIdPlaying),
          ),
        ),
        _buildIdlePile(
          gameModel.deck.cardsDeckPile,
          // The card just drawn is open for everyone to see.
          isTopCardOpen:
              gameModel.gameState ==
              GameStates.swapTopDeckCardWithAnyCardsInHandOrDiscard,
        ),
        _buildIdlePile(gameModel.deck.cardsDeckDiscarded, isTopCardOpen: true),
      ],
    );
  }
}

///
Widget buildMiniInstructions(
  bool isActivePlayer,
  String text,
  TextAlign align,
) {
  return TextBody(
    text,
    align: align,
    color: isActivePlayer ? TextColor.normal : TextColor.muted,
  );
}
