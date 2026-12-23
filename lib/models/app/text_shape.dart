import 'package:cards/models/app/constants_animation.dart';
import 'package:cards/models/app/constants_layout.dart';
import 'package:material_ui/material_ui.dart';

/// The five text shapes of the app, largest first. A shape is one size and
/// one weight; every piece of UI text uses exactly one of them.
enum TextShape {
  /// Screen heroes such as a table name or a final score.
  hero(ConstLayout.textHero, FontWeight.bold),

  /// Screen and section titles, player names.
  title(ConstLayout.textTitle, FontWeight.bold),

  /// Secondary headings and prominent values.
  subtitle(ConstLayout.textSubtitle, FontWeight.normal),

  /// Buttons, column headers and short emphasized text.
  label(ConstLayout.textLabel, FontWeight.bold),

  /// Running text, descriptions and hints.
  body(ConstLayout.textBody, FontWeight.normal);

  const TextShape(this.size, this.weight);

  /// The single font family of all UI text.
  static const String fontFamily = 'GameFont';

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
