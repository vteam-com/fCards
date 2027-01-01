import 'dart:ui';

import 'package:cards/gen/l10n/app_localizations.dart';
import 'package:cards/models/app/constants_animation.dart';
import 'package:cards/models/game/game_constants.dart';
import 'package:cards/models/game/game_history.dart';
import 'package:cards/models/game/game_model.dart';
import 'package:cards/models/game/game_styles.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';

/// Lightest table-top color measured on a device: the lit felt under the
/// ambient glow, before the dark tint.
const Color lightestTableColor = Color.fromARGB(255, 80, 140, 60);

/// Returns the WCAG contrast ratio of [color] drawn on the lightest part of
/// the tinted table top.
double contrastOnTintedTable(Color color) {
  final Color background = Color.alphaBlend(
    Colors.black.withAlpha(ConstAnimation.tableTopScrimAlpha),
    lightestTableColor,
  );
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

/// Lets async work finish. The table top background animates forever, so
/// pumpAndSettle would never return.
Future<void> settle(WidgetTester tester) async {
  for (int i = 0; i < 8; i++) {
    await tester.pump(const Duration(milliseconds: 100));
  }
}
