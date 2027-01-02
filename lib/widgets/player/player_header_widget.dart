import 'package:cards/gen/l10n/app_localizations.dart';
import 'package:cards/models/app/constants_layout.dart';
import 'package:cards/models/game/game_model.dart';
import 'package:cards/widgets/buttons/my_button_rectangle.dart';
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
    this.onStopPlayingFor,
  });

  ///
  final GameModel gameModel;

  ///
  final Function(PlayerStatus) onStatusChanged;

  /// Set while someone else plays for this player: ends that. A button for
  /// it replaces the status picker, and the status emoji joins the name.
  final VoidCallback? onStopPlayingFor;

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
                child: TextTitle(
                  onStopPlayingFor == null
                      ? player.name
                      : '${player.name} ${player.status.emoji}'.trim(),
                ),
              ),
            ),
          ),
        ),

        Flexible(
          child: FittedBox(
            fit: BoxFit.scaleDown,
            child: onStopPlayingFor == null
                ? StatusPicker(
                    status: player.status,
                    onStatusChanged: onStatusChanged,
                  )
                : MyButtonRectangle.secondary(
                    key: const Key('playFor.stop'),
                    width: ConstLayout.dialogButtonWideWidth,
                    onTap: onStopPlayingFor!,
                    child: TextLabel(AppLocalizations.of(context).playForStop),
                  ),
          ),
        ),

        TextHero(
          sumOfRevealedCards.toString(),
          align: TextAlign.end,
          color: TextColor.accent,
        ),
      ],
    );
  }

  ///
  void showHistory(
    BuildContext context,
    List<DateTime> listOfWinsForThisPlayer,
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
