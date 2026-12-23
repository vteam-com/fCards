import 'package:cards/gen/l10n/app_localizations.dart';
import 'package:cards/models/game/game_model.dart';
import 'package:cards/widgets/helpers/date_importance.dart';
import 'package:cards/widgets/helpers/dialog.dart';
import 'package:cards/widgets/player/status_picker.dart';
import 'package:cards/widgets/text/app_text.dart';
import 'package:material_ui/material_ui.dart';

///
class PlayerHeaderWidget extends StatelessWidget {
  ///
  const PlayerHeaderWidget({
    super.key,
    required this.gameModel,
    required this.player,
    required this.onStatusChanged,
    required this.sumOfRevealedCards,
  });

  ///
  final GameModel gameModel;

  ///
  final Function(PlayerStatus) onStatusChanged;

  ///
  final PlayerModel player;

  ///
  final int sumOfRevealedCards;

  @override
  Widget build(BuildContext context) {
    final List<DateTime> listOfWinsForThisPlayer = gameModel
        .getWinsForPlayerName(player.name);

    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      crossAxisAlignment: CrossAxisAlignment.center,
      children: <Widget>[
        // Name and status shrink to fit so a long name never overflows.
        Flexible(
          child: FittedBox(
            fit: BoxFit.scaleDown,
            child: Tooltip(
              message: listOfWinsForThisPlayer.length.toString(),
              child: TextButton(
                onPressed: () {
                  showHistory(context, listOfWinsForThisPlayer);
                },
                child: TextTitle(player.name),
              ),
            ),
          ),
        ),

        Flexible(
          child: FittedBox(
            fit: BoxFit.scaleDown,
            child: StatusPicker(
              status: player.status,
              onStatusChanged: onStatusChanged,
            ),
          ),
        ),

        TextTitle(
          sumOfRevealedCards.toString(),
          align: TextAlign.end,
          color: TextColor.muted,
        ),
      ],
    );
  }

  ///
  void showHistory(
    final BuildContext context,
    final List<DateTime> listOfWinsForThisPlayer,
  ) {
    final AppLocalizations localizations = AppLocalizations.of(context);
    myDialog(
      context: context,
      title: localizations.playerWonTimesAtTable(
        player.name,
        listOfWinsForThisPlayer.length,
        gameModel.roomName,
      ),
      content: Column(
        mainAxisSize: MainAxisSize.min,
        children: listOfWinsForThisPlayer
            .map((date) => DateTimeWidget(dateTime: date))
            .toList(),
      ),
    );
  }
}
