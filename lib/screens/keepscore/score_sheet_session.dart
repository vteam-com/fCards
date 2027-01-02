part of 'golf_score_screen.dart';

/// State of the score sheet and the shared session, lobby and table it follows.
mixin _ScoreSheetSession on State<GolfScoreScreen> {
  ScoreSession? _activeScoreSession;

  /// Closure already shown (or present when joining), so it is not re-shown.
  String? _announcedClosureId;
  bool _closureStreamPrimed = false;
  bool _editingPlayers = false;

  /// Table where exactly the sheet's players play its game, when one exists.
  GameTable? _groupTable;

  /// Table id [_groupTable] was looked up for.
  String? _groupTableLookupId;

  /// Follows the shared sheet's lobby, whose table the host decides.
  StreamSubscription<GameLobby?>? _lobbySubscription;
  GolfScoreModel? _playerEditsDraft;
  List<String>? _playerEditsDraftIds;
  late Future<GolfScoreModel> _scoreModelFuture;
  StreamSubscription<ScoreSessionClosure?>? _scoreSessionClosureSubscription;
  final List<ScoreSessionParticipant> _scoreSessionParticipants = [];
  StreamSubscription<List<ScoreSessionParticipant>>?
  _scoreSessionParticipantsSubscription;
  final List<String> _scoreSessionPlayerIds = [];
  StreamSubscription<ScoreSessionState>? _scoreSessionStateSubscription;
  Map<String, int>? _selectedCell;
  final double columnGap = ConstLayout.sizeS;
  final double columnWidth = ConstLayout.golfColumnWidth;

  /// Clears every score on the sheet and in the shared session.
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
    final bool keptByGuest = await IdentityService.isGuest();
    final List<String> guests = _guestNames(names, keptByGuest: keptByGuest);
    final GameTable table = await TableService.resolveTable(
      gameType: model.gameType,
      players: names,
      proposedName: model.tableName,
      guests: guests,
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
            return _isAccount(playerId) ? playerId : '';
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
        ).withoutGuests(guests),
        avatarUrls: <String, String>{
          for (final ScoreSessionParticipant participant
              in _scoreSessionParticipants)
            if (participant.avatarUrl.isNotEmpty)
              participant.firebaseId: participant.avatarUrl,
        },
        recorderUid: keptByGuest ? null : AuthService.currentUser?.uid,
      ),
    );
    setState(() {
      _groupTable = table.isSaved ? table : null;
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

  /// Whether the column [playerId] belongs to a signed-in player.
  bool _isAccount(String playerId) =>
      (AuthService.isSignedInWithAccount &&
          playerId == AuthService.currentUser?.uid) ||
      _scoreSessionParticipants.any(
        (ScoreSessionParticipant participant) =>
            participant.firebaseId == playerId && !participant.isGuest,
      );

  /// Returns which of [names], in column order, must not be kept: players who
  /// joined without an account, and names a guest typed.
  List<String> _guestNames(List<String> names, {required bool keptByGuest}) {
    return <String>[
      for (int index = 0; index < names.length; index++)
        if (index >= _scoreSessionPlayerIds.length ||
                _scoreSessionPlayerIds[index].startsWith(manualPlayerIdPrefix)
            ? keptByGuest
            : !_isAccount(_scoreSessionPlayerIds[index]))
          names[index],
    ];
  }

  /// Looks up the table for the sheet's current players when they change.
  ///
  /// A shared sheet follows its lobby instead (see [_followLobby]): players
  /// join one by one, so matching them early would pick the table of whoever
  /// joined first rather than of the whole group the host gathers.
  void _followGroupTable(GolfScoreModel model) {
    // A guest's own sheet has no saved table to find.
    final bool isGuest = AuthService.isGuestVisit;
    if (_activeScoreSession != null || isGuest) {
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

  /// Shows the table the host attached to the shared sheet's lobby, or the
  /// lobby's proposed name while the host is still gathering players.
  void _followLobby(ScoreSession session, GolfScoreModel model) {
    _lobbySubscription?.cancel();
    _lobbySubscription = TableService.watchLobby(session.id)
        .listen((GameLobby? lobby) async {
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

  /// Joins the shared session named by the screen arguments or the page link.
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

  /// Displays an existing score-session invitation for additional players.
  Future<void> _showScoreSessionQrCode(ScoreSession session) async {
    final AppLocalizations localizations = AppLocalizations.of(context);
    // The shared invite card puts the QR code beside its text, so it fits a
    // phone in landscape.
    await showAppBottomSheet<void>(
      context: context,
      builder: (BuildContext _) => SingleChildScrollView(
        padding: const EdgeInsets.all(ConstLayout.paddingL),
        child: InviteCard(
          inviteUrl: session.inviteUrl,
          tableName: session.tableName,
          hint: localizations.lobbyInviteHint,
        ),
      ),
    );
  }

  /// Opens a lobby with a shared session for it, then shows its QR code.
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

  /// The name of the players' table, or of the sheet before it has one.
  String _tableName(GolfScoreModel model) =>
      _groupTable?.name ?? model.tableName;

  /// Follows [session] so that its players, scores and closure update the sheet.
  void _watchScoreSession(ScoreSession session, GolfScoreModel model) {
    _scoreSessionParticipantsSubscription?.cancel();
    _scoreSessionStateSubscription?.cancel();
    _scoreSessionClosureSubscription?.cancel();
    _closureStreamPrimed = false;
    _scoreSessionClosureSubscription = ScoreSessionService.closures(session.id)
        .listen(_onScoreSessionClosure);
    setState(() {
      _activeScoreSession = session;
      _scoreSessionParticipants.clear();
      _scoreSessionPlayerIds.clear();
      _groupTable = null;
      _groupTableLookupId = null;
    });
    _followLobby(session, model);
    _scoreSessionParticipantsSubscription =
        ScoreSessionService.participants(session.id)
            .listen((List<ScoreSessionParticipant> participants) {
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
}
