import 'package:cards/gen/l10n/app_localizations.dart';
import 'package:cards/models/game/backend_model.dart';
import 'package:cards/models/game/game_styles.dart';
import 'package:cards/models/game/memory_table_store.dart';
import 'package:cards/models/game/score_sheet_setup.dart';
import 'package:cards/models/game/table_service.dart';
import 'package:cards/models/table_game/table_game.dart';
import 'package:cards/screens/leaderboard/leaderboard_screen.dart';
import 'package:cards/screens/table_game/table_game_screen.dart';
import 'package:cards/screens/tables/join_table_screen.dart';
import 'package:cards/screens/tables/lobby_screen.dart';
import 'package:cards/screens/tables/start_table_screen.dart';
import 'package:cards/widgets/helpers/input_keyboard.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../helpers/test_helpers.dart';

/// Players the offline backend reports in every room.
const List<String> _demoPlayers = <String>['BOB', 'SUE', 'JOHN', 'MARY'];

Widget _app(Widget home, {List<ScoreSheetSetup>? openedSheets}) => MaterialApp(
  localizationsDelegates: AppLocalizations.localizationsDelegates,
  supportedLocales: AppLocalizations.supportedLocales,
  home: home,
  onGenerateRoute: (RouteSettings settings) {
    final Object? arguments = settings.arguments;
    if (arguments is ScoreSheetSetup) {
      openedSheets?.add(arguments);
    }
    return MaterialPageRoute<void>(
      settings: settings,
      builder: (BuildContext _) => const Scaffold(body: Text('sheet')),
    );
  },
);

/// Types [names] in the add-player sheet of the players section.
Future<void> _addPlayers(WidgetTester tester, String names) async {
  await tester.ensureVisible(find.byKey(const Key('players.add')));
  await tester.pump();
  await tester.tap(find.byKey(const Key('players.add')));
  await settle(tester);
  await tester.enterText(
    find.descendant(
      of: find.byKey(const Key('players.nameField')),
      matching: find.byType(TextField),
    ),
    names,
  );
  await tester.testTextInput.receiveAction(TextInputAction.done);
  await settle(tester);
}

/// Walks the physical-card start flow for [gameType] with [others] added.
Future<void> _startInPerson(
  WidgetTester tester,
  GameStyles gameType,
  List<String> others,
) async {
  await tester.tap(find.byKey(Key('gameType.${gameType.name}')));
  await settle(tester);
  expect(find.text('Who is playing?'), findsOneWidget);
  await _addPlayers(tester, others.join(','));
  await tester.tap(find.byKey(const Key('startTable.startSheet')));
  await settle(tester);
}

void main() {
  setUp(() {
    isRunningOffLine = true;
    TableService.store = MemoryTableStore();
    SharedPreferences.setMockInitialValues(<String, Object>{
      'guest_initials': 'JP',
    });
  });
  tearDown(() => isRunningOffLine = false);

  testWidgets('starting a new virtual table opens its lobby', (
    WidgetTester tester,
  ) async {
    await tester.pumpWidget(
      _app(const StartTableScreen(cards: CardMedium.virtual)),
    );
    await settle(tester);

    await tester.tap(find.byKey(const Key('gameType.skyjo')));
    await settle(tester);
    expect(find.text('You have no tables for this game yet.'), findsOneWidget);

    await tester.tap(find.byKey(const Key('startTable.newTable')));
    await settle(tester);

    expect(find.byType(LobbyScreen), findsOneWidget);
    expect(find.text('Skyjo'), findsOneWidget);
    expect(
      find.text('New table for this group. Its name is yours to change.'),
      findsOneWidget,
    );
    for (final String player in <String>[..._demoPlayers, 'JP']) {
      expect(find.text(player), findsWidgets);
    }
  });

  testWidgets('a lobby shows the table this exact group already plays at', (
    WidgetTester tester,
  ) async {
    await TableService.resolveTable(
      gameType: GameStyles.frenchCards9,
      players: <String>[..._demoPlayers, 'JP'],
      proposedName: 'LUCKY FOX',
    );
    final GameLobby lobby = await TableService.openLobby(
      gameType: GameStyles.frenchCards9,
      cards: CardMedium.virtual,
      name: 'PROPOSED NAME',
    );

    await tester.pumpWidget(_app(LobbyScreen(lobbyId: lobby.id)));
    await settle(tester);

    expect(find.text('"LUCKY FOX"'), findsOneWidget);
    expect(find.text('PROPOSED NAME'), findsNothing);
    expect(
      find.text('This group already plays at this table.'),
      findsOneWidget,
    );
  });

  testWidgets('in person, a new group gets a new table for its players', (
    WidgetTester tester,
  ) async {
    final List<ScoreSheetSetup> opened = <ScoreSheetSetup>[];
    await tester.pumpWidget(
      _app(
        const StartTableScreen(cards: CardMedium.physical),
        openedSheets: opened,
      ),
    );
    await settle(tester);

    await _startInPerson(tester, GameStyles.skyjo, <String>['bob', 'SUE']);

    expect(opened, hasLength(1));
    expect(opened.single.gameType, GameStyles.skyjo);
    expect(opened.single.players, <String>['JP', 'BOB', 'SUE']);
    final GameTable? table = await TableService.findTable(
      GameStyles.skyjo,
      <String>['JP', 'BOB', 'SUE'],
    );
    expect(table, isNotNull);
    expect(opened.single.tableName, table!.name);
  });

  testWidgets('in person, a known group reopens its existing table', (
    WidgetTester tester,
  ) async {
    await TableService.resolveTable(
      gameType: GameStyles.frenchCards9,
      players: <String>['JP', 'BOB'],
      proposedName: 'LUCKY FOX',
    );
    final List<ScoreSheetSetup> opened = <ScoreSheetSetup>[];
    await tester.pumpWidget(
      _app(
        const StartTableScreen(cards: CardMedium.physical),
        openedSheets: opened,
      ),
    );
    await settle(tester);

    await _startInPerson(tester, GameStyles.frenchCards9, <String>['BOB']);

    expect(opened.single.tableName, 'LUCKY FOX');
  });

  testWidgets('the leaderboard is always one game type, no "All Games"', (
    WidgetTester tester,
  ) async {
    await tester.pumpWidget(_app(const LeaderboardScreen()));
    await settle(tester);

    for (final GameStyles gameType in GameStyles.values) {
      expect(
        find.byKey(Key('leaderboard.gameType.${gameType.name}')),
        findsOneWidget,
      );
    }
    expect(find.text('All Games'), findsNothing);
  });

  testWidgets('only games with a grid of cards have a score sheet', (
    WidgetTester tester,
  ) async {
    await tester.pumpWidget(
      _app(const StartTableScreen(cards: CardMedium.physical)),
    );
    await settle(tester);
    expect(find.byKey(const Key('gameType.skyjo')), findsOneWidget);
    expect(find.byKey(const Key('gameType.flip7')), findsNothing);
    expect(find.byKey(const Key('gameType.thirtyOne')), findsNothing);
  });

  for (final GameStyles gameType in const <GameStyles>[
    GameStyles.flip7,
    GameStyles.thirtyOne,
  ]) {
    testWidgets('a ${gameType.name} table starts from its lobby', (
      WidgetTester tester,
    ) async {
      await tester.pumpWidget(
        _app(const StartTableScreen(cards: CardMedium.virtual)),
      );
      await settle(tester);
      final Finder option = find.byKey(Key('gameType.${gameType.name}'));
      await tester.ensureVisible(option);
      await tester.pump();
      await tester.tap(option);
      await settle(tester);
      await tester.tap(find.byKey(const Key('startTable.newTable')));
      await settle(tester);
      await tester.tap(find.byKey(const Key('lobby.startGame')));
      await settle(tester);
      expect(
        tester.widget<TableGameScreen>(find.byType(TableGameScreen)).game,
        isA<TableGame>().having(
          (TableGame game) => game.gameStyle,
          'gameStyle',
          gameType,
        ),
      );
      expect(tester.takeException(), isNull);
    });
  }

  testWidgets(
    'who is playing: typed players show as pills and can be removed',
    (WidgetTester tester) async {
      await tester.pumpWidget(
        _app(const StartTableScreen(cards: CardMedium.physical)),
      );
      await settle(tester);
      await tester.tap(find.byKey(const Key('gameType.frenchCards9')));
      await settle(tester);
      expect(find.text('1 player'), findsOneWidget);
      expect(find.byKey(const Key('invite.qrCode')), findsNothing);

      await _addPlayers(tester, 'BOB');
      expect(find.text('2 players'), findsOneWidget);
      expect(find.byKey(const Key('playerPill.remove.JP')), findsNothing);

      await tester.tap(find.byKey(const Key('playerPill.remove.BOB')));
      await settle(tester);
      expect(find.text('1 player'), findsOneWidget);
      expect(find.text('BOB'), findsNothing);
    },
  );

  testWidgets('tapping a game type moves on, back returns to it', (
    WidgetTester tester,
  ) async {
    await tester.pumpWidget(
      _app(const StartTableScreen(cards: CardMedium.virtual)),
    );
    await settle(tester);
    expect(find.byIcon(Icons.radio_button_unchecked), findsNothing);
    expect(
      find.byIcon(Icons.chevron_right),
      findsNWidgets(GameStyles.values.length),
    );

    await tester.tap(find.byKey(const Key('gameType.skyjo')));
    await settle(tester);
    expect(find.text('Where are you playing?'), findsOneWidget);

    await tester.tap(find.byType(BackButton));
    await settle(tester);
    expect(find.text('What type of game?'), findsOneWidget);
    expect(find.byType(StartTableScreen), findsOneWidget);
  });

  testWidgets('step lists scroll to the bottom edge in phone landscape', (
    WidgetTester tester,
  ) async {
    setScreen(tester, const Size(844, 390));
    tester.view.padding = const FakeViewPadding(bottom: 21);
    await tester.pumpWidget(
      _app(const StartTableScreen(cards: CardMedium.virtual)),
    );
    await settle(tester);
    await tester.tap(find.byKey(const Key('gameType.skyjo')));
    await settle(tester);

    expect(tester.getRect(find.byType(SingleChildScrollView)).bottom, 390);
    expect(find.text('Step 2 of 2'), findsNothing);
  });

  testWidgets('the lobby fits a small phone with Start Game pinned', (
    WidgetTester tester,
  ) async {
    setScreen(tester, const Size(320, 568));
    tester.view.padding = const FakeViewPadding(top: 20, bottom: 21);
    final GameLobby lobby = await TableService.openLobby(
      gameType: GameStyles.skyjo,
      cards: CardMedium.virtual,
      name: 'COSY ROCKET',
    );
    await tester.pumpWidget(_app(LobbyScreen(lobbyId: lobby.id)));
    await settle(tester);

    // The quoted table name is the title, so the invite does not repeat it;
    // others join by the QR code.
    expect(find.text('"COSY ROCKET"'), findsOneWidget);
    expect(find.text('Table: "COSY ROCKET"'), findsNothing);
    expect(find.byKey(const Key('invite.qrCode')), findsOneWidget);
    // Start Game is reachable without scrolling.
    expect(
      tester.getRect(find.byKey(const Key('lobby.startGame'))).bottom,
      lessThanOrEqualTo(568 - 21),
    );
    // The player on this device cannot remove themselves.
    expect(find.byKey(const Key('playerPill.remove.JP')), findsNothing);

    // Offline, the demo players are already in the room.
    expect(find.text('5 players'), findsOneWidget);
    await _addPlayers(tester, 'ZOE');
    expect(find.text('6 players'), findsOneWidget);
    expect(find.byKey(const Key('playerPill.remove.ZOE')), findsOneWidget);

    await tester.ensureVisible(find.byKey(const Key('lobby.rules')));
    await tester.pump();
    await tester.tap(find.byKey(const Key('lobby.rules')));
    await settle(tester);
    expect(find.text('Game Rules'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('join: typing filters the open tables, no A-Z keyboard', (
    WidgetTester tester,
  ) async {
    setScreen(tester, const Size(390, 700));
    tester.view.padding = const FakeViewPadding(bottom: 21);
    await TableService.openLobby(
      gameType: GameStyles.frenchCards9,
      cards: CardMedium.virtual,
      name: 'SWIFT WALRUS',
    );
    await TableService.openLobby(
      gameType: GameStyles.skyjo,
      cards: CardMedium.virtual,
      name: 'COSY ROCKET',
    );
    await tester.pumpWidget(_app(const JoinTableScreen()));
    await settle(tester);

    expect(find.byType(InputKeyboard), findsNothing);
    expect(find.text('"SWIFT WALRUS"'), findsOneWidget);
    expect(find.text('"COSY ROCKET"'), findsOneWidget);
    // The tables scroll to the bottom edge of the screen.
    expect(tester.getRect(find.byType(ListView)).bottom, 700);

    final Finder field = find.descendant(
      of: find.byKey(const Key('joinTable.search')),
      matching: find.byType(TextField),
    );
    await tester.enterText(field, 'cosy');
    await settle(tester);
    expect(find.text('"SWIFT WALRUS"'), findsNothing);
    expect(find.text('"COSY ROCKET"'), findsOneWidget);

    await tester.enterText(field, 'zzz');
    await settle(tester);
    expect(find.text('No table found with that name.'), findsOneWidget);
  });
}
