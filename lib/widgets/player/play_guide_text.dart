import 'package:cards/gen/l10n/app_localizations.dart';
import 'package:cards/models/game/game_model.dart';
import 'package:cards/widgets/text/app_text.dart';
import 'package:material_ui/material_ui.dart';

/// Says whose turn it is and, to the player whose turn it is, what to do
/// next. The text wraps at its normal size in the width it is given, and
/// shrinks only when it would be taller than the space.
class PlayGuideText extends StatelessWidget {
  /// Creates the guide shown in the zone of [player].
  const PlayGuideText({
    super.key,
    required this.gameModel,
    required this.player,
    required this.isPlayedForOther,
  });

  /// The game being played.
  final GameModel gameModel;

  /// Whether the person using this device plays this turn for [player].
  final bool isPlayedForOther;

  /// The player whose zone shows the guide.
  final PlayerModel player;

  @override
  Widget build(BuildContext context) {
    final AppLocalizations localizations = AppLocalizations.of(context);
    final String playing = gameModel.getPlayerName(gameModel.playerIdPlaying);
    final bool isOwnTurn = playing == gameModel.loginUserName;
    final String instruction = player.isActivePlayer
        ? _instruction(localizations)
        : '';
    return LayoutBuilder(
      builder: (BuildContext _, BoxConstraints constraints) {
        return FittedBox(
          fit: BoxFit.scaleDown,
          alignment: Alignment.centerLeft,
          child: SizedBox(
            width: constraints.maxWidth,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                if (gameModel.isFinalTurn)
                  TextBody(_finalRound(localizations), color: TextColor.accent),
                if (isOwnTurn)
                  TextHero(localizations.yourTurn, color: TextColor.accent)
                else if (isPlayedForOther)
                  TextLabel(
                    localizations.playingFor(playing),
                    color: TextColor.accent,
                  )
                else
                  TextLabel(localizations.playerIsPlaying(playing)),
                if (instruction.isNotEmpty) TextSubtitle(instruction),
              ],
            ),
          ),
        );
      },
    );
  }

  /// Names who to beat in the final round, unless that is this person.
  String _finalRound(AppLocalizations localizations) {
    final String attacker = gameModel.getPlayerName(
      gameModel.playerIdAttacking,
    );
    return attacker == gameModel.loginUserName
        ? localizations.finalRound
        : localizations.finalRoundBeat(attacker);
  }

  /// The next step of the turn.
  String _instruction(AppLocalizations localizations) {
    switch (gameModel.gameState) {
      case GameStates.notStarted:
        return localizations.starting;
      case GameStates.pickCardFromEitherPiles:
        return localizations.guideDraw;
      case GameStates.swapTopDeckCardWithAnyCardsInHandOrDiscard:
        return localizations.guideSwapOrDiscard;
      case GameStates.swapDiscardedCardWithAnyCardsInHand:
        return localizations.guideSwap;
      case GameStates.revealOneHiddenCard:
        return localizations.guideFlip;
      case GameStates.gameOver:
        return '';
    }
  }
}
