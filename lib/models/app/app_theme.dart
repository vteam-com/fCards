import 'package:cards/models/app/constants_animation.dart';
import 'package:cards/models/app/constants_layout.dart';
import 'package:cards/models/app/text_shape.dart';
import 'package:material_ui/material_ui.dart';

/// Centralized app theme configuration and shared theme colors.
class AppTheme {
  /// Color the felt averages to; fills the table until its image has loaded.
  static const felt = Color.fromARGB(255, 11, 85, 49);

  /// Darker felt, for dialogs and menus that lie on top of the table.
  static const feltDark = Color.fromARGB(255, 8, 64, 37);

  /// Shade over the felt that sets off a button or an input.
  static const feltShade = Color.fromARGB(89, 0, 30, 14);

  /// Light of the lamp over the middle of the table.
  static const feltLight = Color.fromARGB(55, 40, 150, 86);

  /// Shade at the edges of the table, away from the lamp.
  static const feltEdge = Color.fromARGB(144, 0, 20, 8);

  /// The yellow paint of lettering and lines on the table.
  static const paint = Color.fromARGB(255, 247, 206, 70);

  /// Worn paint, for the lines that only separate things.
  static const paintFaded = Color.fromARGB(178, 247, 206, 70);

  /// Text and icons on a patch filled with [paint].
  static const onPaint = Color.fromARGB(255, 29, 26, 8);

  /// The white of chalk and card stock, for running text.
  static const cream = Color.fromARGB(255, 244, 237, 216);

  /// Errors, warnings and the losing side.
  static const alert = Color.fromARGB(255, 255, 194, 181);

  /// A player who turned over all their cards and waits for the others.
  static const finished = Color.fromARGB(255, 156, 201, 255);

  // The walnut rail around the table: its average color and its shadows.
  static const rail = Color.fromARGB(255, 61, 45, 30);
  static const railDark = Color.fromARGB(255, 28, 21, 14);

  static const panelInputZone = Color.fromARGB(144, 0, 40, 20);

  // Semantic button fills; the normal button is a shade on the felt.
  static const buttonPrimary = paint;
  static const buttonInfo = Color.fromARGB(255, 32, 78, 122);
  static const buttonWarning = Color.fromARGB(255, 128, 78, 14);
  static const buttonDanger = Color.fromARGB(255, 150, 38, 30);
  static const buttonDisabled = Color.fromARGB(255, 70, 80, 74);

  static final colorScheme =
      ColorScheme.fromSeed(
        seedColor: felt,
        brightness: Brightness.dark,
      ).copyWith(
        primary: paint,
        onPrimary: onPaint,
        secondary: paint,
        onSecondary: onPaint,
        tertiary: finished,
        error: alert,
        surface: feltDark,
        onSurface: cream,
        outline: paintFaded,
      );
  static const onSurface = cream;
  static const surfaceBackground = feltDark;

  // Hints use the muted text alpha so they keep WCAG AA contrast.
  static final onSurfaceHint = onSurface.withAlpha(
    ConstAnimation.mutedTextAlpha,
  );

  /// The shade toward the lower edge of the rail, which makes it look round.
  static const LinearGradient railShade = LinearGradient(
    begin: Alignment.topCenter,
    end: Alignment.bottomCenter,
    colors: [Colors.transparent, Colors.black26],
  );

  /// Returns [theme] with the text and icon colors that read on [paint].
  static ThemeData onPaintTheme(ThemeData theme) => theme.copyWith(
    colorScheme: theme.colorScheme.copyWith(
      onSurface: onPaint,
      secondary: onPaint,
      error: buttonDanger,
    ),
    iconTheme: theme.iconTheme.copyWith(color: onPaint),
  );

  /// Builds the themed `ThemeData` used across the app.
  static ThemeData get theme {
    final baseTheme = ThemeData.dark();
    final baseTextTheme = baseTheme.textTheme;
    // Every Material text role maps onto one of the app's five text shapes.
    final TextStyle hero = TextShape.hero.styleWith(onSurface);
    final TextStyle title = TextShape.title.styleWith(onSurface);
    final TextStyle subtitle = TextShape.subtitle.styleWith(onSurface);
    final TextStyle label = TextShape.label.styleWith(onSurface);
    final TextStyle body = TextShape.body.styleWith(onSurface);
    final sizedTextTheme = baseTextTheme
        .copyWith(
          displayLarge: hero,
          displayMedium: hero,
          displaySmall: hero,
          headlineLarge: title,
          headlineMedium: title,
          headlineSmall: title,
          titleLarge: subtitle,
          titleMedium: label,
          titleSmall: label,
          bodyLarge: body,
          bodyMedium: body,
          bodySmall: body,
          labelLarge: label,
          labelMedium: label,
          labelSmall: label,
        )
        .apply(bodyColor: onSurface, displayColor: onSurface);

    return baseTheme.copyWith(
      brightness: Brightness.light,
      colorScheme: colorScheme,
      scaffoldBackgroundColor: surfaceBackground,
      cardColor: surfaceBackground,
      canvasColor: surfaceBackground,
      dialogTheme: DialogThemeData(
        backgroundColor: surfaceBackground,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(ConstLayout.radiusM),
          side: const BorderSide(color: paint, width: ConstLayout.strokeM),
        ),
      ),
      snackBarTheme: SnackBarThemeData(
        backgroundColor: railDark,
        contentTextStyle: body,
      ),
      textTheme: sizedTextTheme,
      hintColor: onSurfaceHint,
      // Dividers Material draws itself match AppDivider.
      dividerTheme: DividerThemeData(
        color: paintFaded,
        thickness: ConstLayout.strokeM,
        space: ConstLayout.sizeL,
      ),
      textSelectionTheme: TextSelectionThemeData(
        cursorColor: colorScheme.secondary,
        selectionColor: colorScheme.secondary.withAlpha(ConstLayout.alphaM),
        selectionHandleColor: colorScheme.secondary,
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: feltShade,
        hintStyle: TextShape.body.styleWith(onSurfaceHint),
        labelStyle: body,
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(ConstLayout.radiusM),
          borderSide: BorderSide(color: paintFaded, width: ConstLayout.strokeS),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(ConstLayout.radiusM),
          borderSide: BorderSide(
            color: colorScheme.secondary,
            width: ConstLayout.strokeL,
          ),
        ),
        contentPadding: const EdgeInsets.symmetric(
          horizontal: ConstLayout.sizeM,
          vertical: ConstLayout.sizeS,
        ),
      ),
      elevatedButtonTheme: ElevatedButtonThemeData(
        style: ElevatedButton.styleFrom(
          backgroundColor: surfaceBackground,
          foregroundColor: onSurface,
          padding: const EdgeInsets.symmetric(
            horizontal: ConstLayout.paddingXL,
            vertical: ConstLayout.paddingL,
          ),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(ConstLayout.radiusM),
            side: BorderSide(color: paintFaded, width: ConstLayout.strokeS),
          ),
        ),
      ),
      textButtonTheme: TextButtonThemeData(
        style: TextButton.styleFrom(
          foregroundColor: onSurface,
          padding: const EdgeInsets.symmetric(
            horizontal: ConstLayout.paddingXL,
            vertical: ConstLayout.paddingL,
          ),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(ConstLayout.radiusM),
          ),
        ),
      ),
      appBarTheme: AppBarTheme(
        backgroundColor: surfaceBackground,
        titleTextStyle: TextShape.title.styleWith(colorScheme.secondary),
        iconTheme: IconThemeData(color: onSurface),
      ),
      iconTheme: IconThemeData(color: onSurface),
      primaryIconTheme: IconThemeData(color: onSurface),
    );
  }
}
