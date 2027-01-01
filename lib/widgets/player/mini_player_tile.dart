import 'package:cards/gen/l10n/app_localizations.dart';
import 'package:cards/models/app/constants_layout.dart';
import 'package:cards/models/game/game_model.dart';
import 'package:cards/widgets/cards/mini_card_widget.dart';
import 'package:cards/widgets/player/player_zone_widget.dart';
import 'package:cards/widgets/text/app_text.dart';
import 'package:material_ui/material_ui.dart';

/// One player of the mini table: name, points and the whole hand.
///
/// The tile of the player whose turn it is turns yellow. Tapping a tile asks
/// to show that player's cards at full size.
class MiniPlayerTile extends StatelessWidget {
  /// Creates the tile of [player].
  const MiniPlayerTile({
    super.key,
    required this.gameModel,
    required this.player,
    required this.label,
    required this.cardHeight,
    required this.isViewed,
    required this.highlightedCardIndex,
    required this.onTap,
  });

  /// Height of each card in the tile.
  final double cardHeight;

  /// Space a tile needs besides the height of its three rows of cards.
  static const double chromeHeight =
      ConstLayout.sizeL +
      ConstLayout.paddingS +
      ConstLayout.paddingS +
      ConstLayout.sizeXS * CardModel.standardRows +
      ConstLayout.strokeM * ConstLayout.strokeS;

  /// The game being played.
  final GameModel gameModel;

  /// Index of the card that changed last, or null when it is not in this hand.
  final int? highlightedCardIndex;

  /// Whether this player's cards are the ones shown at full size.
  final bool isViewed;

  /// Name shown on the tile.
  final String label;

  /// Called when the tile is tapped.
  final VoidCallback onTap;

  /// The player shown.
  final PlayerModel player;
  @override
  Widget build(BuildContext context) {
    final AppLocalizations localizations = AppLocalizations.of(context);
    final ThemeData theme = Theme.of(context);
    final String points = player.sumOfRevealedCards.toString();
    final Color borderColor = _isPlaying
        ? Colors.yellow
        : playerBorderColor(gameModel, player);
    return Semantics(
      button: true,
      selected: isViewed,
      label: _isPlaying
          ? '${localizations.playerIsPlaying(player.name)}, $points'
          : '$label, $points',
      onTap: onTap,
      excludeSemantics: true,
      child: GestureDetector(
        onTap: onTap,
        child: Container(
          clipBehavior: Clip.antiAlias,
          decoration: BoxDecoration(
            color: theme.colorScheme.primaryContainer,
            borderRadius: BorderRadius.circular(ConstLayout.radiusS),
          ),
          foregroundDecoration: BoxDecoration(
            border: Border.all(
              color: isViewed && borderColor == Colors.transparent
                  ? Colors.white
                  : borderColor,
              width: isViewed && borderColor == Colors.transparent
                  ? ConstLayout.strokeXS
                  : ConstLayout.strokeM,
            ),
            borderRadius: BorderRadius.circular(ConstLayout.radiusS),
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            spacing: ConstLayout.paddingS,
            children: [
              _buildNameBar(theme, points),
              // Shrinks only when the window is unusually narrow.
              Flexible(
                child: FittedBox(fit: BoxFit.scaleDown, child: _buildHand()),
              ),
            ],
          ),
        ),
      ),
    );
  }

  /// Builds the hand in the same columns as the full-size player zone.
  Widget _buildHand() {
    const int rows = CardModel.standardRows;
    return Row(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.start,
      spacing: ConstLayout.sizeXS,
      children: [
        for (int start = 0; start < player.hand.length; start += rows)
          Column(
            spacing: ConstLayout.sizeXS,
            children: [
              for (
                int i = start;
                i < start + rows && i < player.hand.length;
                i++
              )
                MiniCardWidget(
                  card: player.hand[i],
                  height: cardHeight,
                  isHighlighted: i == highlightedCardIndex,
                ),
            ],
          ),
      ],
    );
  }

  /// Builds the line with the name and the points, black on yellow while
  /// this player is playing.
  Widget _buildNameBar(ThemeData theme, String points) {
    return Theme(
      data: _isPlaying
          ? theme.copyWith(
              colorScheme: theme.colorScheme.copyWith(onSurface: Colors.black),
            )
          : theme,
      child: Container(
        height: ConstLayout.sizeL,
        color: _isPlaying ? Colors.yellow : null,
        padding: const EdgeInsets.symmetric(horizontal: ConstLayout.paddingS),
        child: Row(
          spacing: ConstLayout.sizeXS,
          children: [
            Expanded(
              child: TextBody(
                label,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
              ),
            ),
            TextBody(points),
          ],
        ),
      ),
    );
  }

  /// True while this player is the one playing.
  bool get _isPlaying =>
      player.isActivePlayer && gameModel.gameState != GameStates.gameOver;
}
