// ignore_for_file: require_trailing_commas, deprecated_member_use

import 'dart:async';

import 'package:cards/gen/l10n/app_localizations.dart';
import 'package:cards/models/app/app_theme.dart';
import 'package:cards/models/app/auth_service.dart';
import 'package:cards/models/app/constants_layout.dart';
import 'package:cards/models/app/identity_service.dart';
import 'package:cards/models/game/game_constants.dart';
import 'package:cards/models/game/game_result.dart';
import 'package:cards/models/game/golf_score_model.dart';
import 'package:cards/models/game/leaderboard_service.dart';
import 'package:cards/models/game/score_session.dart';
import 'package:cards/models/game/score_session_closure.dart';
import 'package:cards/models/game/score_session_participant.dart';
import 'package:cards/models/game/score_session_service.dart';
import 'package:cards/models/game/score_session_state.dart';
import 'package:cards/screens/game/card_scan_screen.dart';
import 'package:cards/screens/keepscore/close_game_sheet.dart';
import 'package:cards/widgets/buttons/my_button_rectangle.dart';
import 'package:cards/widgets/buttons/my_button_round.dart';
import 'package:cards/widgets/helpers/app_bottom_sheet.dart';
import 'package:cards/widgets/helpers/initials_dialog.dart';
import 'package:cards/widgets/helpers/input_keyboard.dart';
import 'package:cards/widgets/helpers/responsive_layout.dart';
import 'package:cards/widgets/helpers/screen.dart';
import 'package:cards/widgets/player/player_edit_tile.dart';
import 'package:cards/widgets/player/player_header.dart';
import 'package:cards/models/game/score_sheet_setup.dart';
import 'package:cards/models/game/table_service.dart';
import 'package:cards/widgets/tables/rename_table_dialog.dart';
import 'package:cards/widgets/tables/table_summary.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:qr_flutter/qr_flutter.dart';

enum _NewGameAction { saveResult, clearScores, startWithQr }

/// Score sheet for a physical-card game of 9 Cards or Skyjo.
class GolfScoreScreen extends StatefulWidget {
  /// Creates the score sheet screen.
  const GolfScoreScreen({super.key, this.sessionId, this.setup});

  /// Shared score sheet to join on open; falls back to the web invite link.
  final String? sessionId;

  /// Starts a fresh sheet; null resumes the saved one.
  final ScoreSheetSetup? setup;

  @override
  State<GolfScoreScreen> createState() => _GolfScoreScreenState();
}

class _GolfScoreScreenState extends State<GolfScoreScreen> {
  BuildContext? _cellContext;
  final FocusNode _keyboardFocusNode = FocusNode();
  final Set<LogicalKeyboardKey> _keysPressed = {};
  late Future<GolfScoreModel> _scoreModelFuture;
  final ScrollController _scrollController = ScrollController();
  Map<String, int>? _selectedCell;
  ScoreSession? _activeScoreSession;
  final List<ScoreSessionParticipant> _scoreSessionParticipants = [];
  final List<String> _scoreSessionPlayerIds = [];
  bool _editingPlayers = false;
  GolfScoreModel? _playerEditsDraft;
  List<String>? _playerEditsDraftIds;
  int? _newPlayerIndex;
  StreamSubscription<List<ScoreSessionParticipant>>?
  _scoreSessionParticipantsSubscription;
  StreamSubscription<ScoreSessionState>? _scoreSessionStateSubscription;
  StreamSubscription<ScoreSessionClosure?>? _scoreSessionClosureSubscription;

  /// Follows the shared sheet's lobby, whose table the host decides.
  StreamSubscription<GameLobby?>? _lobbySubscription;

  /// Closure already shown (or present when joining), so it is not re-shown.
  String? _announcedClosureId;
  bool _closureStreamPrimed = false;

  /// Table where exactly the sheet's players play its game, when one exists.
  GameTable? _groupTable;

  /// Table id [_groupTable] was looked up for.
  String? _groupTableLookupId;
  final double columnGap = ConstLayout.sizeS;
  final double columnWidth = ConstLayout.golfColumnWidth;
  @override
  void initState() {
    super.initState();
    _scoreModelFuture = GolfScoreModel.load().then((model) async {
      final ScoreSheetSetup? setup = widget.setup;
      if (setup != null) {
        await model.startNew(setup);
      }
      if (!mounted) {
        return model;
      }

      // Request focus after the model is loaded
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted) {
          _keyboardFocusNode.requestFocus();
        }
      });
      _joinScoreSessionFromLink(model);
      return model;
    });
  }

  @override
  void dispose() {
    _scoreSessionParticipantsSubscription?.cancel();
    _scoreSessionStateSubscription?.cancel();
    _scoreSessionClosureSubscription?.cancel();
    _lobbySubscription?.cancel();
    _keyboardFocusNode.dispose();
    _scrollController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final AppLocalizations localizations = AppLocalizations.of(context);
    return FutureBuilder<GolfScoreModel>(
      future: _scoreModelFuture,
      builder: (_, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting ||
            snapshot.hasError) {
          return _buildLoadingOrErrorContent(snapshot, localizations);
        }
        final GolfScoreModel scoreModel = _playerEditsDraft ?? snapshot.data!;
        final List<int> ranks = scoreModel.getPlayerRanks();
        return _buildScoreContent(
          scoreModel,
          ranks,
          localizations,
          snapshot.data!,
        );
      },
    );
  }

  /// Shows a confirmation dialog before deleting a round.
  Future<void> confirmDeleteRound(int i, GolfScoreModel model) async {
    final AppLocalizations localizations = AppLocalizations.of(context);
    final bool? confirmed = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text(localizations.deleteLastRow),
        content: Text(localizations.confirmDeleteRound(i + 1)),
        actions: [
          MyButtonRectangle.secondary(
            width: ConstLayout.dialogButtonWidth,
            height: ConstLayout.dialogButtonHeight,
            onTap: () => Navigator.of(ctx).pop(false),
            child: Text(localizations.cancel),
          ),
          MyButtonRectangle.danger(
            width: ConstLayout.dialogButtonWidth,
            height: ConstLayout.dialogButtonHeight,
            onTap: () => Navigator.of(ctx).pop(true),
            child: Text(localizations.confirm),
          ),
        ],
      ),
    );

    if (!mounted || confirmed != true) {
      return;
    }

    setState(() {
      model.removeRoundAt(i);
      _selectedCell = null;
    });
    final ScoreSession? session = _activeScoreSession;
    if (session != null) {
      unawaited(ScoreSessionService.removeRound(session.id, i));
    }
  }

  /// Offers a local clear or a QR-invited new score table.
  Future<void> confirmNewGame(GolfScoreModel model) async {
    final AppLocalizations localizations = AppLocalizations.of(context);
    final _NewGameAction? action = await showAppBottomSheet<_NewGameAction>(
      context: context,
      builder: (BuildContext sheetContext) => Padding(
        padding: const EdgeInsets.all(ConstLayout.paddingL),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          spacing: ConstLayout.sizeM,
          children: [
            Text(
              localizations.newGame,
              style: TextStyle(
                fontSize: ConstLayout.textL,
                fontWeight: FontWeight.bold,
              ),
              textAlign: TextAlign.center,
            ),
            Text(localizations.confirmNewGame, textAlign: TextAlign.center),
            if (model.playerNames.isNotEmpty)
              MyButtonRectangle.menu(
                label: localizations.saveResultAndNewGame,
                icon: Icons.emoji_events,
                onTap: () =>
                    Navigator.of(sheetContext).pop(_NewGameAction.saveResult),
              ),
            MyButtonRectangle.menu(
              label: localizations.clearScores,
              icon: Icons.clear,
              onTap: () =>
                  Navigator.of(sheetContext).pop(_NewGameAction.clearScores),
            ),
            MyButtonRectangle.menu(
              label: localizations.startNewGameWithQr,
              icon: Icons.qr_code,
              onTap: () =>
                  Navigator.of(sheetContext).pop(_NewGameAction.startWithQr),
            ),
          ],
        ),
      ),
    );

    if (!mounted || action == null) {
      return;
    }

    switch (action) {
      case _NewGameAction.saveResult:
        await _confirmAndCloseGame(model);
      case _NewGameAction.clearScores:
        _clearScores(model);
      case _NewGameAction.startWithQr:
        await _startNewGameWithQr(model);
    }
  }

  void _addPlayer(GolfScoreModel model) {
    final String playerName =
        '${GameConstants.playerNumberPrefix}${model.playerNames.length + 1}';
    final String playerId =
        '${manualPlayerIdPrefix}_${DateTime.now().microsecondsSinceEpoch}';
    setState(() {
      model.addPlayer(playerName);
      _newPlayerIndex = model.playerNames.length - 1;
      _playerEditsDraftIds?.add(playerId);
    });
  }

  void _movePlayer(GolfScoreModel model, int fromIndex, int toIndex) {
    if (fromIndex == toIndex) {
      return;
    }
    setState(() {
      model.movePlayer(fromIndex, toIndex);
      _newPlayerIndex = null;
      final List<String>? draftIds = _playerEditsDraftIds;
      if (draftIds != null && draftIds.length == model.playerNames.length) {
        draftIds.insert(toIndex, draftIds.removeAt(fromIndex));
      }
      _selectedCell = null;
    });
  }

  Future<void> _confirmRemovePlayer(
    GolfScoreModel model,
    int playerIndex,
  ) async {
    final AppLocalizations localizations = AppLocalizations.of(context);
    final bool? confirmed = await showDialog<bool>(
      context: context,
      builder: (BuildContext dialogContext) => AlertDialog(
        title: Text(localizations.removePlayer),
        content: Text(
          localizations.removePlayerConfirmation(
            model.playerNames[playerIndex],
          ),
        ),
        actions: [
          MyButtonRectangle.secondary(
            width: ConstLayout.dialogButtonWidth,
            height: ConstLayout.dialogButtonHeight,
            onTap: () => Navigator.of(dialogContext).pop(false),
            child: Text(localizations.cancel),
          ),
          MyButtonRectangle.danger(
            width: ConstLayout.dialogButtonWidth,
            height: ConstLayout.dialogButtonHeight,
            onTap: () => Navigator.of(dialogContext).pop(true),
            child: Text(localizations.remove),
          ),
        ],
      ),
    );
    if (!mounted || confirmed != true) {
      return;
    }
    setState(() {
      model.removePlayerAt(playerIndex);
      _playerEditsDraftIds?.removeAt(playerIndex);
      _newPlayerIndex = null;
    });
  }

  void _beginPlayerEditing(GolfScoreModel model) {
    setState(() {
      _playerEditsDraft = GolfScoreModel(
        playerNames: List<String>.from(model.playerNames),
        scores: model.scores
            .map((List<int> round) => List<int>.from(round))
            .toList(),
        persistChanges: false,
      );
      _playerEditsDraftIds = List<String>.from(_scoreSessionPlayerIds);
      for (
        int index = _playerEditsDraftIds!.length;
        index < model.playerNames.length;
        index++
      ) {
        _playerEditsDraftIds!.add(
          '${manualPlayerIdPrefix}_${DateTime.now().microsecondsSinceEpoch}_$index',
        );
      }
      _editingPlayers = true;
      _selectedCell = null;
    });
  }

  void _cancelPlayerEditing() {
    setState(() {
      _playerEditsDraft = null;
      _playerEditsDraftIds = null;
      _newPlayerIndex = null;
      _editingPlayers = false;
      _selectedCell = null;
    });
  }

  void _applyPlayerEditing(GolfScoreModel model) {
    final GolfScoreModel? draft = _playerEditsDraft;
    if (draft == null) {
      return;
    }
    model.replacePlayersAndScores(
      names: draft.playerNames,
      updatedScores: draft.scores,
    );
    final ScoreSession? session = _activeScoreSession;
    final List<String> draftIds = _playerEditsDraftIds ?? [];
    if (session != null && draftIds.length == draft.playerNames.length) {
      _scoreSessionPlayerIds
        ..clear()
        ..addAll(draftIds);
      unawaited(
        ScoreSessionService.replacePlayersAndScores(
          session.id,
          playerIds: draftIds,
          playerNames: draft.playerNames,
          scores: draft.scores,
        ),
      );
    }
    setState(() {
      _playerEditsDraft = null;
      _playerEditsDraftIds = null;
      _newPlayerIndex = null;
      _editingPlayers = false;
      _selectedCell = null;
    });
  }

  /// Builds controls for adding/removing rounds and current round count.
  Widget _buildAddOrRemoveRow(
    final BuildContext context,
    final GolfScoreModel scoreModel,
    final ColorScheme _ /* colorScheme*/,
  ) {
    final AppLocalizations localizations = AppLocalizations.of(context);
    return IntrinsicWidth(
      child: Container(
        margin: EdgeInsets.all(ConstLayout.sizeS),
        decoration: BoxDecoration(
          color: AppTheme.panelInputZone,
          borderRadius: const BorderRadius.all(
            Radius.circular(ConstLayout.radiusXL),
          ),
        ),
        padding: EdgeInsets.all(ConstLayout.paddingS),
        /* was 10, using 8 for consistency? Or should add 10? Using sizeS for now if close enough or add 10 */
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          spacing: ConstLayout.sizeS,
          children: [
            MyButtonRound(
              onTap: () {
                setState(() {
                  scoreModel.addRound();
                  // Ready to type the new round's first score.
                  _selectedCell = scoreModel.playerNames.isEmpty
                      ? null
                      : {'row': scoreModel.scores.length - 1, 'col': 0};
                });
                final ScoreSession? session = _activeScoreSession;
                if (session != null) {
                  unawaited(ScoreSessionService.addRound(session.id));
                }
                WidgetsBinding.instance.addPostFrameCallback((_) {
                  _scrollController.animateTo(
                    _scrollController.position.maxScrollExtent,
                    duration: Duration(
                      milliseconds: ConstLayout.animationDuration300,
                    ),
                    curve: Curves.easeInOut,
                  );
                });
              },
              child: Icon(Icons.add),
            ),

            Text(
              localizations.rounds(scoreModel.scores.length),
              style: TextStyle(fontSize: ConstLayout.textS),
            ),

            MyButtonRound(
              onTap: () {
                final lastRoundScores = scoreModel.scores.last;
                final allScoresAreZero = lastRoundScores.every(
                  (score) => score == 0,
                );
                if (allScoresAreZero) {
                  setState(() {
                    scoreModel.removeRoundAt(scoreModel.scores.length - 1);
                    _selectedCell = null;
                  });
                  final ScoreSession? session = _activeScoreSession;
                  if (session != null) {
                    unawaited(
                      ScoreSessionService.removeRound(
                        session.id,
                        scoreModel.scores.length,
                      ),
                    );
                  }
                } else {
                  confirmDeleteRound(scoreModel.scores.length - 1, scoreModel);
                }
              },
              child: Icon(Icons.remove),
            ),
          ],
        ),
      ),
    );
  }

  /// Builds the inline keypad, with the camera scanner as its last key, for
  /// editing the selected score.
  Widget _buildKeyboardAndCameraSection(GolfScoreModel scoreModel) {
    return InputKeyboard(
      onKeyPressed: (key) => _handleKeyPress(key, scoreModel),
      footer: MyButtonRound(
        key: const Key('scoreKeeper.cameraScan'),
        onTap: () => _openCameraScanner(scoreModel),
        size: ConstLayout.iconL,
        child: const Icon(Icons.camera_alt),
      ),
    );
  }

  /// Builds the loading state or an error message when score data cannot be read.
  Widget _buildLoadingOrErrorContent(
    AsyncSnapshot<GolfScoreModel> snapshot,
    AppLocalizations l10n,
  ) {
    final bool isWaiting = snapshot.connectionState == ConnectionState.waiting;

    return Screen(
      title: l10n.startScoreSheet,
      isWaiting: isWaiting,
      child: Center(
        child: isWaiting
            ? CircularProgressIndicator()
            : Text(l10n.errorLoadingScores(snapshot.error.toString())),
      ),
    );
  }

  /// Builds the player header row with rank, score, and player actions.
  Widget _buildPlayersHeader(
    final GolfScoreModel scoreModel,
    final List<int> ranks,
  ) {
    if (_editingPlayers) {
      return _buildEditablePlayersHeader(scoreModel);
    }

    return Padding(
      padding: const EdgeInsets.only(top: ConstLayout.paddingM),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.center,
        spacing: columnGap,
        children: [
          for (int i = 0; i < scoreModel.playerNames.length; i++)
            SizedBox(
              width: columnWidth,
              child: _playerHeader(scoreModel, ranks, i),
            ),
        ],
      ),
    );
  }

  Widget _buildEditablePlayersHeader(GolfScoreModel scoreModel) {
    final AppLocalizations localizations = AppLocalizations.of(context);
    return LayoutBuilder(
      builder: (BuildContext _, BoxConstraints constraints) {
        final int playerCount = scoreModel.playerNames.length;
        final double availablePlayerWidth = playerCount == 0
            ? PlayerEditTile.maxWidth
            : (constraints.maxWidth -
                      ConstLayout.paddingM -
                      ConstLayout.paddingM -
                      columnGap * playerCount) /
                  playerCount;
        final double tileWidth = availablePlayerWidth
            .clamp(PlayerEditTile.minWidth, PlayerEditTile.maxWidth)
            .toDouble();
        final double rowWidth = playerCount == 0
            ? constraints.maxWidth
            : (tileWidth * playerCount +
                      columnGap * playerCount +
                      ConstLayout.paddingM +
                      ConstLayout.paddingM)
                  .clamp(0.0, constraints.maxWidth)
                  .toDouble();

        return Align(
          alignment: Alignment.topCenter,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            spacing: ConstLayout.paddingM,
            children: [
              SizedBox(
                width: rowWidth,
                height: PlayerEditTile.tileHeight,
                child: ReorderableListView.builder(
                  scrollDirection: Axis.horizontal,
                  buildDefaultDragHandles: false,
                  padding: const EdgeInsets.symmetric(
                    horizontal: ConstLayout.paddingM,
                  ),
                  itemCount: playerCount,
                  itemExtent: tileWidth + columnGap,
                  onReorder: (int oldIndex, int newIndex) {
                    final int targetIndex = newIndex > oldIndex
                        ? newIndex - 1
                        : newIndex;
                    _movePlayer(scoreModel, oldIndex, targetIndex);
                  },
                  itemBuilder: (BuildContext _, int index) {
                    final List<String> ids = _playerEditsDraftIds ?? [];
                    final String itemId = ids[index];
                    return ReorderableDelayedDragStartListener(
                      key: ValueKey<String>('scoreKeeper.editPlayer.$itemId'),
                      index: index,
                      child: Padding(
                        padding: EdgeInsets.only(right: columnGap),
                        child: _buildPlayerEditTile(
                          scoreModel,
                          index,
                          localizations,
                          tileWidth,
                        ),
                      ),
                    );
                  },
                ),
              ),
              Row(
                mainAxisSize: MainAxisSize.min,
                spacing: columnGap,
                children: [
                  _buildAddPlayerTile(
                    key: const Key('scoreKeeper.addPlayer'),
                    tooltip: localizations.addAnotherPlayer,
                    icon: Icons.add,
                    width: tileWidth,
                    onPressed: () => _addPlayer(scoreModel),
                  ),
                  _buildAddPlayerTile(
                    key: const Key('scoreKeeper.invitePlayerWithQr'),
                    tooltip: localizations.invitePlayerWithQr,
                    icon: Icons.qr_code,
                    width: tileWidth,
                    onPressed: () => _invitePlayerWithQr(scoreModel),
                  ),
                ],
              ),
            ],
          ),
        );
      },
    );
  }

  /// Builds a dashed placeholder tile used for the add-player actions.
  Widget _buildAddPlayerTile({
    required Key key,
    required String tooltip,
    required IconData icon,
    required double width,
    required VoidCallback onPressed,
  }) {
    return SizedBox(
      width: width,
      height: PlayerEditTile.tileHeight,
      child: CustomPaint(
        painter: _DashedBorderPainter(
          color: Theme.of(context).colorScheme.outline,
        ),
        child: IconButton(
          key: key,
          tooltip: tooltip,
          icon: Icon(icon),
          onPressed: onPressed,
        ),
      ),
    );
  }

  /// Shows the table QR code so players can join the draft being edited.
  ///
  /// Creates a shared table seeded with the draft players when none is active.
  Future<void> _invitePlayerWithQr(GolfScoreModel draft) async {
    ScoreSession? session = _activeScoreSession;
    if (session == null) {
      final GolfScoreModel storedModel = await _scoreModelFuture;
      final String? identity = await IdentityService.resolveIdentityName();
      final List<String> draftIds = _playerEditsDraftIds ?? [];
      final GameLobby lobby = await TableService.openLobby(
        gameType: storedModel.gameType,
        cards: CardMedium.physical,
        table: _groupTable,
        name: storedModel.tableName,
      );
      session = await ScoreSessionService.createSession(
        identity ?? '',
        lobby: lobby,
        initialState: draftIds.length == draft.playerNames.length
            ? ScoreSessionState(
                playerIds: List<String>.from(draftIds),
                playerNames: List<String>.from(draft.playerNames),
                scores: draft.scores
                    .map((List<int> round) => List<int>.from(round))
                    .toList(),
              )
            : null,
      );
      if (!mounted || session == null) {
        return;
      }
      _watchScoreSession(session, storedModel);
    }
    await _showScoreSessionQrCode(session);
  }

  /// Appends players who joined the shared table while the draft is open.
  void _mergeJoinedPlayersIntoDraft(
    ScoreSessionState state,
    List<String> previousPlayerIds,
  ) {
    final GolfScoreModel? draft = _playerEditsDraft;
    final List<String>? draftIds = _playerEditsDraftIds;
    if (draft == null || draftIds == null) {
      return;
    }
    for (int index = 0; index < state.playerIds.length; index++) {
      final String playerId = state.playerIds[index];
      if (previousPlayerIds.contains(playerId) || draftIds.contains(playerId)) {
        continue;
      }
      draft.addPlayer(state.playerNames[index]);
      draftIds.add(playerId);
    }
  }

  Future<void> _editPlayerInitials(
    GolfScoreModel model,
    int playerIndex,
  ) async {
    final String? initials = await showAppBottomSheet<String>(
      context: context,
      builder: (_) =>
          InitialsDialog(initialValue: model.playerNames[playerIndex]),
    );
    if (!mounted || initials == null) {
      return;
    }
    setState(() => model.renamePlayer(playerIndex, initials));
    final ScoreSession? session = _activeScoreSession;
    if (!_editingPlayers &&
        session != null &&
        playerIndex < _scoreSessionPlayerIds.length) {
      unawaited(
        ScoreSessionService.renamePlayer(
          session.id,
          _scoreSessionPlayerIds[playerIndex],
          initials,
        ),
      );
    }
  }

  Widget _buildPlayerEditTile(
    GolfScoreModel scoreModel,
    int index,
    AppLocalizations localizations,
    double tileWidth,
  ) {
    final ScoreSessionParticipant? participant = _participantAt(index);
    return PlayerEditTile(
      initials: _playerInitials(scoreModel.playerNames[index], participant),
      width: tileWidth,
      avatarUrl: participant?.avatarUrl,
      email: participant?.email,
      editLabel: localizations.editInitials,
      removeTooltip: localizations.remove,
      onEditInitials: () => _editPlayerInitials(scoreModel, index),
      onRemove: () => _confirmRemovePlayer(scoreModel, index),
    );
  }

  String _playerInitials(
    String playerName,
    ScoreSessionParticipant? participant,
  ) {
    final String storedName = playerName.trim();
    if (storedName.length <= PlayerHeaderConstants.playerAcronymLength) {
      return storedName.toUpperCase();
    }
    final String fullName = participant?.fullName.trim() ?? '';
    final String name = fullName.isEmpty ? storedName : fullName;
    final List<String> parts = name
        .split(RegExp(r'\s+'))
        .where((String part) => part.isNotEmpty)
        .toList();
    if (parts.length > 1) {
      return parts
          .take(PlayerHeaderConstants.playerAcronymLength)
          .map((String part) => part.characters.first)
          .join()
          .toUpperCase();
    }
    return name.characters
        .take(PlayerHeaderConstants.playerAcronymLength)
        .toString()
        .toUpperCase();
  }

  Widget _playerHeader(
    GolfScoreModel scoreModel,
    List<int> ranks,
    int i, {
    bool? editOnCreate,
  }) {
    return PlayerHeader(
      key: ValueKey('scoreKeeper.player.$i'),
      playerName: scoreModel.playerNames[i],
      playerIndex: i,
      rank: ranks[i],
      numberOfPlayers: scoreModel.playerNames.length,
      totalScore: scoreModel.getPlayerTotalScore(i),
      editingEnabled: _editingPlayers,
      editOnCreate: editOnCreate ?? _newPlayerIndex == i,
      onNameChanged: (newName) {
        setState(() {
          scoreModel.renamePlayer(i, newName);
        });
      },
      onPlayerRemoved: () {
        setState(() {
          scoreModel.removePlayerAt(i);
          _playerEditsDraftIds?.removeAt(i);
          _newPlayerIndex = null;
          _selectedCell = null;
        });
      },
      onPlayerAdded: () => _addPlayer(scoreModel),
      onLongPress: () => _editPlayerInitials(scoreModel, i),
      participantFirebaseId: _participantAt(i)?.firebaseId,
      participantAvatarUrl: _participantAt(i)?.avatarUrl,
      participantEmail: _participantAt(i)?.email,
      participantOAuthType: _participantAt(i)?.oAuthType,
      participantTitle: _participantAt(i)?.title,
    );
  }

  /// Builds the round-by-round score grid with selectable score cells.
  Widget _buildRounds(
    final BuildContext _,
    final dynamic scoreModel,
    final dynamic ranks,
    final ColorScheme colorScheme,
  ) {
    List<Widget> widgets = [
      for (int i = 0; i < scoreModel.scores.length; i++)
        Row(
          mainAxisAlignment: MainAxisAlignment.center,
          spacing: columnGap,
          children: [
            for (int j = 0; j < scoreModel.playerNames.length; j++)
              GestureDetector(
                onTap: () {
                  setState(() {
                    if (_selectedCell != null &&
                        _selectedCell!['row'] == i &&
                        _selectedCell!['col'] == j) {
                      _selectedCell = null;
                    } else {
                      _selectedCell = {'row': i, 'col': j};
                    }
                  });
                  if (_selectedCell != null &&
                      _selectedCell!['row'] == i &&
                      _selectedCell!['col'] == j) {
                    WidgetsBinding.instance.addPostFrameCallback((_) {
                      final context = _cellContext;
                      if (context != null) {
                        _scrollController.position.ensureVisible(
                          context.findRenderObject() as RenderObject,
                          alignment: ConstLayout.scrollAlignmentCenter,
                          duration: Duration(
                            milliseconds: ConstLayout.animationDuration300,
                          ),
                          curve: Curves.easeInOut,
                        );
                      }
                    });
                  }
                },
                child: Builder(
                  builder: (BuildContext context) {
                    final bool isSelectedCell =
                        _selectedCell != null &&
                        _selectedCell!['row'] == i &&
                        _selectedCell!['col'] == j;
                    if (isSelectedCell) {
                      _cellContext = context;
                    }

                    return Container(
                      width: columnWidth,
                      height: ConstLayout.height40,
                      margin: EdgeInsets.only(top: columnGap),
                      decoration: BoxDecoration(
                        color: AppTheme.panelInputZone,
                        border: Border.all(
                          color: isSelectedCell
                              ? Colors.yellow
                              : Colors.transparent,
                          width: ConstLayout.strokeS,
                        ),
                        borderRadius: const BorderRadius.all(
                          Radius.circular(ConstLayout.radiusS),
                        ),
                      ),
                      child: Center(
                        child: Text(
                          scoreModel.scores[i][j] == 0
                              ? '0'
                              : scoreModel.scores[i][j].toString(),
                          style: TextStyle(
                            fontWeight: FontWeight.bold,
                            fontSize: ConstLayout.textM,
                            color: _getScoreColor(
                              colorScheme,
                              ranks[j],
                              scoreModel.playerNames.length,
                            ),
                          ),
                        ),
                      ),
                    );
                  },
                ),
              ),
          ],
        ),
    ];

    return Column(
      mainAxisAlignment: MainAxisAlignment.start,
      mainAxisSize: MainAxisSize.min,
      spacing: ConstLayout.strokeXS,
      children: widgets,
    );
  }

  /// Builds the complete scorekeeper layout once model data is available.
  Widget _buildScoreContent(
    GolfScoreModel scoreModel,
    List<int> ranks,
    AppLocalizations l10n,
    GolfScoreModel storedModel,
  ) {
    final colorScheme = Theme.of(context).colorScheme;
    _followGroupTable(storedModel);
    final Widget? keypadPane = _editingPlayers
        ? null
        : _buildKeypadPane(scoreModel);
    return Screen(
      title: l10n.scoreSheetTitle(gameTypeLabel(storedModel.gameType, l10n)),
      isWaiting: false,
      spanFold: true,
      onRefresh: _editingPlayers ? null : () => confirmNewGame(storedModel),
      toolbarActions: _editingPlayers
          ? const []
          : [
              IconButton(
                key: const Key('scoreKeeper.editPlayers'),
                tooltip: l10n.editPlayers,
                icon: const Icon(Icons.edit),
                onPressed: () => _beginPlayerEditing(scoreModel),
              ),
            ],
      child: RawKeyboardListener(
        focusNode: _keyboardFocusNode,
        onKey: _handleKeyEvent,
        autofocus: true,
        child: GestureDetector(
          behavior: HitTestBehavior.translucent,
          onTap: () {
            setState(() {
              _selectedCell = null;
            });
          },
          // The keypad gets its own pane beside the sheet in landscape, and
          // across the fold of a folded foldable; otherwise it shows inline
          // under the rounds.
          child: FoldAwarePanes(
            primary: _buildSheet(
              scoreModel,
              ranks,
              l10n,
              storedModel,
              colorScheme,
              inlineKeypad: false,
            ),
            secondary: keypadPane,
            flat:
                keypadPane != null &&
                    ResponsiveLayout.of(context).prefersSideBySide
                ? Row(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      Expanded(
                        child: _buildSheet(
                          scoreModel,
                          ranks,
                          l10n,
                          storedModel,
                          colorScheme,
                          inlineKeypad: false,
                        ),
                      ),
                      keypadPane,
                    ],
                  )
                : _buildSheet(
                    scoreModel,
                    ranks,
                    l10n,
                    storedModel,
                    colorScheme,
                    inlineKeypad: true,
                  ),
          ),
        ),
      ),
    );
  }

  /// Builds the keypad pane shown beside or across the fold from the sheet.
  ///
  /// The pane keeps its width while no cell is selected so the sheet does not
  /// rescale each time the keypad comes and goes.
  Widget _buildKeypadPane(GolfScoreModel scoreModel) {
    return SizedBox(
      width: ConstLayout.keypadPaneWidth,
      child: _selectedCell == null
          ? null
          : Center(
              child: FittedBox(
                fit: BoxFit.scaleDown,
                child: _buildKeyboardAndCameraSection(scoreModel),
              ),
            ),
    );
  }

  /// Builds the table header, players and rounds, with the keypad under the
  /// rounds when [inlineKeypad] is true.
  Widget _buildSheet(
    GolfScoreModel scoreModel,
    List<int> ranks,
    AppLocalizations l10n,
    GolfScoreModel storedModel,
    ColorScheme colorScheme, {
    required bool inlineKeypad,
  }) {
    return Center(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          _buildTableHeader(storedModel, l10n, colorScheme),
          if (_editingPlayers)
            _buildPlayersHeader(scoreModel, ranks)
          else
            FittedBox(child: _buildPlayersHeader(scoreModel, ranks)),
          Expanded(
            child: _editingPlayers
                ? const SizedBox.expand()
                : SingleChildScrollView(
                    controller: _scrollController,
                    child: FittedBox(
                      child: Column(
                        children: [
                          _buildRounds(context, scoreModel, ranks, colorScheme),
                          if (inlineKeypad && _selectedCell != null)
                            _buildKeyboardAndCameraSection(scoreModel),
                          _buildAddOrRemoveRow(
                            context,
                            scoreModel,
                            colorScheme,
                          ),
                        ],
                      ),
                    ),
                  ),
          ),
          if (_editingPlayers)
            Padding(
              padding: const EdgeInsets.only(bottom: ConstLayout.paddingL),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.center,
                spacing: ConstLayout.sizeM,
                children: [
                  MyButtonRectangle.secondary(
                    width: ConstLayout.dialogButtonWidth,
                    height: ConstLayout.dialogButtonHeight,
                    onTap: _cancelPlayerEditing,
                    child: Text(l10n.cancel),
                  ),
                  MyButtonRectangle.primary(
                    width: ConstLayout.dialogButtonWidth,
                    height: ConstLayout.dialogButtonHeight,
                    onTap: () => _applyPlayerEditing(storedModel),
                    child: Text(l10n.apply),
                  ),
                ],
              ),
            ),
        ],
      ),
    );
  }

  /// Confirms the closed game's single winner, saves it to the leaderboards,
  /// tells everyone at the table, then starts a new game.
  ///
  /// The result goes to the table where exactly these players play this game;
  /// a new group gets a new table named after the sheet. Shared sheets credit
  /// every joined account.
  Future<void> _confirmAndCloseGame(GolfScoreModel model) async {
    final AppLocalizations localizations = AppLocalizations.of(context);
    if (!model.canClose) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(localizations.closeGameNeedsScores)),
      );
      return;
    }
    final List<String> names = List<String>.from(model.playerNames);
    final List<int> totals = List<int>.generate(
      names.length,
      model.getPlayerTotalScore,
    );
    final int? winnerIndex = await showCloseGameSheet(
      context: context,
      names: names,
      totals: totals,
      leaders: model.leaderIndexes(),
    );
    if (!mounted || winnerIndex == null) {
      return;
    }

    final ScoreSession? session = _activeScoreSession;
    final GameTable table = await TableService.resolveTable(
      gameType: model.gameType,
      players: names,
      proposedName: model.tableName,
    );
    if (!mounted) {
      return;
    }
    final DateTime endedAt = DateTime.now();
    final String gameId = '${table.id}_${endedAt.millisecondsSinceEpoch}';
    final List<String> userIds = session == null
        ? const <String>[]
        : List<String>.generate(names.length, (int index) {
            final String playerId = index < _scoreSessionPlayerIds.length
                ? _scoreSessionPlayerIds[index]
                : '';
            return playerId.startsWith(manualPlayerIdPrefix) ? '' : playerId;
          });
    unawaited(
      LeaderboardService.recordResult(
        GameResult.fromScores(
          id: gameId,
          tableKey: table.id,
          tableName: table.name,
          style: model.gameType,
          cards: CardMedium.physical,
          endedAt: endedAt,
          names: names,
          scores: totals,
          userIds: userIds,
          winnerIndex: winnerIndex,
        ),
        avatarUrls: <String, String>{
          for (final ScoreSessionParticipant participant
              in _scoreSessionParticipants)
            if (participant.avatarUrl.isNotEmpty)
              participant.firebaseId: participant.avatarUrl,
        },
        recorderUid: AuthService.currentUser?.uid,
      ),
    );
    setState(() {
      _groupTable = table;
      _groupTableLookupId = table.id;
    });
    model.setTableName(table.name);
    if (session != null) {
      _announcedClosureId = gameId;
      unawaited(
        TableService.getLobby(session.id).then((GameLobby? lobby) async {
          if (lobby != null) {
            await TableService.attachLobby(lobby, table);
          }
        }),
      );
      unawaited(
        ScoreSessionService.publishClosure(
          session.id,
          ScoreSessionClosure(
            gameId: gameId,
            winnerName: names[winnerIndex],
            endedAt: endedAt,
          ),
        ),
      );
    }
    _clearScores(model);
    showGameClosedDialog(context, names[winnerIndex]);
  }

  /// Table name with a rename button; on a shared sheet, tapping the name
  /// shows the QR invitation again.
  Widget _buildTableHeader(
    GolfScoreModel model,
    AppLocalizations l10n,
    ColorScheme colorScheme,
  ) {
    final ScoreSession? session = _activeScoreSession;
    final String name = _groupTable?.name ?? model.tableName;
    return Padding(
      padding: const EdgeInsets.only(top: ConstLayout.paddingM),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        spacing: ConstLayout.sizeS,
        children: [
          Flexible(
            child: InkWell(
              onTap: session == null
                  ? null
                  : () => _showScoreSessionQrCode(session),
              child: Padding(
                padding: const EdgeInsets.all(ConstLayout.paddingS),
                child: Text(
                  name.isEmpty ? l10n.newTable : l10n.tableLabel(name),
                  key: const Key('scoreKeeper.tableName'),
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    fontSize: ConstLayout.textS,
                    fontWeight: FontWeight.bold,
                    color: colorScheme.tertiary,
                  ),
                ),
              ),
            ),
          ),
          if (!_editingPlayers)
            IconButton(
              key: const Key('scoreKeeper.renameTable'),
              tooltip: l10n.tableRename,
              icon: const Icon(Icons.edit, size: ConstLayout.iconXS),
              onPressed: () => _renameTable(model),
            ),
        ],
      ),
    );
  }

  /// Looks up the table for the sheet's current players when they change.
  ///
  /// A shared sheet follows its lobby instead (see [_followLobby]): players
  /// join one by one, so matching them early would pick the table of whoever
  /// joined first rather than of the whole group the host gathers.
  void _followGroupTable(GolfScoreModel model) {
    if (_activeScoreSession != null) {
      return;
    }
    final String id = GameTable.idFor(model.gameType, model.playerNames);
    if (id == _groupTableLookupId) {
      return;
    }
    _groupTableLookupId = id;
    TableService.findTable(model.gameType, model.playerNames).then((
      GameTable? table,
    ) {
      if (mounted && _groupTableLookupId == id) {
        setState(() => _groupTable = table);
      }
    });
  }

  /// Renames the players' table when it exists, otherwise the sheet's
  /// proposed name (and its shared lobby).
  Future<void> _renameTable(GolfScoreModel model) async {
    final GameTable? table = _groupTable;
    final ScoreSession? session = _activeScoreSession;
    final String? name = await renameTableWithFeedback(
      context: context,
      currentName: table?.name ?? model.tableName,
      rename: (String name) async {
        if (table != null) {
          return TableService.renameTable(table.id, name);
        }
        final GameLobby? lobby = session == null
            ? null
            : await TableService.getLobby(session.id);
        return lobby != null
            ? TableService.renameLobby(lobby, name)
            : TableService.checkNewName(name);
      },
    );
    if (name == null || !mounted) {
      return;
    }
    setState(() {
      model.setTableName(name);
      _groupTableLookupId = null;
    });
  }

  void _clearScores(GolfScoreModel model) {
    setState(() {
      model.clearScores();
      _selectedCell = null;
    });
    final ScoreSession? session = _activeScoreSession;
    if (session != null) {
      unawaited(ScoreSessionService.clearScores(session.id));
    }
  }

  Future<void> _joinScoreSessionFromLink(GolfScoreModel model) async {
    final String? sessionId =
        widget.sessionId ??
        widget.setup?.sessionId ??
        ScoreSessionService.sessionIdFromUri(Uri.base);
    if (sessionId == null || sessionId.isEmpty) {
      return;
    }
    final ScoreSession? session = await ScoreSessionService.getSession(
      sessionId,
    );
    if (session == null) {
      return;
    }
    final GameLobby? lobby = await TableService.getLobby(sessionId);
    if (lobby != null) {
      model
        ..gameType = lobby.gameType
        ..setTableName(lobby.name);
    }
    final String? identity = await IdentityService.resolveIdentityName();
    await ScoreSessionService.joinSession(sessionId, identity ?? '');
    if (mounted) {
      _watchScoreSession(session, model);
    }
  }

  Future<void> _startNewGameWithQr(GolfScoreModel model) async {
    final String? identity = await IdentityService.resolveIdentityName();
    final GameLobby lobby = await TableService.openLobby(
      gameType: model.gameType,
      cards: CardMedium.physical,
      table: _groupTable,
      name: model.tableName,
    );
    final ScoreSession? session = await ScoreSessionService.createSession(
      identity ?? '',
      lobby: lobby,
    );
    if (!mounted || session == null) {
      return;
    }

    _watchScoreSession(session, model);
    await WidgetsBinding.instance.endOfFrame;
    if (!mounted) {
      return;
    }

    await _showScoreSessionQrCode(session);
  }

  /// Displays an existing score-session invitation for additional players.
  Future<void> _showScoreSessionQrCode(ScoreSession session) async {
    await showDialog<void>(
      context: context,
      builder: (BuildContext dialogContext) {
        final AppLocalizations localizations = AppLocalizations.of(
          dialogContext,
        );
        return Dialog(
          child: ConstrainedBox(
            constraints: const BoxConstraints(
              maxWidth: ConstLayout.mainMenuMaxWidth,
            ),
            child: Padding(
              padding: const EdgeInsets.all(ConstLayout.paddingL),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    localizations.tableLabel(session.tableName),
                    style: TextStyle(
                      fontSize: ConstLayout.textM,
                      fontWeight: FontWeight.bold,
                    ),
                    textAlign: TextAlign.center,
                  ),
                  const SizedBox(height: ConstLayout.sizeM),
                  QrImageView(
                    data: session.inviteUrl,
                    size: ConstLayout.scoreQrCodeSize,
                    backgroundColor: Colors.white,
                  ),
                  const SizedBox(height: ConstLayout.sizeM),
                  Text(localizations.scanQrToJoin, textAlign: TextAlign.center),
                  const SizedBox(height: ConstLayout.sizeM),
                  MyButtonRectangle.secondary(
                    width: ConstLayout.dialogButtonWidth,
                    height: ConstLayout.dialogButtonHeight,
                    onTap: () => Navigator.of(dialogContext).pop(),
                    child: Text(localizations.done),
                  ),
                ],
              ),
            ),
          ),
        );
      },
    );
  }

  /// Shows the table the host attached to the shared sheet's lobby, or the
  /// lobby's proposed name while the host is still gathering players.
  void _followLobby(ScoreSession session, GolfScoreModel model) {
    _lobbySubscription?.cancel();
    _lobbySubscription = TableService.watchLobby(session.id).listen((
      GameLobby? lobby,
    ) async {
      if (lobby == null) {
        return;
      }
      final String? tableId = lobby.tableId;
      final GameTable? table = tableId == null
          ? null
          : await TableService.getTable(tableId);
      if (!mounted || _activeScoreSession?.id != session.id) {
        return;
      }
      setState(() {
        _groupTable = table;
        _groupTableLookupId = table?.id;
        model.setTableName(table?.name ?? lobby.name);
      });
    });
  }

  void _watchScoreSession(ScoreSession session, GolfScoreModel model) {
    _scoreSessionParticipantsSubscription?.cancel();
    _scoreSessionStateSubscription?.cancel();
    _scoreSessionClosureSubscription?.cancel();
    _closureStreamPrimed = false;
    _scoreSessionClosureSubscription = ScoreSessionService.closures(
      session.id,
    ).listen(_onScoreSessionClosure);
    setState(() {
      _activeScoreSession = session;
      _scoreSessionParticipants.clear();
      _scoreSessionPlayerIds.clear();
      _groupTable = null;
      _groupTableLookupId = null;
    });
    _followLobby(session, model);
    _scoreSessionParticipantsSubscription =
        ScoreSessionService.participants(session.id).listen((
          List<ScoreSessionParticipant> participants,
        ) {
          if (!mounted) {
            return;
          }
          setState(() {
            _scoreSessionParticipants
              ..clear()
              ..addAll(participants);
          });
        });
    _scoreSessionStateSubscription = ScoreSessionService.scoreState(session.id)
        .listen((ScoreSessionState state) {
          if (!mounted) {
            return;
          }
          setState(() {
            _mergeJoinedPlayersIntoDraft(
              state,
              List<String>.from(_scoreSessionPlayerIds),
            );
            _scoreSessionPlayerIds
              ..clear()
              ..addAll(state.playerIds);
            model.applySharedState(
              names: state.playerNames,
              sharedScores: state.scores,
            );
            if (_selectedCell != null &&
                (_selectedCell!['row']! >= model.scores.length ||
                    _selectedCell!['col']! >= model.playerNames.length)) {
              _selectedCell = null;
            }
          });
        });
  }

  /// Shows another participant's closed game once; the closure already
  /// present when joining is only remembered.
  void _onScoreSessionClosure(ScoreSessionClosure? closure) {
    final bool primed = _closureStreamPrimed;
    _closureStreamPrimed = true;
    if (closure == null || closure.gameId == _announcedClosureId) {
      return;
    }
    _announcedClosureId = closure.gameId;
    if (primed && mounted) {
      showGameClosedDialog(context, closure.winnerName);
    }
  }

  ScoreSessionParticipant? _participantAt(int playerIndex) {
    final List<String> playerIds =
        _playerEditsDraftIds ?? _scoreSessionPlayerIds;
    if (playerIndex >= playerIds.length) {
      return null;
    }
    final String playerId = playerIds[playerIndex];
    for (final ScoreSessionParticipant participant
        in _scoreSessionParticipants) {
      if (participant.firebaseId == playerId) {
        return participant;
      }
    }
    return null;
  }

  /// Returns a score color based on leaderboard rank and player count.
  Color _getScoreColor(ColorScheme colorScheme, int rank, int numberOfPlayers) {
    if (rank == 1) {
      return colorScheme.primary;
    } else if (rank == numberOfPlayers) {
      return colorScheme.error;
    } else {
      return colorScheme.secondary;
    }
  }

  /// Handles physical keyboard input and routes supported keys to score edits.
  void _handleKeyEvent(RawKeyEvent event) async {
    if (_selectedCell == null) {
      return;
    }

    if (event is RawKeyDownEvent) {
      final key = event.logicalKey;
      if (_keysPressed.contains(key)) {
        return;
      }
      _keysPressed.add(key);

      // Get the model from the future
      final model = await _scoreModelFuture;
      if (!mounted) {
        return;
      }

      if (key == LogicalKeyboardKey.backspace) {
        _handleKeyPress('⇐', model);
      } else if (key == LogicalKeyboardKey.minus) {
        _handleKeyPress('−', model);
      } else if (key.keyLabel.length == 1) {
        final keyLabel = key.keyLabel;
        if (RegExp(r'^[0-9]$').hasMatch(keyLabel)) {
          _handleKeyPress(keyLabel, model);
        }
      }
    } else if (event is RawKeyUpEvent) {
      _keysPressed.remove(event.logicalKey);
    }
  }

  /// Applies a keypad action to the currently selected score cell.
  void _handleKeyPress(String key, GolfScoreModel model) {
    if (_selectedCell == null) {
      return;
    }

    final int row = _selectedCell!['row']!;
    final int col = _selectedCell!['col']!;
    String currentValue = model.scores[row][col].toString();

    setState(() {
      if (key == keyBackspace) {
        if (currentValue.isNotEmpty) {
          if (currentValue.length == ConstLayout.negativeNumberMaxLength &&
              currentValue.startsWith('-')) {
            currentValue = '0';
          } else {
            currentValue = currentValue.substring(0, currentValue.length - 1);
          }
          if (currentValue.isEmpty) {
            currentValue = '0';
          }
        }
      } else if (key == keyChangeSign) {
        if (currentValue.startsWith('-')) {
          currentValue = currentValue.substring(1);
        } else if (currentValue == '0') {
          currentValue = '0'; // Start a negative number when at 0
        } else {
          currentValue = '-$currentValue';
        }
      } else {
        if (currentValue == '0' || currentValue == '-') {
          currentValue = currentValue == '-' ? '-$key' : key;
        } else {
          currentValue += key;
        }
      }
      // Only update the score if we have a valid number or are in the middle of typing a negative number
      if (currentValue != '-') {
        final int? parsedValue = int.tryParse(currentValue);
        final int score = parsedValue ?? 0;
        model.updateScore(row, col, score);
        final ScoreSession? session = _activeScoreSession;
        if (session != null) {
          unawaited(
            ScoreSessionService.updateScore(session.id, row, col, score),
          );
        }
      }
    });
  }

  /// Opens the AI camera scanner and sets the detected score in the active cell.
  Future<void> _openCameraScanner(GolfScoreModel model) async {
    await Navigator.push(
      context,
      MaterialPageRoute<void>(
        builder: (_) => CardScanScreen(
          onScoreConfirmed: (score) => _setScoreFromCamera(score, model),
        ),
      ),
    );
  }

  /// Sets the active cell value directly (used after camera detection).
  void _setScoreFromCamera(int value, GolfScoreModel model) {
    if (_selectedCell == null) {
      return;
    }
    final int row = _selectedCell!['row']!;
    final int col = _selectedCell!['col']!;
    setState(() {
      model.updateScore(row, col, value);
      _selectedCell = null;
    });
    final ScoreSession? session = _activeScoreSession;
    if (session != null) {
      unawaited(ScoreSessionService.updateScore(session.id, row, col, value));
    }
  }
}

class _DashedBorderPainter extends CustomPainter {
  const _DashedBorderPainter({required this.color});

  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    final Paint paint = Paint()
      ..color = color
      ..style = PaintingStyle.stroke
      ..strokeWidth = ConstLayout.strokeS;
    final Path border = Path()
      ..addRRect(
        RRect.fromRectAndRadius(
          Offset.zero & size,
          const Radius.circular(ConstLayout.radiusS),
        ),
      );
    for (final metric in border.computeMetrics()) {
      for (
        double start = 0;
        start < metric.length;
        start += ConstLayout.sizeM
      ) {
        canvas.drawPath(
          metric.extractPath(start, start + ConstLayout.sizeS),
          paint,
        );
      }
    }
  }

  @override
  bool shouldRepaint(_DashedBorderPainter oldDelegate) =>
      color != oldDelegate.color;
}
