import 'package:cards/models/app/constants_animation.dart';
import 'package:cards/models/app/constants_layout.dart';
import 'package:material_ui/material_ui.dart';

/// The five text shapes of the app, largest first. A shape is one size and
/// one weight; every piece of UI text uses exactly one of them.
enum TextShape {
  /// Screen heroes such as a table name or a final score.
  hero(ConstLayout.textHero, FontWeight.bold, tableFontFamily),

  /// Screen and section titles, player names.
  title(ConstLayout.textTitle, FontWeight.bold, tableFontFamily),

  /// Buttons, column headers and short emphasized text.
  label(ConstLayout.textLabel, FontWeight.bold, tableFontFamily),

  /// Instructions and other text that has to stand out while being read.
  subtitle(ConstLayout.textSubtitle, FontWeight.normal, bodyFontFamily),

  /// Running text, descriptions and hints.
  body(ConstLayout.textBody, FontWeight.normal, bodyFontFamily);

  const TextShape(this.size, this.weight, this.fontFamily);

  /// The font of running text.
  static const String bodyFontFamily = 'Roboto';

  /// The font of the lettering painted on the table. It is only bundled in
  /// bold.
  static const String tableFontFamily = 'TableFont';

  /// Font family of the shape.
  final String fontFamily;

  /// Font size of the shape.
  final double size;

  /// Font weight of the shape.
  final FontWeight weight;

  /// Returns the style of this shape drawn in [color].
  TextStyle styleWith(Color color) {
    return TextStyle(
      fontFamily: fontFamily,
      fontSize: size,
      fontWeight: weight,
      height: ConstLayout.textLineHeight,
      color: color,
    );
  }
}

/// The four text colors of the app.
enum TextColor {
  /// Default text on the table top and on panels.
  normal,

  /// De-emphasized text: hints, captions, secondary details.
  muted,

  /// Highlighted text: titles in the app bar, the active player, totals.
  accent,

  /// Errors and warnings.
  alert;

  /// Returns the color this tone takes in [colorScheme].
  Color resolve(ColorScheme colorScheme) {
    switch (this) {
      case TextColor.normal:
        return colorScheme.onSurface;
      case TextColor.muted:
        return colorScheme.onSurface.withAlpha(ConstAnimation.mutedTextAlpha);
      case TextColor.accent:
        return colorScheme.secondary;
      case TextColor.alert:
        return colorScheme.error;
    }
  }
}
