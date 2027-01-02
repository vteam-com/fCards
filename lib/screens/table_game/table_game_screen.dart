import 'package:cards/gen/l10n/app_localizations.dart';
import 'package:cards/models/app/constants_layout.dart';
import 'package:cards/models/game/finished_game.dart';
import 'package:cards/models/game/game_history.dart';
import 'package:cards/models/table_game/flip7_game.dart';
import 'package:cards/models/table_game/table_game_room.dart';
import 'package:cards/models/table_game/thirty_one_game.dart';
import 'package:cards/screens/game/game_over_dialog.dart';
import 'package:cards/screens/game/game_rules_sheet.dart';
import 'package:cards/screens/game/play_for_dialog.dart';
import 'package:cards/screens/table_game/flip7_view.dart';
import 'package:cards/screens/table_game/thirty_one_view.dart';
import 'package:cards/widgets/helpers/screen.dart';
import 'package:material_ui/material_ui.dart';

/// Plays a [TableGame] with the other devices in its room.
///
/// Everyone sees their own cards large. To help someone who is away, a player
/// can choose the one whose turn it is and, once confirmed, play that turn.
class TableGameScreen extends StatefulWidget {
  /// Creates the screen of [game].
  const TableGameScreen({super.key, required this.game});

  /// The game to play.
  final TableGame game;

  @override
  State<TableGameScreen> createState() => _TableGameScreenState();
}

class _TableGameScreenState extends State<TableGameScreen> {
  bool _isReady = false;
  late final TableGameRoom _room = TableGameRoom(widget.game);

  /// Start time of the game whose results were already shown.
  DateTime? _shownResults;

  /// Seat this person plays the current turn for, if any.
  int? _standIn;
  @override
  void initState() {
    super.initState();
    widget.game.addListener(_onGameChanged);
    // The first deal tells its listeners, which may not rebuild while this
    // screen is being built.
    WidgetsBinding.instance.addPostFrameCallback((_) => _open());
  }

  @override
  void dispose() {
    widget.game.removeListener(_onGameChanged);
    _room.close();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final TableGame game = widget.game;
    return Screen(
      isWaiting: !_isReady,
      title: game.tableName,
      onRefresh: _open,
      toolbarActions: [
        IconButton(
          key: const Key('tableGame.rules'),
          tooltip: AppLocalizations.of(context).gameRules,
          icon: const Icon(Icons.info_outline, size: ConstLayout.iconS),
          onPressed: () => showGameRulesSheet(context, game.gameStyle),
        ),
      ],
      child: _isReady ? _buildTable(game) : const SizedBox.shrink(),
    );
  }

  /// Builds the table of [game] as this person sees it.
  Widget _buildTable(TableGame game) {
    final int own = game.names.indexOf(game.loginUserName);
    final int? ownIndex = own < 0 ? null : own;
    final int? viewedIndex = _standIn ?? ownIndex;
    return game is ThirtyOneGame
        ? ThirtyOneView(
            game: game,
            ownIndex: ownIndex,
            viewedIndex: viewedIndex,
            onSeatTap: _onSeatTap,
          )
        : Flip7View(
            game: game as Flip7Game,
            ownIndex: ownIndex,
            viewedIndex: viewedIndex,
            onSeatTap: _onSeatTap,
          );
  }

  /// Follows every move, made here or on another device.
  void _onGameChanged() {
    if (!mounted) {
      return;
    }
    setState(() {
      // Playing for somebody ends with their turn.
      if (widget.game.isRoundOver || widget.game.actingIndex != _standIn) {
        _standIn = null;
      }
    });
    _showResultsOnce();
  }

  /// Plays for the tapped player once confirmed, unless their turn ended in
  /// the meantime. Otherwise, or when they already do, stops playing for them.
  Future<void> _onSeatTap(int index) async {
    final TableGame game = widget.game;
    if (index == _standIn ||
        index != game.actingIndex ||
        game.names[index] == game.loginUserName) {
      setState(() => _standIn = null);
      return;
    }
    final bool isConfirmed = await confirmPlayFor(context, game.names[index]);
    if (isConfirmed &&
        mounted &&
        !game.isRoundOver &&
        game.actingIndex == index) {
      setState(() => _standIn = index);
    }
  }

  /// Joins the room, and again after a refresh.
  Future<void> _open() async {
    final bool isOpen = await _room.open();
    if (mounted && isOpen) {
      setState(() => _isReady = true);
    }
  }

  /// Records the finished game and shows who won, once per game.
  void _showResultsOnce() {
    final TableGame game = widget.game;
    if (!game.isGameOver || _shownResults == game.startedAt) {
      return;
    }
    final DateTime startedAt = game.startedAt;
    _shownResults = startedAt;
    final List<int> ranking = List<int>.generate(
      game.playerCount,
      (int index) => index,
    )..sort((int a, int b) => game.scores[b].compareTo(game.scores[a]));
    // The last player left at 31 may have no lives to spare either.
    ranking
      ..remove(game.winnerIndex)
      ..insert(0, game.winnerIndex);
    showGameResults(
      context,
      FinishedGame(
        tableId: game.tableId,
        tableName: game.tableName,
        style: game.gameStyle,
        startedAt: startedAt,
        endedAt: DateTime.now(),
        loginUserName: game.loginUserName,
        names: <String>[for (final int seat in ranking) game.names[seat]],
        scores: <int>[for (final int seat in ranking) game.scores[seat]],
        winnerIndex: 0,
      ),
      history: <GameHistory>[],
      onPlayAgain: () {
        // Somebody else may have dealt the next game already.
        if (game.startedAt == startedAt) {
          game.startGame();
        }
      },
    );
  }
}
