import 'dart:math';

import 'package:animate_do/animate_do.dart';
import 'package:cards/models/app/constants_layout.dart';
import 'package:cards/models/game/game_model.dart';
import 'package:cards/widgets/cards/card_widget.dart';
import 'package:cards/widgets/player/player_header_widget.dart';
import 'package:cards/widgets/player/player_zone_cta_widget.dart';
import 'package:material_ui/material_ui.dart';

/// Returns the border color that marks the state of [player]: playing, done,
/// winner or loser; transparent while they wait for their turn.
Color playerBorderColor(GameModel gameModel, PlayerModel player) {
  if (gameModel.gameState == GameStates.gameOver) {
    return gameModel.isWinner(player) ? Colors.green : Colors.red;
  }
  if (player.areAllCardsRevealed()) {
    return Colors.blue;
  }
  return player.isActivePlayer ? Colors.yellow : Colors.transparent;
}

/// Renders a complete player area with header, actions, and hand cards.
class PlayerZoneWidget extends StatelessWidget {
  /// Constructs a [PlayerZoneWidget] with the provided parameters.
  ///
  /// The [gameModel] parameter is required and represents the current game model.
  /// The [player] parameter is required and represents the player for this zone.
  /// The [heightZone] parameter is required and represents the height of the player zone.
  /// The [heightOfCTA] parameter is required and represents the height of the CTA (Call-to-Action) widget.
  /// The [heightOfCardGrid] parameter is required and represents the height of the card grid.
  const PlayerZoneWidget({
    super.key,
    required this.gameModel,
    required this.player,
    required this.heightZone,
    required this.heightOfCTA,
    required this.heightOfCardGrid,
    this.headerAction,
    this.highlightedCardIndex,
    this.showPilesWhileWaiting = false,
  });

  /// The game model containing the current game state and logic
  final GameModel gameModel;

  /// Shown in the header in place of the status picker, when given.
  final Widget? headerAction;

  /// The height allocated for the call-to-action section
  final double heightOfCTA;

  /// The height allocated for displaying the player's card grid
  final double heightOfCardGrid;

  /// The total height of the player zone widget
  final double heightZone;

  /// Index of the card to outline as the last one that changed, if any.
  final int? highlightedCardIndex;

  /// The player model representing this zone's player
  final PlayerModel player;

  /// Whether the draw and discard piles stay in view while this player waits.
  final bool showPilesWhileWaiting;
  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    // Sized from the space given, not the window, so a zone fits inside one
    // pane of a foldable.
    return LayoutBuilder(
      builder: (BuildContext context, BoxConstraints constraints) {
        final double width = min(
          ConstLayout.joinGamePlayerListMaxWidth,
          constraints.maxWidth,
        );
        return Stack(
          alignment: Alignment.center,
          children: [
            FadeIn(child: _containerBorder(width, heightZone)),
            Container(
              width: width - ConstLayout.radiusM,
              height: heightZone - ConstLayout.radiusM,
              decoration: BoxDecoration(
                color: colorScheme.primaryContainer,
                border: Border.all(
                  color: Colors.transparent,
                  width: ConstLayout.strokeL,
                ),
                borderRadius: BorderRadius.circular(ConstLayout.radiusM),
                // No shadow.
              ),
              padding: EdgeInsets.all(ConstLayout.paddingS),
              child: _buildContent(context),
            ),
          ],
        );
      },
    );
  }

  /// Builds the zone body with header, CTA row, and hand grid.
  Widget _buildContent(BuildContext context) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      crossAxisAlignment: CrossAxisAlignment.center,
      children: [
        //
        // Header
        //
        PlayerHeaderWidget(
          gameModel: gameModel,
          player: player,
          onStatusChanged: (PlayerStatus newStatus) {
            gameModel.updatePlayerStatus(player, newStatus);
          },
          sumOfRevealedCards: gameModel.scoreOf(player),
          action: headerAction,
        ),

        //
        // CTA
        //
        SizedBox(
          height: heightOfCTA,
          child: PlayerZoneCtaWidget(
            player: player,
            gameModel: gameModel,
            showPilesWhileWaiting: showPilesWhileWaiting,
          ),
        ),

        //
        // Cards in Hand
        //
        // Takes what the header and CTA leave, up to [heightOfCardGrid].
        Flexible(
          child: SizedBox(
            height: heightOfCardGrid,
            child: FittedBox(
              fit: BoxFit.scaleDown,
              child: _buildPlayerHand(context, gameModel, player),
            ),
          ),
        ),
      ],
    );
  }

  /// Outlines [child] when it is the last card that changed.
  Widget _buildHighlight(int gridIndex, Widget child) {
    if (gridIndex != highlightedCardIndex) {
      return child;
    }
    return DecoratedBox(
      position: DecorationPosition.foreground,
      decoration: BoxDecoration(
        border: Border.all(color: Colors.yellow, width: ConstLayout.strokeL),
        borderRadius: BorderRadius.circular(ConstLayout.radiusS),
      ),
      child: child,
    );
  }

  /// Builds a tappable card widget for a single hand position.
  Widget _buildPlayerCardButton(
    BuildContext context,
    GameModel gameModel,
    PlayerModel player,
    int gridIndex,
  ) {
    if (gridIndex >= player.hand.length) {
      return Container();
    }

    final CardModel card = player.hand[gridIndex];

    card.isRevealed = player.hand[gridIndex].isRevealed;

    card.isSelectable =
        player.isActivePlayer &&
        (gameModel.gameState ==
                GameStates.swapDiscardedCardWithAnyCardsInHand ||
            gameModel.gameState ==
                GameStates.swapTopDeckCardWithAnyCardsInHandOrDiscard ||
            (gameModel.gameState == GameStates.revealOneHiddenCard &&
                !card.isRevealed));

    return GestureDetector(
      onTap: () {
        final RenderBox? box = context.findRenderObject() as RenderBox?;
        final Offset swapOrigin =
            box?.localToGlobal(box.size.center(Offset.zero)) ?? Offset.zero;
        gameModel.revealCard(
          context,
          player,
          gridIndex,
          swapOrigin: swapOrigin,
        );
      },
      child: _buildHighlight(
        gridIndex,
        CardWidget(
          card: card,
          onDropped: (cardSource, cardTarget, targetCenter) {
            gameModel.onDropCardOnCard(
              context,
              cardSource,
              cardTarget,
              swapOrigin: targetCenter,
            );
          },
        ),
      ),
    );
  }

  /// Builds the player's hand as columns based on the active game layout.
  Widget _buildPlayerHand(
    BuildContext context,
    GameModel gameModel,
    PlayerModel player,
  ) {
    List row = List.empty(growable: true);
    const int columns = CardModel.standardColumns;

    for (int i = 0; i < player.hand.length; i += columns) {
      List<Widget> columnChildren = [];
      for (int j = 0; j < columns && (i + j) < player.hand.length; j++) {
        columnChildren.add(
          _buildPlayerCardButton(context, gameModel, player, i + j),
        );
      }
      row.add(Column(children: columnChildren));
    }

    return Row(children: [...row]);
  }

  /// Builds the outer border that reflects active, finished, and winner states.
  Widget _containerBorder(double width, double height) {
    return Container(
      width: width,
      height: height,
      decoration: BoxDecoration(
        border: Border.all(
          color: playerBorderColor(gameModel, player),
          width: ConstLayout.sizeS,
        ),
        borderRadius: BorderRadius.circular(ConstLayout.radiusM),
        // No shadow.
      ),
    );
  }
}
