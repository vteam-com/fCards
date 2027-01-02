import 'dart:async';

import 'package:cards/gen/l10n/app_localizations.dart';
import 'package:cards/models/app/constants_layout.dart';
import 'package:cards/models/app/identity_service.dart';
import 'package:cards/models/game/backend_model.dart';
import 'package:cards/models/game/game_history.dart';
import 'package:cards/models/game/game_model.dart';
import 'package:cards/models/game/game_styles.dart';
import 'package:cards/models/game/leaderboard_service.dart';
import 'package:cards/models/game/table_service.dart';
import 'package:cards/models/table_game/flip7_game.dart';
import 'package:cards/models/table_game/thirty_one_game.dart';
import 'package:cards/models/version.dart';
import 'package:cards/screens/game/game_rules_sheet.dart';
import 'package:cards/screens/game/game_screen.dart';
import 'package:cards/screens/table_game/table_game_screen.dart';
import 'package:cards/screens/tables/players_section.dart';
import 'package:cards/widgets/buttons/my_button_rectangle.dart';
import 'package:cards/widgets/buttons/my_button_round.dart';
import 'package:cards/widgets/helpers/responsive_layout.dart';
import 'package:cards/widgets/helpers/screen.dart';
import 'package:cards/widgets/tables/invite_card.dart';
import 'package:cards/widgets/tables/rename_table_dialog.dart';
import 'package:cards/widgets/tables/table_summary.dart';
import 'package:cards/widgets/text/app_text.dart';
import 'package:material_ui/material_ui.dart';

/// Where a virtual-card group gathers before the game starts.
///
/// The app bar carries the table name (editable); below come the game and
/// whether this group already has a table, how others join (QR code, table
/// name, share link), and who has joined. *Start Game* stays pinned at the
/// bottom, so it is reachable on the smallest phone; it resolves this exact
/// group's table, creating it with the lobby's name for a new group.
class LobbyScreen extends StatefulWidget {
  /// Creates the lobby for [lobbyId].
  const LobbyScreen({super.key, required this.lobbyId});

  /// Id of the lobby and its live room.
  final String lobbyId;

  @override
  State<LobbyScreen> createState() => _LobbyScreenState();
}

class _LobbyScreenState extends State<LobbyScreen> {
  GameTable? _groupTable;
  bool _loading = true;
  GameLobby? _lobby;
  StreamSubscription<GameLobby?>? _lobbySubscription;
  String _me = '';
  Set<String> _players = <String>{};
  StreamSubscription<dynamic>? _playersSubscription;
  bool _starting = false;
  @override
  void initState() {
    super.initState();
    IdentityService.changes.addListener(_reseat);
    _join();
  }

  @override
  void dispose() {
    IdentityService.changes.removeListener(_reseat);
    _lobbySubscription?.cancel();
    _playersSubscription?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final AppLocalizations localizations = AppLocalizations.of(context);
    final GameLobby? lobby = _lobby;
    return Screen(
      isWaiting: _loading || _starting,
      title: lobby == null
          ? localizations.startTable
          : GameTable.quoted(_groupTable?.name ?? lobby.name),
      titleAction: lobby == null
          ? null
          : IconButton(
              key: const Key('lobby.rename'),
              tooltip: localizations.tableRename,
              onPressed: _rename,
              icon: const Icon(Icons.edit, size: ConstLayout.iconS),
            ),
      getLinkToShare: lobby == null ? null : () => lobby.inviteUrl,
      child: lobby == null
          ? Center(child: TextBody(localizations.tableNotFound))
          : _buildLobby(lobby, localizations),
    );
  }

  /// Adds players typed on this device.
  void _addPlayers(List<String> names) {
    setState(() => _players.addAll(names));
    setPlayersInRoom(widget.lobbyId, _players);
    _findGroupTable();
  }

  /// The game, whether this group has a table, and the rules button.
  Widget _buildGameRow(GameLobby lobby, AppLocalizations localizations) {
    return Row(
      spacing: ConstLayout.sizeM,
      children: [
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              TextSubtitle(
                gameTypeLabel(lobby.gameType, localizations),
                color: TextColor.accent,
              ),
              TextBody(
                _groupTable != null
                    ? localizations.tableForThisGroup
                    : localizations.newTableForThisGroup,
                color: TextColor.muted,
              ),
            ],
          ),
        ),
        MyButtonRound(
          key: const Key('lobby.rules'),
          onTap: () => showGameRulesSheet(context, lobby.gameType),
          child: const Icon(Icons.info_outline, size: ConstLayout.iconS),
        ),
      ],
    );
  }

  /// Scrolling content over the pinned start bar. In landscape the invite
  /// and the players sit side by side.
  Widget _buildLobby(GameLobby lobby, AppLocalizations localizations) {
    final bool sideBySide = ResponsiveLayout.of(context).prefersSideBySide;
    final Widget invite = InviteCard(
      inviteUrl: lobby.inviteUrl,
      hint: localizations.lobbyInviteHint,
      canShare: false,
    );
    final Widget players = PlayersSection(
      players: _players.toList(),
      me: _me,
      onAdd: _addPlayers,
      onRemove: _removePlayer,
    );
    return Column(
      children: [
        Expanded(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(ConstLayout.paddingL),
            child: Center(
              child: ConstrainedBox(
                constraints: BoxConstraints(
                  maxWidth: sideBySide
                      ? ConstLayout.mainMenuMaxWidth +
                            ConstLayout.sizeXL +
                            ConstLayout.mainMenuMaxWidth
                      : ConstLayout.mainMenuMaxWidth,
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  spacing: ConstLayout.sizeL,
                  children: [
                    _buildGameRow(lobby, localizations),
                    if (sideBySide)
                      Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        spacing: ConstLayout.sizeXL,
                        children: [
                          Expanded(child: invite),
                          Expanded(child: players),
                        ],
                      )
                    else ...[
                      invite,
                      players,
                    ],
                  ],
                ),
              ),
            ),
          ),
        ),
        _buildStartBar(localizations),
      ],
    );
  }

  /// Start Game, pinned above the home indicator and enabled once enough
  /// players have joined.
  Widget _buildStartBar(AppLocalizations localizations) {
    final bool ready = _players.length >= CardModel.minPlayersToStartGame;
    return Padding(
      padding: Screen.withBottomInset(
        context,
        const EdgeInsets.fromLTRB(
          ConstLayout.paddingL,
          ConstLayout.paddingS,
          ConstLayout.paddingL,
          ConstLayout.paddingM,
        ),
      ),
      child: ConstrainedBox(
        constraints: const BoxConstraints(
          maxWidth: ConstLayout.mainMenuMaxWidth,
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          spacing: ConstLayout.sizeS,
          children: [
            TextBody(
              ready
                  ? localizations.readyToPlayPlayersAtTable(_players.length)
                  : localizations.waitingForMorePlayers,
              align: TextAlign.center,
            ),
            MyButtonRectangle.primary(
              key: const Key('lobby.startGame'),
              width: double.infinity,
              height: ConstLayout.dialogButtonHeight,
              onTap: ready && !_starting ? _startGame : null,
              child: TextLabel(localizations.startGame),
            ),
          ],
        ),
      ),
    );
  }

  /// Looks up the table where exactly the current players play this game.
  Future<void> _findGroupTable() async {
    final GameLobby? lobby = _lobby;
    if (lobby == null) return;
    final Set<String> players = Set<String>.of(_players);
    final GameTable? table = await TableService.findTable(
      lobby.gameType,
      players,
    );
    if (mounted && players.length == _players.length) {
      setState(() => _groupTable = table);
    }
  }

  /// Loads the lobby, adds this player, and follows everyone who joins.
  Future<void> _join() async {
    final GameLobby? lobby = await TableService.getLobby(widget.lobbyId);
    final String me = await IdentityService.resolvePlayerName();
    if (!mounted) return;
    if (lobby == null) {
      setState(() => _loading = false);
      return;
    }
    final List<String> players = await getPlayersInRoom(widget.lobbyId);
    if (!mounted) return;
    setState(() {
      _lobby = lobby;
      _me = me;
      _players = <String>{...players, if (me.isNotEmpty) me};
      _loading = false;
    });
    setPlayersInRoom(widget.lobbyId, _players);
    _lobbySubscription = TableService.watchLobby(widget.lobbyId)
        .listen((GameLobby? updated) {
          if (updated != null && mounted) {
            setState(() => _lobby = updated);
          }
        });
    if (!isRunningOffLine) {
      _playersSubscription = onBackendInviteesUpdated(widget.lobbyId, (
        List<String> invitees,
      ) {
        if (mounted) {
          setState(() => _players = invitees.toSet());
          _findGroupTable();
        }
      });
    }
    await _findGroupTable();
  }

  /// Opens a game of Flip 7 or 31 at [table].
  void _openTableGame(GameLobby lobby, GameTable table) {
    final TableGame game = lobby.gameType == GameStyles.flip7
        ? Flip7Game(
            roomName: lobby.id,
            tableId: table.id,
            tableName: table.name,
            loginUserName: _me,
            names: _players.toList(),
          )
        : ThirtyOneGame(
            roomName: lobby.id,
            tableId: table.id,
            tableName: table.name,
            loginUserName: _me,
            names: _players.toList(),
          );
    Navigator.pushReplacement(
      context,
      MaterialPageRoute<void>(
        builder: (BuildContext _) => TableGameScreen(game: game),
      ),
    );
  }

  void _removePlayer(String name) {
    setState(() => _players.remove(name));
    setPlayersInRoom(widget.lobbyId, _players);
    _findGroupTable();
  }

  /// Renames the group's table when it exists, otherwise the proposed name.
  Future<void> _rename() async {
    final GameLobby? lobby = _lobby;
    if (lobby == null) return;
    final GameTable? table = _groupTable;
    await renameTableWithFeedback(
      context: context,
      currentName: table?.name ?? lobby.name,
      rename: (String name) => table != null
          ? TableService.renameTable(table.id, name)
          : TableService.renameLobby(lobby, name),
    );
    await _findGroupTable();
  }

  /// Puts this player's new name on their seat, after they signed in or
  /// changed it from the account screen.
  Future<void> _reseat() async {
    final String me = await IdentityService.resolvePlayerName();
    if (!mounted || _lobby == null || _starting || me.isEmpty || me == _me) {
      return;
    }
    setState(() {
      _players = _players
          .map((String player) => player == _me ? me : player)
          .toSet();
      _me = me;
    });
    setPlayersInRoom(widget.lobbyId, _players);
    await _findGroupTable();
  }

  /// Resolves the group's table and starts the virtual-card game.
  Future<void> _startGame() async {
    final GameLobby? lobby = _lobby;
    if (lobby == null) return;
    setState(() => _starting = true);
    final GameTable table = await TableService.resolveTable(
      gameType: lobby.gameType,
      players: _players,
      proposedName: lobby.name,
    );
    if (!lobby.gameType.isGridGame) {
      if (mounted) {
        _openTableGame(lobby, table);
      }
      return;
    }
    final List<GameHistory> history = await LeaderboardService.roomWinHistory(
      table.id,
    );
    final GameStyleConfig config = getGameStyleConfig(
      lobby.gameType,
      _players.length,
    );
    if (!mounted) return;
    final GameModel gameModel = GameModel(
      version: packageVersion,
      gameStyle: lobby.gameType,
      roomName: lobby.id,
      tableId: table.id,
      tableName: table.name,
      roomHistory: history,
      loginUserName: _me,
      names: _players.toList(),
      cardsToDeal: config.cardsToDeal,
      deck: DeckModel(numberOfDecks: config.decks, gameStyle: lobby.gameType),
      isNewGame: true,
    );
    Navigator.pushReplacement(
      context,
      MaterialPageRoute<void>(
        builder: (BuildContext _) => GameScreen(gameModel: gameModel),
      ),
    );
  }
}
