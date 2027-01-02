import 'package:cards/gen/l10n/app_localizations.dart';
import 'package:cards/models/app/auth_service.dart';
import 'package:cards/models/app/constants_layout.dart';
import 'package:cards/models/app/identity_service.dart';
import 'package:cards/models/game/finished_game.dart';
import 'package:cards/models/game/game_history.dart';
import 'package:cards/models/game/game_model.dart';
import 'package:cards/models/game/game_result.dart';
import 'package:cards/models/game/leaderboard_service.dart';
import 'package:cards/widgets/buttons/my_button_rectangle.dart';
import 'package:cards/widgets/helpers/app_divider.dart';
import 'package:cards/widgets/helpers/dialog.dart';
import 'package:cards/widgets/text/app_text.dart';
import 'package:material_ui/material_ui.dart';

/// Ends a game with a grid of cards: sorts the players from the lowest to the
/// highest score, then records and shows the results.
Future<void> showGameOverDialog(BuildContext context, GameModel gameModel) {
  gameModel.sortPlayersByScore();
  return showGameResults(
    context,
    FinishedGame(
      tableId: gameModel.tableId,
      tableName: gameModel.tableName,
      style: gameModel.gameStyle,
      startedAt: gameModel.gameStartDate,
      endedAt: gameModel.endedOn.millisecondsSinceEpoch == 0
          ? DateTime.now()
          : gameModel.endedOn,
      loginUserName: gameModel.loginUserName,
      names: gameModel.getPlayersNames(),
      scores: gameModel.players.map(gameModel.scoreOf).toList(),
    ),
    history: gameModel.roomHistory,
    onPlayAgain: gameModel.initializeGame,
  );
}

/// Records [game] for the leaderboards and shows its results, with buttons to
/// play again or to leave the dialog. [history] is replaced with the wins at
/// this table, this game included.
Future<void> showGameResults(
  BuildContext context,
  FinishedGame game, {
  required List<GameHistory> history,
  required VoidCallback onPlayAgain,
}) async {
  await _recordLeaderboardResult(game);

  final List<GameHistory> wins = await LeaderboardService.roomWinHistory(
    game.tableId,
  );
  history
    ..clear()
    ..addAll(wins);

  // Each column has its own cell so long labels wrap instead of overflowing.
  Widget resultsRow(Widget name, Widget gamesWon, Widget score) {
    return SizedBox(
      width: ConstLayout.gameOverDialogWidth,
      child: Row(
        children: [
          Expanded(child: name),
          Expanded(child: gamesWon),
          Expanded(child: score),
        ],
      ),
    );
  }

  Widget columnHeaders(AppLocalizations localizations) {
    return resultsRow(
      TextBody(localizations.players),
      TextBody(localizations.gamesWon, align: TextAlign.center),
      TextBody(
        game.style == GameStyles.thirtyOne
            ? localizations.livesLeft
            : localizations.thisGame,
        align: TextAlign.end,
      ),
    );
  }

  Widget playerStats(int index) {
    final String name = game.names[index];
    final int gamesWon = history
        .where((GameHistory won) => won.playersNames.first == name)
        .length;
    return resultsRow(
      TextSubtitle(name),
      TextBody('$gamesWon', align: TextAlign.center),
      TextTitle('${game.scores[index]}', align: TextAlign.end),
    );
  }

  if (context.mounted) {
    final AppLocalizations localizations = AppLocalizations.of(context);
    myDialog(
      context: context,
      title: localizations.gameOver,
      content: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          columnHeaders(localizations),
          const AppDivider(),
          for (int i = 0; i < game.names.length; i++) playerStats(i),
        ],
      ),
      buttons: <Widget>[
        MyButtonRectangle.primary(
          width: ConstLayout.dialogButtonWideWidth,
          height: ConstLayout.dialogButtonHeight,
          onTap: () {
            Navigator.of(context).pop();
            onPlayAgain();
          },
          child: TextLabel(localizations.playAgain),
        ),
        MyButtonRectangle.secondary(
          width: ConstLayout.dialogButtonWideWidth,
          height: ConstLayout.dialogButtonHeight,
          onTap: () {
            Navigator.of(context).pop();
          },
          child: TextLabel(localizations.exit),
        ),
      ],
    );
  }
}

/// Saves the finished game to the leaderboards.
///
/// Every device in the room calls this; each one links only its own signed-in
/// player to their account, and the service merges the reports. Guests stay a
/// name in the table's history, without stats.
Future<void> _recordLeaderboardResult(FinishedGame game) async {
  // A game begun as a guest stays a guest's, even after signing in.
  final bool isAccountsGame =
      AuthService.isSignedInWithAccount &&
      await IdentityService.resolvePlayerName() == game.loginUserName;
  final String? uid = isAccountsGame ? AuthService.currentUser?.uid : null;
  final GameResult result = GameResult.fromScores(
    id: '${game.tableId}_${game.startedAt.millisecondsSinceEpoch}',
    tableKey: game.tableId,
    tableName: game.tableName,
    style: game.style,
    cards: CardMedium.virtual,
    endedAt: game.endedAt,
    names: game.names,
    scores: game.scores,
    winnerIndex: game.winnerIndex,
    userIds: game.names
        .map(
          (String name) => uid != null && name == game.loginUserName ? uid : '',
        )
        .toList(),
  );
  await LeaderboardService.recordResult(
    result,
    avatarUrls: <String, String>{?uid: AuthService.currentUser?.photoURL ?? ''},
  );
}
