import 'package:cards/gen/l10n/app_localizations.dart';
import 'package:cards/models/app/app_theme.dart';
import 'package:cards/models/app/constants_layout.dart';
import 'package:cards/models/game/game_model.dart';
import 'package:cards/widgets/cards/mini_card_widget.dart';
import 'package:cards/widgets/player/player_zone_widget.dart';
import 'package:cards/widgets/table/on_paint.dart';
import 'package:cards/widgets/text/app_text.dart';
import 'package:material_ui/material_ui.dart';

/// One player of the mini table: name, points and the whole hand.
///
/// The tile of the player whose turn it is turns yellow. A tile
/// answers to taps only when [onTap] is set.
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

  /// Height of the line with the name, for a body text and its border.
  static const double _nameBarHeight = ConstLayout.iconS + ConstLayout.sizeS;

  /// Height of each card in the tile.
  final double cardHeight;

  /// Space a tile needs besides the height of its three rows of cards.
  static const double chromeHeight =
      _nameBarHeight +
      ConstLayout.paddingS +
      ConstLayout.paddingS +
      ConstLayout.sizeXS * CardModel.standardRows +
      ConstLayout.strokeL * 2;

  /// The game being played.
  final GameModel gameModel;

  /// Index of the card that changed last, or null when it is not in this hand.
  final int? highlightedCardIndex;

  /// Whether this player's cards are the ones shown at full size.
  final bool isViewed;

  /// Name shown on the tile.
  final String label;

  /// Called when the tile is tapped; null when a tap does nothing.
  final VoidCallback? onTap;

  /// The player shown.
  final PlayerModel player;
  @override
  Widget build(BuildContext context) {
    final AppLocalizations localizations = AppLocalizations.of(context);
    final String points = gameModel.scoreOf(player).toString();
    final Color stateColor = playerBorderColor(gameModel, player);
    final bool isWaiting = stateColor == AppTheme.paintFaded;
    // The line of a waiting player is thin, and chalk white for the one
    // whose cards show at full size.
    final Color borderColor = _isPlaying
        ? AppTheme.paint
        : isWaiting && isViewed
        ? AppTheme.cream
        : stateColor;
    return Semantics(
      button: onTap != null,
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
            color: AppTheme.feltShade,
            borderRadius: BorderRadius.circular(ConstLayout.radiusM),
          ),
          foregroundDecoration: BoxDecoration(
            border: Border.all(
              color: borderColor,
              width: isWaiting && !_isPlaying
                  ? ConstLayout.strokeM
                  : ConstLayout.strokeL,
            ),
            borderRadius: BorderRadius.circular(ConstLayout.radiusM),
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            spacing: ConstLayout.paddingS,
            children: [
              _buildNameBar(points),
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

  /// Builds the line with the name and the points, on yellow paint while
  /// this player is playing.
  Widget _buildNameBar(String points) {
    return OnPaint(
      isPainted: _isPlaying,
      child: Container(
        height: _nameBarHeight,
        color: _isPlaying ? AppTheme.paint : null,
        padding: const EdgeInsets.symmetric(horizontal: ConstLayout.paddingM),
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
