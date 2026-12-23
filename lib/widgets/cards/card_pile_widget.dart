import 'package:cards/gen/l10n/app_localizations.dart';
import 'package:cards/gen/l10n/app_localizations_en.dart';
import 'package:cards/models/app/constants_layout.dart';
import 'package:cards/models/card/card_dimensions.dart';
import 'package:cards/models/card/card_model.dart';
import 'package:cards/widgets/cards/card_widget.dart';
import 'package:material_ui/material_ui.dart';

///
class CardPileWidget extends StatelessWidget {
  ///
  const CardPileWidget({
    super.key,
    required this.cards,
    this.onDraw,
    required this.cardsAreHidden,
    required this.wiggleTopCard,
    required this.revealTopDeckCard,
    required this.isDragSource,
    required this.isDropTarget,
    required this.onDragDropped,
    required this.scale,
  });

  ///
  final List<CardModel> cards;

  ///
  final bool cardsAreHidden;

  ///
  final bool isDragSource;

  ///
  final bool isDropTarget;

  ///
  final Function(CardModel source, CardModel target, Offset targetCenter)?
  onDragDropped;

  ///
  final VoidCallback? onDraw;

  ///
  final bool revealTopDeckCard;

  ///
  final double scale;

  ///
  final bool wiggleTopCard;

  @override
  Widget build(BuildContext context) {
    return FittedBox(
      fit: BoxFit.scaleDown,
      child: Transform.scale(
        scale: scale,
        child: _buildPileUnplayedCards(context),
      ),
    );
  }

  /// Builds the stacked unplayed deck with optional top-card reveal/drag.
  Widget _buildPileUnplayedCards(final BuildContext context) {
    final AppLocalizations localizations =
        Localizations.of<AppLocalizations>(context, AppLocalizations) ??
        AppLocalizationsEn();
    double cardStackOffset = ConstLayout.cardStackOffsetLarge;
    if (cards.length > ConstLayout.cardStackThreshold) {
      cardStackOffset = ConstLayout.cardStackOffsetSmall;
    }
    return Tooltip(
      message: localizations.cardCountTooltip(cards.length),
      child: SizedBox(
        height: CardDimensions.height * ConstLayout.cardHeightScale,
        width: CardDimensions.width * ConstLayout.cardWidthScale,
        child: GestureDetector(
          onTap: onDraw,
          child: Stack(
            alignment: Alignment.center,
            children: List.generate(cards.length, (index) {
              double offset =
                  index.toDouble() *
                  cardStackOffset; // Offset for stacking effect
              bool isTopCard = index == cards.length - 1;
              final CardModel card = cards[index];
              card.isSelectable = isTopCard && wiggleTopCard;
              card.isRevealed = revealTopDeckCard && isTopCard;
              return Positioned(
                left: offset,
                top: offset,
                child: isDragSource
                    ? dragSource(card)
                    : CardWidget(card: card, onDropped: onDragDropped),
              );
            }),
          ),
        ),
      ),
    );
  }
}
