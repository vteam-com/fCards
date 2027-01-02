import 'package:cards/gen/l10n/app_localizations.dart';
import 'package:cards/models/app/auth_service.dart';
import 'package:cards/models/app/constants_layout.dart';
import 'package:cards/models/game/game_model.dart';
import 'package:cards/models/game/game_result.dart';
import 'package:cards/models/game/leaderboard_service.dart';
import 'package:cards/widgets/buttons/my_button_rectangle.dart';
import 'package:cards/widgets/helpers/app_divider.dart';
import 'package:cards/widgets/helpers/dialog.dart';
import 'package:cards/widgets/text/app_text.dart';
import 'package:material_ui/material_ui.dart';

/// Displays a game over dialog with the final game results and options to play again or exit.
/// The function sorts the players from lowest to highest score, records the win, and updates the game history. It then creates a dialog with the player stats and buttons to play again or exit the game.
void showGameOverDialog(BuildContext context, GameModel gameModel) async {
  gameModel.sortPlayersByScore();

  await _recordLeaderboardResult(gameModel);

  gameModel.roomHistory.clear();
  gameModel.roomHistory.addAll(
    await LeaderboardService.roomWinHistory(gameModel.tableId),
  );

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
      TextBody(localizations.thisGame, align: TextAlign.end),
    );
  }

  Widget playerStats(player) {
    return resultsRow(
      TextSubtitle(player.name),
      TextBody(
        gameModel.getWinsForPlayerName(player.name).length.toString(),
        align: TextAlign.center,
      ),
      TextTitle(gameModel.scoreOf(player).toString(), align: TextAlign.end),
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
          ...gameModel.players.map((player) => playerStats(player)),
        ],
      ),
      buttons: <Widget>[
        MyButtonRectangle.primary(
          width: ConstLayout.dialogButtonWideWidth,
          height: ConstLayout.dialogButtonHeight,
          onTap: () {
            Navigator.of(context).pop();
            gameModel.initializeGame();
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
/// Every device in the room calls this; each one reports only its own
/// signed-in player, and the service merges the reports. Guests report
/// nothing, so nothing is kept about them.
Future<void> _recordLeaderboardResult(GameModel gameModel) async {
  if (!AuthService.isSignedInWithAccount) {
    return;
  }
  final String? uid = AuthService.currentUser?.uid;
  final List<String> names = gameModel.getPlayersNames();
  final GameResult result = GameResult.fromScores(
    id: '${gameModel.tableId}_${gameModel.gameStartDate.millisecondsSinceEpoch}',
    tableKey: gameModel.tableId,
    tableName: gameModel.tableName,
    style: gameModel.gameStyle,
    cards: CardMedium.virtual,
    endedAt: gameModel.endedOn.millisecondsSinceEpoch == 0
        ? DateTime.now()
        : gameModel.endedOn,
    names: names,
    scores: gameModel.players.map(gameModel.scoreOf).toList(),
    userIds: names
        .map(
          (String name) =>
              uid != null && name == gameModel.loginUserName ? uid : '',
        )
        .toList(),
  );
  await LeaderboardService.recordResult(
    result.withoutGuests(names),
    avatarUrls: <String, String>{?uid: AuthService.currentUser?.photoURL ?? ''},
  );
}
