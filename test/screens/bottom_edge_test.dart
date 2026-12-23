import 'package:cards/models/game/backend_model.dart';
import 'package:cards/models/game/game_styles.dart';
import 'package:cards/models/game/memory_table_store.dart';
import 'package:cards/models/game/score_sheet_setup.dart';
import 'package:cards/models/game/table_service.dart';
import 'package:cards/screens/debug/hig_screen.dart';
import 'package:cards/screens/game/game_screen.dart';
import 'package:cards/screens/keepscore/golf_score_screen.dart';
import 'package:cards/widgets/player/player_zone_widget.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../helpers/test_helpers.dart';

const double _width = 844;
const double _height = 390;
const double _homeIndicator = 21;

/// Shows [home] on a phone in landscape with a home indicator.
Future<void> _pump(WidgetTester tester, Widget home) async {
  setScreen(tester, const Size(_width, _height));
  tester.view.padding = const FakeViewPadding(bottom: _homeIndicator);
  await tester.pumpWidget(localizedApp(home));
  // The tabletop background animates forever, so pumpAndSettle never returns.
  await settle(tester);
}

void main() {
  setUp(() {
    isRunningOffLine = true;
    TableService.store = MemoryTableStore();
    SharedPreferences.setMockInitialValues(<String, Object>{});
  });
  tearDown(() => isRunningOffLine = false);

  testWidgets('scrolling screens reach the bottom edge', (
    WidgetTester tester,
  ) async {
    await _pump(tester, const HigScreen());
    expect(tester.getRect(find.byType(ListView)).bottom, _height);
  });

  testWidgets('the score sheet rounds reach the bottom edge', (
    WidgetTester tester,
  ) async {
    await _pump(
      tester,
      const GolfScoreScreen(
        setup: ScoreSheetSetup(
          gameType: GameStyles.frenchCards9,
          tableName: 'LUCKY FOX',
          players: <String>['BOB', 'SUE'],
        ),
      ),
    );
    expect(
      tester.getRect(find.byType(SingleChildScrollView).first).bottom,
      _height,
    );
  });

  testWidgets('game zones stay above the home indicator', (
    WidgetTester tester,
  ) async {
    await _pump(tester, GameScreen(gameModel: newTestGame()));
    for (final Element zone in find.byType(PlayerZoneWidget).evaluate()) {
      expect(
        tester.getRect(find.byWidget(zone.widget)).bottom,
        lessThanOrEqualTo(_height - _homeIndicator),
      );
    }
  });
}
