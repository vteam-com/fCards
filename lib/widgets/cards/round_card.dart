import 'package:cards/gen/l10n/app_localizations.dart';
import 'package:cards/models/app/app_theme.dart';
import 'package:cards/models/app/constants_animation.dart';
import 'package:cards/models/app/constants_layout.dart';
import 'package:cards/models/card/card_dimensions.dart';
import 'package:cards/models/table_game/flip7_card.dart';
import 'package:cards/models/table_game/thirty_one_card.dart';
import 'package:cards/widgets/cards/card_face_text.dart';
import 'package:cards/widgets/table/suit_icon.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:material_ui/material_ui.dart';

/// Ink of the numbers 0 to 12 of Flip 7, so a repeat is easy to spot.
const List<Color> _numberInks = <Color>[
  Color.fromARGB(255, 80, 80, 80),
  Color.fromARGB(255, 120, 72, 30),
  Color.fromARGB(255, 110, 120, 0),
  Color.fromARGB(255, 200, 40, 70),
  Color.fromARGB(255, 0, 125, 125),
  Color.fromARGB(255, 20, 130, 50),
  Color.fromARGB(255, 125, 40, 150),
  Color.fromARGB(255, 180, 80, 0),
  Color.fromARGB(255, 60, 90, 160),
  Color.fromARGB(255, 190, 60, 150),
  Color.fromARGB(255, 185, 20, 20),
  Color.fromARGB(255, 20, 70, 200),
  Color.fromARGB(255, 20, 20, 20),
];

const Color _redInk = Color.fromARGB(255, 190, 20, 20);
const Color _bonusFill = Color.fromARGB(255, 60, 60, 60);

/// A card of 31 or Flip 7 at any size. It shows only what matters, as large
/// as fits, so it also reads in a small tile.
class RoundCard extends StatelessWidget {
  /// Creates the face of [card], or the back of a card when it is null.
  const RoundCard({
    super.key,
    required this.card,
    required this.height,
    this.isDimmed = false,
    this.onTap,
  });

  /// Color behind each action card.
  static const Map<String, Color> _actionFills = <String, Color>{
    Flip7Card.freeze: AppTheme.buttonInfo,
    Flip7Card.flipThree: AppTheme.buttonWarning,
    Flip7Card.secondChance: AppTheme.buttonDanger,
  };

  /// Picture of each action card.
  static const Map<String, IconData> _actionIcons = <String, IconData>{
    Flip7Card.freeze: Icons.ac_unit,
    Flip7Card.flipThree: Icons.filter_3,
    Flip7Card.secondChance: Icons.favorite,
  };

  /// Length of a card of 31: a rank and a suit.
  static const int _codeLength = 2;

  /// Suits as characters, for running text.
  static const Map<Suit, String> _suitSymbols = <Suit, String>{
    Suit.spade: '♠',
    Suit.heart: '♥',
    Suit.club: '♣',
    Suit.diamond: '♦',
  };

  /// The card: see [ThirtyOneCard] and [Flip7Card].
  final String? card;

  /// Height of the card; the width follows from the shape of a card.
  final double height;

  /// Whether the card can't be picked now.
  final bool isDimmed;

  /// Called when the card is tapped.
  final VoidCallback? onTap;
  @override
  Widget build(BuildContext context) {
    final String? face = card;
    final Widget picture = Container(
      width: widthFor(height),
      height: height,
      clipBehavior: Clip.antiAlias,
      decoration: BoxDecoration(
        color: _fill(face),
        borderRadius: BorderRadius.circular(
          height < ConstLayout.sizeXXL
              ? ConstLayout.radiusXS
              : ConstLayout.radiusS,
        ),
      ),
      child: face == null
          ? Image.asset('assets/images/back_of_card.webp', fit: BoxFit.fill)
          : Padding(
              padding: EdgeInsets.all(
                height < ConstLayout.sizeXXL
                    ? ConstLayout.sizeXS
                    : ConstLayout.paddingM,
              ),
              child: FittedBox(child: _buildFace(face)),
            ),
    );
    return Semantics(
      button: onTap != null,
      label: face == null ? null : cardName(face, AppLocalizations.of(context)),
      excludeSemantics: true,
      onTap: onTap,
      child: GestureDetector(
        onTap: onTap,
        child: Opacity(
          opacity: isDimmed ? ConstAnimation.disabledOpacity : 1,
          child: picture,
        ),
      ),
    );
  }

  /// Name of [card] to read or say, such as `10♠` or `Freeze`.
  static String cardName(String card, AppLocalizations localizations) {
    switch (card) {
      case Flip7Card.freeze:
        return localizations.cardFreeze;
      case Flip7Card.flipThree:
        return localizations.cardFlipThree;
      case Flip7Card.secondChance:
        return localizations.cardSecondChance;
    }
    final Suit? suit = _suitOf(card);
    return suit == null
        ? card
        : '${ThirtyOneCard.label(card)}${_suitSymbols[suit]}';
  }

  /// Width of a card that is [height] tall.
  static double widthFor(double height) =>
      height * CardDimensions.width / CardDimensions.height;

  /// Builds what is printed on [face]: a picture, a number, or rank and suit.
  Widget _buildFace(String face) {
    final IconData? icon = _actionIcons[face];
    if (icon != null) {
      return Icon(icon, size: ConstLayout.textL, color: Colors.white);
    }
    if (Flip7Card.bonuses.contains(face)) {
      return CardFaceText(
        face,
        fontSize: ConstLayout.textL,
        color: AppTheme.paint,
      );
    }
    final Suit? suit = _suitOf(face);
    if (suit == null) {
      return CardFaceText(
        face,
        fontSize: ConstLayout.textL,
        color: _numberInks[int.parse(face)],
      );
    }
    final Color ink = suit == Suit.heart || suit == Suit.diamond
        ? _redInk
        : Colors.black;
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        CardFaceText(
          ThirtyOneCard.label(face),
          fontSize: ConstLayout.textL,
          color: ink,
        ),
        SvgPicture.string(
          suit.svg,
          width: ConstLayout.iconM,
          height: ConstLayout.iconM,
          colorFilter: ColorFilter.mode(ink, BlendMode.srcIn),
        ),
      ],
    );
  }

  static Color _fill(String? face) =>
      _actionFills[face] ??
      (Flip7Card.bonuses.contains(face) ? _bonusFill : Colors.white);

  /// The suit of a card of 31, or null for a card of Flip 7.
  static Suit? _suitOf(String card) {
    if (card.length != _codeLength ||
        !ThirtyOneCard.ranks.contains(card.substring(0, 1))) {
      return null;
    }
    final int index = ThirtyOneCard.suits.indexOf(ThirtyOneCard.suitOf(card));
    return index < 0 ? null : Suit.values[index];
  }
}
