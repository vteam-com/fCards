import 'package:cards/models/app/constants_animation.dart';
import 'package:cards/models/app/constants_layout.dart';
import 'package:cards/models/app/text_shape.dart';
import 'package:material_ui/material_ui.dart';

/// Centralized app theme configuration and shared theme colors.
class AppTheme {
  static const seedColor = Color.fromARGB(255, 25, 111, 31);
  static const panelInputZone = Color.fromARGB(200, 0, 59, 0);
  static const buttonGradientTop = Color.fromARGB(255, 40, 80, 40);
  static const buttonGradientBottom = Color.fromARGB(255, 10, 20, 10);

  // Semantic button color pairs (top, bottom)
  static const buttonPrimaryTop = Color.fromARGB(255, 40, 80, 40);
  static const buttonPrimaryBottom = Color.fromARGB(255, 10, 20, 10);
  static const buttonInfoTop = Color.fromARGB(255, 40, 70, 100);
  static const buttonInfoBottom = Color.fromARGB(255, 10, 15, 25);
  static const buttonWarningTop = Color.fromARGB(255, 120, 80, 20);
  static const buttonWarningBottom = Color.fromARGB(255, 40, 25, 5);
  static const buttonDangerTop = Color.fromARGB(255, 100, 30, 30);
  static const buttonDangerBottom = Color.fromARGB(255, 30, 10, 10);
  static const buttonDisabledTop = Color.fromARGB(255, 90, 90, 90);
  static const buttonDisabledBottom = Color.fromARGB(255, 40, 40, 40);
  static final colorScheme = ColorScheme.fromSeed(
    seedColor: seedColor,
    brightness: Brightness.dark,
  );
  static const String fontFamily = TextShape.fontFamily;
  static final onSurface = colorScheme.onSurface;
  static final surfaceBackground = colorScheme.surface;
  // Dividers use the muted text color so they stay visible on the table.
  static final dividerColor = onSurface.withAlpha(
    ConstAnimation.mutedTextAlpha,
  );

  // Hints use the muted text alpha so they keep WCAG AA contrast.
  static final onSurfaceHint = onSurface.withAlpha(
    ConstAnimation.mutedTextAlpha,
  );

  /// Builds a shared vertical surface gradient for buttons and toolbars.
  static LinearGradient surfaceGradient({
    required Color topColor,
    required Color bottomColor,
    bool softenBottom = true,
    Alignment begin = Alignment.topCenter,
    Alignment end = Alignment.bottomCenter,
  }) => LinearGradient(
    begin: begin,
    end: end,
    colors: [
      topColor,
      softenBottom ? bottomColor.withAlpha(ConstLayout.alphaL) : bottomColor,
    ],
  );

  /// Builds the shared green chrome used by the main menu buttons.
  static LinearGradient menuSurfaceGradient({
    Alignment begin = Alignment.topCenter,
    Alignment end = Alignment.bottomCenter,
  }) => surfaceGradient(
    topColor: buttonGradientTop,
    bottomColor: buttonGradientBottom,
    begin: begin,
    end: end,
  );

  /// Builds the themed `ThemeData` used across the app.
  static ThemeData get theme {
    final baseTheme = ThemeData.dark();
    final colorScheme = ColorScheme.fromSeed(
      seedColor: seedColor,
      brightness: Brightness.dark,
    ).copyWith(secondary: Colors.yellow, tertiary: Colors.teal.shade300);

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
        .apply(
          fontFamily: fontFamily,
          bodyColor: onSurface,
          displayColor: onSurface,
        );

    return baseTheme.copyWith(
      brightness: Brightness.light,
      colorScheme: colorScheme,
      scaffoldBackgroundColor: surfaceBackground,
      cardColor: surfaceBackground,
      textTheme: sizedTextTheme,
      hintColor: onSurfaceHint,
      // Dividers Material draws itself match AppDivider.
      dividerTheme: DividerThemeData(
        color: dividerColor,
        thickness: ConstLayout.strokeXS,
        space: ConstLayout.sizeL,
      ),
      textSelectionTheme: TextSelectionThemeData(
        cursorColor: colorScheme.secondary,
        selectionColor: colorScheme.secondary.withAlpha(ConstLayout.alphaM),
        selectionHandleColor: colorScheme.secondary,
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: onSurface.withAlpha(ConstLayout.alphaH),
        hintStyle: TextShape.body.styleWith(onSurfaceHint),
        labelStyle: body,
        enabledBorder: OutlineInputBorder(
          borderSide: BorderSide(
            color: colorScheme.primary.withAlpha(ConstLayout.alphaM),
            width: ConstLayout.strokeXS,
          ),
        ),
        focusedBorder: OutlineInputBorder(
          borderSide: BorderSide(
            color: colorScheme.secondary,
            width: ConstLayout.strokeM,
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
            side: BorderSide(
              color: colorScheme.primary.withAlpha(ConstLayout.alphaH),
              width: ConstLayout.strokeXS,
            ),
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
