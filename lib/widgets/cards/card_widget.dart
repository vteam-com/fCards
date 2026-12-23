import 'package:cards/models/app/constants_layout.dart';
import 'package:cards/models/card/card_dimensions.dart';
import 'package:cards/models/card/card_model.dart';
import 'package:cards/widgets/cards/card_face_french_widget.dart';
import 'package:cards/widgets/cards/card_face_skyjo_widget.dart';
import 'package:cards/widgets/helpers/wiggle_widget.dart';
import 'package:material_ui/material_ui.dart';

/// A widget that displays a playing card or a placeholder.
///
/// The [CardWidget] is responsible for rendering a playing card based on the provided [CardModel].
///
/// The widget uses the [WiggleWidget] to provide a wiggling animation when the card is selectable. It also adjusts the opacity of the card based on its selectable state.
///
/// The card surface is rendered using different methods depending on the card's properties, such as whether it is a Joker card or a regular card with suit and rank.
class CardWidget extends StatelessWidget {
  /// Creates a [CardWidget] with a [CardModel] card.
  /// If the card is null, a placeholder is shown.
  const CardWidget({super.key, required this.card, this.onDropped});

  final double _dragOperationScale = 1.5;

  /// The playing card to be displayed.
  final CardModel card;

  ///
  final Function(CardModel source, CardModel target, Offset targetCenter)?
  onDropped;

  @override
  Widget build(BuildContext context) {
    // If there's no drop handler, don't use DragTarget to allow taps to pass through
    if (onDropped == null) {
      return buildCard();
    }

    return DragTarget<CardModel>(
      hitTestBehavior: HitTestBehavior.translucent,
      onAcceptWithDetails: (DragTargetDetails<CardModel> data) {
        // DROPPED DROP CARD
        final RenderBox? box = context.findRenderObject() as RenderBox?;
        final Offset targetCenter =
            box?.localToGlobal(box.size.center(Offset.zero)) ?? Offset.zero;
        onDropped?.call(data.data, card, targetCenter);
      },
      onWillAcceptWithDetails: (_) => card.isSelectable && onDropped != null,
      builder: (BuildContext _, List<CardModel?> candidateData, List _) {
        return Transform.scale(
          scale: candidateData.isEmpty ? 1.0 : _dragOperationScale,
          child: buildCard(),
        );
      },
    );
  }

  ///
  Widget buildCard() {
    return WiggleWidget(
      wiggle: card.isSelectable,
      child: FittedBox(
        fit: BoxFit.scaleDown,
        child: Container(
          margin: const EdgeInsets.all(CardDimensions.margin),
          width: CardDimensions.width,
          height: CardDimensions.height,
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(CardDimensions.borderRadius),
            border: Border.all(
              color: Colors.black,
              width: ConstLayout.strokeXS,
            ),
          ),
          child: card.suit == ''
              ? CardFaceSkyjoWidget(card: card)
              : CardFaceFrenchWidget(card: card),
        ),
      ),
    );
  }
}

final double _dragOperationOpacity = 0.8;

///
Widget dragSource(final CardModel card) {
  return Draggable<CardModel>(
    data: card,
    feedback: Opacity(
      opacity: _dragOperationOpacity,
      child: CardWidget(card: card, onDropped: null),
    ),
    childWhenDragging: SizedBox(), // hide it when dragging
    child: CardWidget(card: card, onDropped: null),
  );
}
