import 'package:cards/gen/l10n/app_localizations.dart';
import 'package:cards/models/app/app_theme.dart';
import 'package:cards/models/app/constants_layout.dart';
import 'package:cards/models/game/game_model.dart';
import 'package:cards/widgets/cards/card_pile_widget.dart';
import 'package:cards/widgets/player/play_guide_text.dart';
import 'package:cards/widgets/text/app_text.dart';
import 'package:material_ui/material_ui.dart';

/// The draw and discard piles of a player zone, with a guide beside them
/// that says whose turn it is and what to do next.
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
    required this.isPlayedForOther,
  });

  /// The game being played.
  final GameModel gameModel;

  /// Whether the person using this device plays this turn for [player].
  final bool isPlayedForOther;

  /// The player this zone belongs to.
  final PlayerModel player;

  /// Whether the piles stay in view, next to the name of the player playing,
  /// while this player waits.
  final bool showPilesWhileWaiting;
  @override
  Widget build(BuildContext context) {
    final AppLocalizations localizations = AppLocalizations.of(context);
    if (gameModel.gameState == GameStates.gameOver) {
      return Center(child: TextLabel(localizations.gameOverTitle));
    }
    if (!player.isActivePlayer && !showPilesWhileWaiting) {
      return Center(
        child: TextBody(
          player.areAllCardsRevealed()
              ? localizations.youAreDone
              : localizations.waitForYourTurnSmiley,
          align: TextAlign.center,
        ),
      );
    }
    // Only the piles scale with the zone; the guide and the names of the
    // piles keep their text size.
    return Row(
      spacing: ConstLayout.sizeM,
      children: [
        _buildSpot(localizations.pileDraw, _buildDrawPile(context)),
        _buildSpot(localizations.pileDiscard, _buildDiscardPile(context)),
        Expanded(
          child: PlayGuideText(
            gameModel: gameModel,
            player: player,
            isPlayedForOther: isPlayedForOther,
          ),
        ),
      ],
    );
  }

  /// Builds the discard pile: a card to take, the place to discard the drawn
  /// card, or the card just taken, depending on the step of the turn.
  Widget _buildDiscardPile(BuildContext context) {
    final bool canTake = _isAt(GameStates.pickCardFromEitherPiles);
    final bool canDiscard = _isAt(
      GameStates.swapTopDeckCardWithAnyCardsInHandOrDiscard,
    );
    return CardPileWidget(
      cards: gameModel.deck.cardsDeckDiscarded,
      scale: 1.0,
      wiggleTopCard: canTake || canDiscard,
      cardsAreHidden: false,
      revealTopDeckCard: true,
      isDragSource: _isAt(GameStates.swapDiscardedCardWithAnyCardsInHand),
      isDropTarget: canDiscard,
      onDragDropped: canDiscard ? _dropHandler(context) : null,
      onDraw: canDiscard
          ? _discardDrawnCard
          : canTake
          ? () => _takeCard(context, fromDiscardPile: true)
          : null,
    );
  }

  /// Builds the draw pile; its top card is open once it is drawn, for
  /// everyone to see.
  Widget _buildDrawPile(BuildContext context) {
    final bool canTake = _isAt(GameStates.pickCardFromEitherPiles);
    final bool canSwap = _isAt(
      GameStates.swapTopDeckCardWithAnyCardsInHandOrDiscard,
    );
    return CardPileWidget(
      cards: gameModel.deck.cardsDeckPile,
      scale: 1.0,
      wiggleTopCard: canTake,
      cardsAreHidden: true,
      revealTopDeckCard:
          gameModel.gameState ==
          GameStates.swapTopDeckCardWithAnyCardsInHandOrDiscard,
      isDragSource: canSwap,
      isDropTarget: false,
      onDragDropped: canSwap ? _dropHandler(context) : null,
      onDraw: canTake ? () => _takeCard(context, fromDiscardPile: false) : null,
    );
  }

  /// Builds the painted place of a [pile] with its [name] under it. The name
  /// is left out where the zone is too short to keep the cards readable.
  Widget _buildSpot(String name, Widget pile) {
    return LayoutBuilder(
      builder: (BuildContext _, BoxConstraints constraints) => Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Flexible(
            child: FittedBox(
              child: Container(
                padding: const EdgeInsets.all(ConstLayout.paddingM),
                decoration: BoxDecoration(
                  border: Border.all(
                    color: AppTheme.paint,
                    width: ConstLayout.strokeM,
                  ),
                  borderRadius: BorderRadius.circular(ConstLayout.radiusM),
                ),
                child: pile,
              ),
            ),
          ),
          if (constraints.maxHeight >= ConstLayout.playerZoneCTAHeight)
            TextLabel(name, color: TextColor.accent),
        ],
      ),
    );
  }

  /// Discards the drawn card; the player then turns over a hidden card.
  void _discardDrawnCard() {
    gameModel.deck.cardsDeckDiscarded.add(
      gameModel.deck.cardsDeckPile.removeLast(),
    );
    gameModel.gameState = GameStates.revealOneHiddenCard;
  }

  /// Returns what happens when a dragged card is dropped on a pile.
  void Function(CardModel, CardModel, Offset) _dropHandler(
    BuildContext context,
  ) =>
      (CardModel source, CardModel target, Offset targetCenter) => gameModel
          .onDropCardOnCard(context, source, target, swapOrigin: targetCenter);

  /// True while this player has to do [state].
  bool _isAt(GameStates state) =>
      player.isActivePlayer && gameModel.gameState == state;

  /// Takes the top card of the draw or discard pile.
  void _takeCard(BuildContext context, {required bool fromDiscardPile}) {
    final AppLocalizations localizations = AppLocalizations.of(context);
    gameModel.selectTopCardOfDeck(
      context,
      fromDiscardPile: fromDiscardPile,
      notYourTurnMessage: localizations.notYourTurn,
      noCardsAvailableMessage: localizations.noCardsAvailableToDraw,
    );
  }
}
