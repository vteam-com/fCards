import 'dart:ui';

import 'package:cards/gen/l10n/app_localizations.dart';
import 'package:cards/models/game/backend_model.dart';
import 'package:cards/models/game/game_history.dart';
import 'package:cards/models/game/game_model.dart';
import 'package:cards/models/game/game_styles.dart';
import 'package:cards/screens/game/game_screen.dart';
import 'package:cards/widgets/player/player_zone_widget.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// Sizes the test window in logical pixels, with optional display features.
void _setScreen(
  WidgetTester tester,
  Size size, {
  List<DisplayFeature> features = const <DisplayFeature>[],
}) {
  tester.view.physicalSize = size;
  tester.view.devicePixelRatio = 1.0;
  tester.view.displayFeatures = features;
  addTearDown(tester.view.reset);
}

DisplayFeature _hinge(Rect bounds) => DisplayFeature(
  bounds: bounds,
  type: DisplayFeatureType.hinge,
  state: DisplayFeatureState.postureHalfOpened,
);

/// Shows a two-player game and returns the on-screen rect of each zone.
Future<List<Rect>> _pumpGame(WidgetTester tester) async {
  final GameModel gameModel = GameModel(
    gameStyle: GameStyles.frenchCards9,
    roomName: 'testRoom',
    roomHistory: <GameHistory>[],
    loginUserName: 'BOB',
    names: <String>['BOB', 'SUE'],
    cardsToDeal: 9,
    deck: DeckModel(numberOfDecks: 1, gameStyle: GameStyles.frenchCards9),
    isNewGame: true,
  );
  await tester.pumpWidget(
    MaterialApp(
      localizationsDelegates: AppLocalizations.localizationsDelegates,
      supportedLocales: AppLocalizations.supportedLocales,
      home: GameScreen(gameModel: gameModel),
    ),
  );
  // The tabletop background animates forever, so pumpAndSettle never returns.
  for (int i = 0; i < 8; i++) {
    await tester.pump(const Duration(milliseconds: 100));
  }
  return tester
      .widgetList<PlayerZoneWidget>(find.byType(PlayerZoneWidget))
      .map((PlayerZoneWidget zone) => tester.getRect(find.byWidget(zone)))
      .toList();
}

void main() {
  setUp(() {
    isRunningOffLine = true;
    SharedPreferences.setMockInitialValues(<String, Object>{});
  });
  tearDown(() => isRunningOffLine = false);

  testWidgets('stacks players in one column on a phone held upright', (
    WidgetTester tester,
  ) async {
    _setScreen(tester, const Size(390, 844));
    final List<Rect> zones = await _pumpGame(tester);

    expect(zones, hasLength(2));
    expect(zones[1].top, greaterThan(zones[0].bottom));
    expect(zones[0].width, lessThanOrEqualTo(390));
  });

  testWidgets('places players side by side on an unfolded foldable', (
    WidgetTester tester,
  ) async {
    _setScreen(tester, const Size(820, 1000));
    final List<Rect> zones = await _pumpGame(tester);

    expect(zones[0].top, zones[1].top);
    expect(zones[1].left, greaterThan(zones[0].right));
  });

  testWidgets('shrinks players into a strip on a phone in landscape', (
    WidgetTester tester,
  ) async {
    _setScreen(tester, const Size(844, 390));
    final List<Rect> zones = await _pumpGame(tester);

    expect(zones[0].top, zones[1].top);
    expect(zones[0].bottom, lessThanOrEqualTo(390));
    expect(zones[1].left, greaterThan(zones[0].right));
  });

  testWidgets('splits players across a book fold', (WidgetTester tester) async {
    _setScreen(
      tester,
      const Size(820, 1000),
      features: <DisplayFeature>[_hinge(const Rect.fromLTWH(405, 0, 10, 1000))],
    );
    final List<Rect> zones = await _pumpGame(tester);

    expect(zones[0].right, lessThanOrEqualTo(405));
    expect(zones[1].left, greaterThanOrEqualTo(415));
  });

  testWidgets('splits players across a tabletop fold', (
    WidgetTester tester,
  ) async {
    _setScreen(
      tester,
      const Size(1000, 820),
      features: <DisplayFeature>[_hinge(const Rect.fromLTWH(0, 405, 1000, 10))],
    );
    final List<Rect> zones = await _pumpGame(tester);

    expect(zones[0].bottom, lessThanOrEqualTo(405));
    expect(zones[1].top, greaterThanOrEqualTo(415));
  });
}
