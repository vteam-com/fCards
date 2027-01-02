import 'package:cards/models/app/app_theme.dart';
import 'package:cards/models/app/constants_animation.dart';
import 'package:cards/models/app/constants_layout.dart';
import 'package:cards/widgets/table/on_paint.dart';
import 'package:cards/widgets/text/app_text.dart';
import 'package:material_ui/material_ui.dart';

/// One player at the table: name, score, cards and how they stand. The tile
/// of the player whose turn it is turns yellow.
class SeatTile extends StatelessWidget {
  /// Creates the tile of a player.
  const SeatTile({
    super.key,
    required this.name,
    required this.score,
    required this.cards,
    required this.cardHeight,
    required this.note,
    required this.isNoteBad,
    required this.isActing,
    required this.isOut,
    required this.onTap,
  });
  static const double _nameBarHeight = ConstLayout.iconS + ConstLayout.sizeS;

  /// Height of the cards in the tile.
  final double cardHeight;

  /// The cards, side by side; they shrink when they don't fit.
  final List<Widget> cards;

  /// Space a tile needs besides the height of its cards.
  static const double chromeHeight =
      _nameBarHeight +
      ConstLayout.paddingS +
      ConstLayout.paddingS +
      ConstLayout.strokeL +
      ConstLayout.strokeL;

  /// Whether this player has to do something now.
  final bool isActing;

  /// Whether [note] is bad news.
  final bool isNoteBad;

  /// Whether this player is out of the game.
  final bool isOut;

  /// Name shown on the tile.
  final String name;

  /// How the player stands this round, beside the cards.
  final String note;

  /// Called when the tile is tapped; null when a tap does nothing.
  final VoidCallback? onTap;

  /// Points or lives, beside the name.
  final Widget score;
  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Opacity(
        opacity: isOut ? ConstAnimation.disabledOpacity : 1,
        child: Container(
          height: chromeHeight + cardHeight,
          clipBehavior: Clip.antiAlias,
          decoration: BoxDecoration(
            color: AppTheme.feltShade,
            borderRadius: BorderRadius.circular(ConstLayout.radiusM),
          ),
          foregroundDecoration: BoxDecoration(
            border: Border.all(
              color: isActing ? AppTheme.paint : AppTheme.paintFaded,
              width: isActing ? ConstLayout.strokeL : ConstLayout.strokeM,
            ),
            borderRadius: BorderRadius.circular(ConstLayout.radiusM),
          ),
          child: Column(
            spacing: ConstLayout.paddingS,
            children: [
              _buildNameBar(),
              SizedBox(height: cardHeight, child: _buildCards()),
            ],
          ),
        ),
      ),
    );
  }

  /// Builds the cards with the note beside them.
  Widget _buildCards() {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: ConstLayout.paddingM),
      child: Row(
        spacing: ConstLayout.paddingS,
        children: [
          Expanded(
            child: FittedBox(
              fit: BoxFit.scaleDown,
              alignment: Alignment.centerLeft,
              child: Row(spacing: ConstLayout.sizeXS, children: cards),
            ),
          ),
          if (note.isNotEmpty)
            TextBody(
              note,
              color: isNoteBad ? TextColor.alert : TextColor.accent,
            ),
        ],
      ),
    );
  }

  /// Builds the line with the name and score, painted during their turn.
  Widget _buildNameBar() {
    return OnPaint(
      isPainted: isActing,
      child: Container(
        height: _nameBarHeight,
        color: isActing ? AppTheme.paint : null,
        padding: const EdgeInsets.symmetric(horizontal: ConstLayout.paddingM),
        child: Row(
          spacing: ConstLayout.paddingS,
          children: [
            Expanded(
              child: TextBody(
                name,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
              ),
            ),
            score,
          ],
        ),
      ),
    );
  }
}
