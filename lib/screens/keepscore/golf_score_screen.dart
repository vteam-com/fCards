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
import 'package:cards/models/game/score_sheet_setup.dart';
import 'package:cards/models/game/table_service.dart';
import 'package:cards/screens/game/card_scan_screen.dart';
import 'package:cards/screens/keepscore/close_game_sheet.dart';
import 'package:cards/widgets/buttons/button_icon_label.dart';
import 'package:cards/widgets/buttons/my_button_rectangle.dart';
import 'package:cards/widgets/buttons/my_button_round.dart';
import 'package:cards/widgets/helpers/app_bottom_sheet.dart';
import 'package:cards/widgets/helpers/centered_scroll_view.dart';
import 'package:cards/widgets/helpers/initials_dialog.dart';
import 'package:cards/widgets/helpers/input_keyboard.dart';
import 'package:cards/widgets/helpers/responsive_layout.dart';
import 'package:cards/widgets/helpers/screen.dart';
import 'package:cards/widgets/player/player_edit_tile.dart';
import 'package:cards/widgets/player/player_header.dart';
import 'package:cards/widgets/tables/invite_card.dart';
import 'package:cards/widgets/tables/rename_table_dialog.dart';
import 'package:cards/widgets/text/app_text.dart';
import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

part 'score_sheet_player_editing.dart';
part 'score_sheet_session.dart';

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

class _GolfScoreScreenState extends State<GolfScoreScreen>
    with _ScoreSheetSession, _ScoreSheetPlayerEditing {
  BuildContext? _cellContext;
  final FocusNode _keyboardFocusNode = FocusNode();
  final Set<LogicalKeyboardKey> _keysPressed = {};
  final ScrollController _scrollController = ScrollController();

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
        title: TextTitle(localizations.deleteLastRow),
        content: TextBody(localizations.confirmDeleteRound(i + 1)),
        actions: [
          MyButtonRectangle.secondary(
            width: ConstLayout.dialogButtonWidth,
            height: ConstLayout.dialogButtonHeight,
            onTap: () => Navigator.of(ctx).pop(false),
            child: TextLabel(localizations.cancel),
          ),
          MyButtonRectangle.danger(
            width: ConstLayout.dialogButtonWidth,
            height: ConstLayout.dialogButtonHeight,
            onTap: () => Navigator.of(ctx).pop(true),
            child: TextLabel(localizations.confirm),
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
            TextHero(localizations.newGame, align: TextAlign.center),
            TextBody(localizations.confirmNewGame, align: TextAlign.center),
            if (model.playerNames.isNotEmpty)
              MyButtonRectangle.menu(
                label: localizations.saveResultAndNewGame,
                showChevron: false,
                icon: Icons.emoji_events,
                onTap: () =>
                    Navigator.of(sheetContext).pop(_NewGameAction.saveResult),
              ),
            MyButtonRectangle.menu(
              label: localizations.clearScores,
              showChevron: false,
              icon: Icons.clear,
              onTap: () =>
                  Navigator.of(sheetContext).pop(_NewGameAction.clearScores),
            ),
            MyButtonRectangle.menu(
              label: localizations.startNewGameWithQr,
              showChevron: false,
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

  /// Builds controls for adding/removing rounds and current round count.
  Widget _buildAddOrRemoveRow(
    BuildContext context,
    GolfScoreModel scoreModel,
    ColorScheme _ /* colorScheme*/,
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

            TextBody(localizations.rounds(scoreModel.scores.length)),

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

  /// Edit mode: the players and the ways to add them, in one scroll. Going
  /// back keeps the changes.
  Widget _buildEditSheet(GolfScoreModel scoreModel, List<int> ranks) {
    return CenteredScrollView(
      padding: const EdgeInsets.all(ConstLayout.paddingL),
      child: _buildPlayersHeader(scoreModel, ranks),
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

  /// Builds the keypad pane shown beside or across the fold from the sheet.
  ///
  /// The pane keeps its width while no cell is selected so the sheet does not
  /// rescale each time the keypad comes and goes.
  Widget _buildKeypadPane(GolfScoreModel scoreModel) {
    return SizedBox(
      width: ConstLayout.keypadPaneWidth,
      child: _selectedCell == null
          ? null
          : Padding(
              padding: Screen.withBottomInset(context, EdgeInsets.zero),
              child: Center(
                child: FittedBox(
                  fit: BoxFit.scaleDown,
                  child: _buildKeyboardAndCameraSection(scoreModel),
                ),
              ),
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
            : TextBody(
                l10n.errorLoadingScores(snapshot.error.toString()),
                color: TextColor.alert,
              ),
      ),
    );
  }

  /// Builds the player header row with rank, score, and player actions.
  Widget _buildPlayersHeader(GolfScoreModel scoreModel, List<int> ranks) {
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

  /// Builds the round-by-round score grid with selectable score cells.
  Widget _buildRounds(BuildContext _, dynamic scoreModel, dynamic ranks) {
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
                        child: TextTitle(
                          scoreModel.scores[i][j] == 0
                              ? '0'
                              : scoreModel.scores[i][j].toString(),
                          color: _getScoreColor(
                            ranks[j],
                            scoreModel.playerNames.length,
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
    return PopScope(
      canPop: !_editingPlayers,
      onPopInvokedWithResult: (bool didPop, Object? _) {
        if (!didPop) {
          _applyPlayerEditing(storedModel);
        }
      },
      child: Screen(
        // The table name is the title, saving the room a header row took.
        title: _tableName(storedModel).isEmpty
            ? l10n.newTable
            : GameTable.quoted(_tableName(storedModel)),
        isWaiting: false,
        spanFold: true,
        onRefresh: _editingPlayers ? null : () => confirmNewGame(storedModel),
        // One pencil edits everything on the sheet: the players, and the
        // table name from a pencil by the title. Going back keeps the changes.
        onBack: _editingPlayers ? () => _applyPlayerEditing(storedModel) : null,
        // Renaming is rare, so in edit mode it is a small pencil by the
        // title.
        titleAction: _editingPlayers
            ? IconButton(
                key: const Key('scoreKeeper.renameTable'),
                tooltip: l10n.tableRename,
                icon: const Icon(Icons.edit, size: ConstLayout.iconS),
                onPressed: () => _renameTable(storedModel),
              )
            : null,
        toolbarActions: _editingPlayers
            ? const []
            : [
                if (_activeScoreSession case final ScoreSession session)
                  IconButton(
                    key: const Key('scoreKeeper.showQr'),
                    tooltip: l10n.scanQrToJoin,
                    icon: const Icon(Icons.qr_code),
                    onPressed: () => _showScoreSessionQrCode(session),
                  ),
                IconButton(
                  key: const Key('scoreKeeper.edit'),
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
                      colorScheme,
                      inlineKeypad: true,
                    ),
            ),
          ),
        ),
      ),
    );
  }

  /// Builds the table header, players and rounds, with the keypad under the
  /// rounds when [inlineKeypad] is true.
  Widget _buildSheet(
    GolfScoreModel scoreModel,
    List<int> ranks,
    ColorScheme colorScheme, {
    required bool inlineKeypad,
  }) {
    if (_editingPlayers) {
      return _buildEditSheet(scoreModel, ranks);
    }
    return Center(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          FittedBox(child: _buildPlayersHeader(scoreModel, ranks)),
          Expanded(
            child: SingleChildScrollView(
              controller: _scrollController,
              padding: Screen.withBottomInset(context, EdgeInsets.zero),
              child: FittedBox(
                child: Column(
                  children: [
                    _buildRounds(context, scoreModel, ranks),
                    if (inlineKeypad && _selectedCell != null)
                      _buildKeyboardAndCameraSection(scoreModel),
                    _buildAddOrRemoveRow(context, scoreModel, colorScheme),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  /// Returns a score color based on leaderboard rank and player count.
  TextColor _getScoreColor(int rank, int numberOfPlayers) {
    if (rank == 1) {
      return TextColor.accent;
    } else if (rank == numberOfPlayers) {
      return TextColor.alert;
    } else {
      return TextColor.normal;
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
        _handleKeyPress(keyBackspace, model);
      } else if (key == LogicalKeyboardKey.minus) {
        _handleKeyPress(keyChangeSign, model);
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

  /// Builds the header of player [i] with their rank and total score.
  Widget _playerHeader(GolfScoreModel scoreModel, List<int> ranks, int i) {
    return PlayerHeader(
      key: ValueKey('scoreKeeper.player.$i'),
      playerName: scoreModel.playerNames[i],
      playerIndex: i,
      rank: ranks[i],
      numberOfPlayers: scoreModel.playerNames.length,
      totalScore: scoreModel.getPlayerTotalScore(i),
      editingEnabled: _editingPlayers,
      editOnCreate: _newPlayerIndex == i,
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
