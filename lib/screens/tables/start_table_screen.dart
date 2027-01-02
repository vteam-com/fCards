import 'package:cards/gen/l10n/app_localizations.dart';
import 'package:cards/models/app/auth_service.dart';
import 'package:cards/models/app/constants_layout.dart';
import 'package:cards/models/app/identity_service.dart';
import 'package:cards/models/card/card_model.dart';
import 'package:cards/models/game/game_styles.dart';
import 'package:cards/models/game/golf_score_model.dart';
import 'package:cards/models/game/player_selection.dart';
import 'package:cards/models/game/score_sheet_setup.dart';
import 'package:cards/models/game/table_service.dart';
import 'package:cards/screens/tables/lobby_screen.dart';
import 'package:cards/screens/tables/who_is_playing_step.dart';
import 'package:cards/widgets/buttons/my_button_rectangle.dart';
import 'package:cards/widgets/buttons/my_button_round.dart';
import 'package:cards/widgets/helpers/screen.dart';
import 'package:cards/widgets/tables/game_type_option.dart';
import 'package:cards/widgets/tables/rename_table_dialog.dart';
import 'package:cards/widgets/text/app_text.dart';
import 'package:material_ui/material_ui.dart';

/// Starts a game: pick the game type, then
///
/// * virtual cards: reopen a table or start a new one, then gather in a lobby;
/// * physical cards: gather the players (by QR code or typed names); their
///   table for this game is found, or created when they have none, and the
///   score sheet opens.
class StartTableScreen extends StatefulWidget {
  /// Creates the start flow for [cards].
  const StartTableScreen({super.key, required this.cards});

  /// Physical (score sheet) or virtual (dealt by the app) cards.
  final CardMedium cards;

  @override
  State<StartTableScreen> createState() => _StartTableScreenState();
}

class _StartTableScreenState extends State<StartTableScreen> {
  bool _busy = false;
  GameStyles _gameType = GameStyles.frenchCards9;
  bool _hasSheetInProgress = false;
  String _newTableName = '';
  bool _onSecondStep = false;
  PlayerSelection _selection = const PlayerSelection(players: <String>[]);
  List<GameTable>? _tables;
  @override
  void initState() {
    super.initState();
    if (_isPhysical) {
      GolfScoreModel.load().then((GolfScoreModel sheet) {
        if (mounted) {
          setState(() => _hasSheetInProgress = sheet.canClose);
        }
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final AppLocalizations localizations = AppLocalizations.of(context);
    // The lists scroll to the bottom edge of the screen instead of being cut
    // off above it; their padding lets the last item clear the home
    // indicator.
    final EdgeInsets scrollPadding = Screen.withBottomInset(
      context,
      const EdgeInsets.only(bottom: ConstLayout.paddingM),
    );
    // Back on step 2 returns to step 1, from the app bar or the system.
    return PopScope(
      canPop: !_onSecondStep,
      onPopInvokedWithResult: (bool didPop, Object? _) {
        if (!didPop) {
          _backToGameType();
        }
      },
      child: Screen(
        isWaiting: _busy,
        title: _isPhysical
            ? localizations.startScoreSheet
            : localizations.startTable,
        onBack: _onSecondStep ? _backToGameType : null,
        child: Padding(
          padding: const EdgeInsets.fromLTRB(
            ConstLayout.paddingM,
            ConstLayout.paddingM,
            ConstLayout.paddingM,
            0,
          ),
          child: Column(
            spacing: ConstLayout.sizeM,
            children: [
              Expanded(
                child: _onSecondStep && _isPhysical
                    ? SingleChildScrollView(
                        padding: scrollPadding,
                        child: Center(
                          child: ConstrainedBox(
                            constraints: const BoxConstraints(
                              maxWidth: ConstLayout.mainMenuMaxWidth,
                            ),
                            child: WhoIsPlayingStep(
                              gameType: _gameType,
                              onChanged: (PlayerSelection selection) =>
                                  setState(() => _selection = selection),
                            ),
                          ),
                        ),
                      )
                    : Center(
                        child: SingleChildScrollView(
                          padding: scrollPadding,
                          child: ConstrainedBox(
                            constraints: const BoxConstraints(
                              maxWidth: ConstLayout.mainMenuMaxWidth,
                            ),
                            child: _onSecondStep
                                ? _buildTableStep(localizations)
                                : _buildGameTypeStep(localizations),
                          ),
                        ),
                      ),
              ),
              if (_onSecondStep && _isPhysical)
                Padding(
                  padding: scrollPadding,
                  child: _buildStartSheetButton(localizations),
                ),
            ],
          ),
        ),
      ),
    );
  }

  /// Returns from step 2 to the game type.
  void _backToGameType() => setState(() => _onSecondStep = false);

  /// Builds step 1: the game type.
  Widget _buildGameTypeStep(AppLocalizations localizations) {
    return Column(
      spacing: ConstLayout.sizeM,
      children: [
        TextHero(localizations.whatTypeOfGame, align: TextAlign.center),
        if (_hasSheetInProgress)
          MyButtonRectangle.menu(
            key: const Key('startTable.continueSheet'),
            icon: Icons.play_arrow,
            label: localizations.continueSheet,
            onTap: () => Navigator.pushReplacementNamed(context, '/score'),
          ),
        for (final GameStyles gameType in GameStyles.values)
          GameTypeOption(
            gameType: gameType,
            onTap: () => _pickGameType(gameType),
          ),
      ],
    );
  }

  /// Builds the score sheet's start button, dimmed until enough players.
  Widget _buildStartSheetButton(AppLocalizations localizations) {
    return ConstrainedBox(
      constraints: const BoxConstraints(maxWidth: ConstLayout.mainMenuMaxWidth),
      child: MyButtonRectangle.primary(
        key: const Key('startTable.startSheet'),
        width: double.infinity,
        height: ConstLayout.dialogButtonHeight,
        onTap: _playersReady ? _openSheet : null,
        child: TextLabel(localizations.startScoreSheet),
      ),
    );
  }

  /// Builds virtual-card step 2: a new table, or one of the player's tables
  /// of this game type.
  Widget _buildTableStep(AppLocalizations localizations) {
    final List<GameTable>? tables = _tables;
    return Column(
      spacing: ConstLayout.sizeM,
      children: [
        TextHero(localizations.chooseTableTitle, align: TextAlign.center),
        TextBody(localizations.chooseTableHint, align: TextAlign.center),
        Row(
          spacing: ConstLayout.sizeS,
          children: [
            Expanded(
              child: MyButtonRectangle.menu(
                key: const Key('startTable.newTable'),
                icon: Icons.add_circle_outline,
                label: localizations.newTable,
                subLabel: _newTableName.isEmpty
                    ? null
                    : GameTable.quoted(_newTableName),
                onTap: () => _open(null),
              ),
            ),
            MyButtonRound(
              key: const Key('startTable.renameNewTable'),
              onTap: _renameNewTable,
              child: const Icon(Icons.edit, size: ConstLayout.iconS),
            ),
          ],
        ),
        if (tables == null)
          const CircularProgressIndicator()
        else if (tables.isEmpty)
          TextBody(
            AuthService.isGuestVisit
                ? localizations.guestTablesNote
                : localizations.noTablesYet,
            align: TextAlign.center,
            color: TextColor.muted,
          )
        else
          for (final GameTable table in tables)
            MyButtonRectangle.menu(
              key: Key('startTable.table.${table.id}'),
              icon: Icons.table_restaurant,
              label: GameTable.quoted(table.name),
              subLabel: table.players.join(', '),
              onTap: () => _open(table),
            ),
      ],
    );
  }

  bool get _isPhysical => widget.cards == CardMedium.physical;

  /// Opens a lobby for [table], or for a new table when null.
  Future<void> _open(GameTable? table) async {
    setState(() => _busy = true);
    final GameLobby lobby = await TableService.openLobby(
      gameType: _gameType,
      cards: CardMedium.virtual,
      table: table,
      name: _newTableName,
    );
    if (!mounted) return;
    Navigator.pushReplacement(
      context,
      MaterialPageRoute<void>(
        settings: RouteSettings(name: '/lobby', arguments: lobby.id),
        builder: (BuildContext _) => LobbyScreen(lobbyId: lobby.id),
      ),
    );
  }

  /// Finds this group's table for the game (creating it when new), names the
  /// shared sheet after it, and opens the score sheet.
  Future<void> _openSheet() async {
    final PlayerSelection selection = _selection;
    setState(() => _busy = true);
    final GameLobby? opened = selection.lobby;
    final GameLobby? lobby = opened == null
        ? null
        : await TableService.getLobby(opened.id) ?? opened;
    final GameTable table = await TableService.resolveTable(
      gameType: _gameType,
      players: selection.players,
      proposedName: lobby?.name ?? '',
      guests: <String>[
        ...?lobby?.guests,
        // Names a guest typed are as much theirs as their own.
        if (await IdentityService.isGuest()) ...selection.typedPlayers,
      ],
    );
    if (lobby != null) {
      await TableService.attachLobby(lobby, table);
    }
    if (!mounted) return;
    Navigator.pushReplacementNamed(
      context,
      '/score',
      arguments: ScoreSheetSetup(
        gameType: _gameType,
        tableName: table.name,
        players: selection.players,
        sessionId: lobby?.id,
      ),
    );
  }

  /// Picks [gameType] and moves on to step 2.
  void _pickGameType(GameStyles gameType) {
    _gameType = gameType;
    if (_isPhysical) {
      _showPlayers();
    } else {
      _showTables();
    }
  }

  bool get _playersReady =>
      _selection.players.length >= CardModel.minPlayersToStartGame;

  /// Lets the player change the proposed name of the new table.
  Future<void> _renameNewTable() async {
    final String? name = await renameTableWithFeedback(
      context: context,
      currentName: _newTableName,
      rename: TableService.checkNewName,
    );
    if (name != null && mounted) {
      setState(() => _newTableName = GameTable.normalizeName(name));
    }
  }

  /// Moves to the physical-card players step.
  void _showPlayers() => setState(() {
    _onSecondStep = true;
    _selection = const PlayerSelection(players: <String>[]);
  });

  /// Moves to step 2 and loads a proposed name and the player's tables.
  Future<void> _showTables() async {
    setState(() {
      _onSecondStep = true;
      _tables = null;
    });
    final String name = await TableService.proposeName();
    final List<GameTable> tables = await TableService.tablesForPlayer(
      AuthService.currentUser?.uid ?? '',
      gameType: _gameType,
    );
    if (mounted) {
      setState(() {
        _newTableName = name;
        _tables = tables;
      });
    }
  }
}
