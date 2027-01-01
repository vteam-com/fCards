import 'package:cards/models/app/app_theme.dart';
import 'package:cards/models/app/constants_layout.dart';
import 'package:cards/models/card/card_dimensions.dart';
import 'package:cards/models/card/card_model.dart';
import 'package:cards/widgets/cards/card_face_french_widget.dart';
import 'package:cards/widgets/cards/card_face_skyjo_widget.dart';
import 'package:cards/widgets/cards/card_face_text.dart';
import 'package:material_ui/material_ui.dart';

/// A card small enough to show a whole hand in a tile of the mini table.
///
/// A revealed card shows only its rank, as large as fits, in its suit color
/// (or on its value color for Skyjo). A hidden card shows the card back.
class MiniCardWidget extends StatelessWidget {
  /// Creates a small view of [card], [height] tall.
  const MiniCardWidget({
    super.key,
    required this.card,
    required this.height,
    required this.isHighlighted,
  });

  /// The card to show.
  final CardModel card;

  /// Height of the card; the width follows from the shape of a full card.
  final double height;

  /// Whether to outline the card as the last one that changed.
  final bool isHighlighted;
  @override
  Widget build(BuildContext context) {
    final bool isSkyjo = card.suit.isEmpty;
    final CardFaceFrenchWidget face = isSkyjo
        ? CardFaceSkyjoWidget(card: card)
        : CardFaceFrenchWidget(card: card);
    return Container(
      width: widthFor(height),
      height: height,
      clipBehavior: Clip.antiAlias,
      decoration: BoxDecoration(
        color: face is CardFaceSkyjoWidget
            ? face.getBackColor(card.value)
            : Colors.white,
        borderRadius: BorderRadius.circular(ConstLayout.radiusXS),
      ),
      foregroundDecoration: isHighlighted
          ? BoxDecoration(
              border: Border.all(
                color: AppTheme.paint,
                width: ConstLayout.strokeM,
              ),
              borderRadius: BorderRadius.circular(ConstLayout.radiusXS),
            )
          : null,
      child: card.isRevealed
          ? FittedBox(
              fit: BoxFit.scaleDown,
              child: CardFaceText(
                isSkyjo || card.rank == '§' ? card.value.toString() : card.rank,
                fontSize: ConstLayout.textM,
                color: isSkyjo ? Colors.black : face.getSuitColor(card.suit),
              ),
            )
          : face.buildFaceDown(),
    );
  }

  /// Width of a mini card that is [height] tall.
  static double widthFor(double height) =>
      height * CardDimensions.width / CardDimensions.height;
}
