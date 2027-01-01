import 'package:cards/models/app/app_theme.dart';
import 'package:cards/models/app/constants_layout.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:material_ui/material_ui.dart';

/// The four suits, in the order they are painted on the table.
enum Suit {
  /// Spades.
  spade(
    'M12 2C9 7 3 10 3 15a4.3 4.3 0 0 0 7.6 2.8L9.5 22h5l-1.1-4.2'
    'A4.3 4.3 0 0 0 21 15c0-5-6-8-9-13z',
  ),

  /// Hearts.
  heart('M12 21C5 15 2 12 2 8a5 5 0 0 1 10-1.5A5 5 0 0 1 22 8c0 4-3 7-10 13z'),

  /// Clubs.
  club(
    'M12 2a4.6 4.6 0 0 0-3.9 7A4.6 4.6 0 1 0 10.7 17L9.5 22h5l-1.2-5'
    'A4.6 4.6 0 1 0 15.9 9 4.6 4.6 0 0 0 12 2z',
  ),

  /// Diamonds.
  diamond('M12 1.5 20 12l-8 10.5L4 12z');

  const Suit(this.path);

  static const String _svgStart = '<svg viewBox="0 0 24 24"><path d="';
  static const String _svgEnd = '"/></svg>';

  /// Outline of the suit in a box of 24 by 24, as SVG path data.
  final String path;

  /// The suit as an SVG picture.
  String get svg => '$_svgStart$path$_svgEnd';
}

/// A suit painted on the table in yellow.
class SuitIcon extends StatelessWidget {
  /// Creates the icon of [suit].
  const SuitIcon(this.suit, {super.key, this.size = ConstLayout.iconS});

  /// Width and height of the icon.
  final double size;

  /// The suit painted.
  final Suit suit;

  @override
  Widget build(BuildContext context) {
    return SvgPicture.string(
      suit.svg,
      width: size,
      height: size,
      colorFilter: const ColorFilter.mode(AppTheme.paint, BlendMode.srcIn),
      excludeFromSemantics: true,
    );
  }
}
