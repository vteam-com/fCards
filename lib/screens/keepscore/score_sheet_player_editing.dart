// ignore_for_file: deprecated_member_use

part of 'golf_score_screen.dart';

/// Edit mode of the score sheet: adding, renaming, moving and removing players.
mixin _ScoreSheetPlayerEditing on _ScoreSheetSession {
  /// Adds a player with a default name and opens its name for editing.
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

  /// Copies the edited players and scores back to the sheet and to the shared
  /// session, when there is one.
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

  /// Starts editing players on a draft, so the sheet stays unchanged until the
  /// edits are applied.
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

  /// Builds one of the add-player buttons under the player cards.
  Widget _buildAddPlayerButton({
    required Key key,
    required String label,
    required IconData icon,
    required VoidCallback onPressed,
  }) {
    return MyButtonRectangle.secondary(
      key: key,
      height: ConstLayout.dialogButtonHeight,
      onTap: onPressed,
      child: ButtonIconLabel(icon: icon, label: label),
    );
  }

  /// Builds the row of player tiles shown while editing players.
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
            spacing: ConstLayout.sizeXL,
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
              // Compact buttons, so adding players costs one row of height.
              Wrap(
                alignment: WrapAlignment.center,
                spacing: ConstLayout.sizeM,
                runSpacing: ConstLayout.sizeS,
                children: [
                  _buildAddPlayerButton(
                    key: const Key('scoreKeeper.addPlayer'),
                    label: localizations.addAnotherPlayer,
                    icon: Icons.person_add,
                    onPressed: () => _addPlayer(scoreModel),
                  ),
                  _buildAddPlayerButton(
                    key: const Key('scoreKeeper.invitePlayerWithQr'),
                    label: localizations.invitePlayerWithQr,
                    icon: Icons.qr_code,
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

  /// Builds one player tile with its edit and remove actions.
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

  /// Asks for confirmation, then removes the player at [playerIndex].
  Future<void> _confirmRemovePlayer(
    GolfScoreModel model,
    int playerIndex,
  ) async {
    final AppLocalizations localizations = AppLocalizations.of(context);
    final bool? confirmed = await showDialog<bool>(
      context: context,
      builder: (BuildContext dialogContext) => AlertDialog(
        title: TextTitle(localizations.removePlayer),
        content: TextBody(
          localizations.removePlayerConfirmation(
            model.playerNames[playerIndex],
          ),
        ),
        actions: [
          MyButtonRectangle.secondary(
            width: ConstLayout.dialogButtonWidth,
            height: ConstLayout.dialogButtonHeight,
            onTap: () => Navigator.of(dialogContext).pop(false),
            child: TextLabel(localizations.cancel),
          ),
          MyButtonRectangle.danger(
            width: ConstLayout.dialogButtonWidth,
            height: ConstLayout.dialogButtonHeight,
            onTap: () => Navigator.of(dialogContext).pop(true),
            child: TextLabel(localizations.remove),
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

  /// Lets the user change the initials of the player at [playerIndex].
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

  /// Moves a player, with their scores, from [fromIndex] to [toIndex].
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

  /// Returns the shared session participant playing at [playerIndex], if any.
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

  /// Returns the initials to show for a player, preferring the participant's
  /// full name when the stored name is too long.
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
}
