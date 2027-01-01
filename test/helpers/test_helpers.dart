import 'dart:ui';

import 'package:cards/gen/l10n/app_localizations.dart';
import 'package:cards/models/app/text_shape.dart';
import 'package:cards/models/game/game_constants.dart';
import 'package:cards/models/game/game_history.dart';
import 'package:cards/models/game/game_model.dart';
import 'package:cards/models/game/game_styles.dart';
import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';

/// Color of the felt where the light over the table is brightest, averaged
/// over the weave.
const Color litFeltColor = Color.fromARGB(255, 19, 99, 59);

/// Returns the WCAG contrast ratio of [color] drawn on the lightest part of
/// the felt.
double contrastOnFelt(Color color) {
  const Color background = litFeltColor;
  final double foreground = Color.alphaBlend(
    color,
    background,
  ).computeLuminance();
  final double back = background.computeLuminance();
  final double lighter = foreground > back ? foreground : back;
  final double darker = foreground > back ? back : foreground;
  return (lighter + 0.05) / (darker + 0.05);
}

/// Wraps [home] in a [MaterialApp] with the app's localizations, in [locale]
/// or else the language of the test device.
Widget localizedApp(Widget home, {Locale? locale}) => MaterialApp(
  locale: locale,
  localizationsDelegates: AppLocalizations.localizationsDelegates,
  supportedLocales: AppLocalizations.supportedLocales,
  home: home,
);

/// A new game of 9 Cards between [names], dealt and ready to play.
GameModel newTestGame({List<String> names = const <String>['BOB', 'SUE']}) =>
    GameModel(
      gameStyle: GameStyles.frenchCards9,
      roomName: 'testRoom',
      roomHistory: <GameHistory>[],
      loginUserName: names.first,
      names: names,
      cardsToDeal: 9,
      deck: DeckModel(
        numberOfDecks: GameConstants.calculateDecks(names.length),
        gameStyle: GameStyles.frenchCards9,
      ),
      isNewGame: true,
    );

/// Sizes the test window in logical pixels, with optional display features
/// such as a foldable's hinge, and restores it after the test.
void setScreen(
  WidgetTester tester,
  Size size, {
  List<DisplayFeature> features = const <DisplayFeature>[],
}) {
  tester.view.physicalSize = size;
  tester.view.devicePixelRatio = 1.0;
  tester.view.displayFeatures = features;
  addTearDown(tester.view.reset);
}

/// Lets async work finish. Cards that can be picked wiggle forever, so
/// pumpAndSettle would never return.
Future<void> settle(WidgetTester tester) async {
  for (int i = 0; i < 8; i++) {
    await tester.pump(const Duration(milliseconds: 100));
  }
}

/// Loads the fonts of the app; the default test font is far wider.
Future<void> loadAppFonts() async {
  for (final (String family, String asset) in <(String, String)>[
    (TextShape.tableFontFamily, 'assets/fonts/Rokkitt/Rokkitt-Bold.ttf'),
    (TextShape.bodyFontFamily, 'assets/fonts/Roboto/Roboto-Regular.ttf'),
  ]) {
    await (FontLoader(family)..addFont(rootBundle.load(asset))).load();
  }
}
