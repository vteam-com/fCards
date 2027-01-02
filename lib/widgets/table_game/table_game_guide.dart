import 'package:cards/gen/l10n/app_localizations.dart';
import 'package:cards/models/app/constants_layout.dart';
import 'package:cards/models/table_game/table_game.dart';
import 'package:cards/widgets/cards/round_card.dart';
import 'package:cards/widgets/text/app_text.dart';
import 'package:material_ui/material_ui.dart';

/// Says whose turn it is, what to do next and what just happened.
class TableGameGuide extends StatelessWidget {
  /// Creates the guide of [game]. [instruction] says what comes next;
  /// [isStandIn] tells this person plays the turn for somebody else.
  const TableGameGuide({
    super.key,
    required this.game,
    required this.instruction,
    required this.isStandIn,
  });

  /// Most things that just happened to list.
  static const int _maxEvents = 2;

  /// The game being played.
  final TableGame game;

  /// The next step of the turn or what to wait for; empty after a round.
  final String instruction;

  /// Whether this person plays the turn for somebody else.
  final bool isStandIn;

  @override
  Widget build(BuildContext context) {
    final AppLocalizations localizations = AppLocalizations.of(context);
    final int skipped = game.events.length - _maxEvents;
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.start,
      spacing: ConstLayout.sizeXS,
      children: [
        _buildTitle(localizations),
        if (instruction.isNotEmpty) TextSubtitle(instruction),
        for (final GameEvent event in game.events.skip(
          skipped < 0 ? 0 : skipped,
        ))
          TextBody(_describe(event, localizations), color: TextColor.muted),
      ],
    );
  }

  /// Builds the line that says whose turn it is.
  Widget _buildTitle(AppLocalizations localizations) {
    if (game.isRoundOver) {
      return TextTitle(
        game.isGameOver ? localizations.gameOver : localizations.roundOver,
        color: TextColor.accent,
      );
    }
    final String acting = game.names[game.actingIndex];
    if (acting == game.loginUserName) {
      return TextTitle(localizations.yourTurn, color: TextColor.accent);
    }
    return isStandIn
        ? TextLabel(localizations.playingFor(acting), color: TextColor.accent)
        : TextLabel(localizations.playerIsPlaying(acting));
  }

  /// Puts [event] in words.
  String _describe(GameEvent event, AppLocalizations localizations) {
    final String player = game.names[event.player];
    final String target = game.names[event.target];
    final String cards = event.cards
        .map((String card) => RoundCard.cardName(card, localizations))
        .join(', ');
    switch (event.type) {
      case GameEventType.drew:
        return localizations.eventDrew(player);
      case GameEventType.tookDiscard:
        return localizations.eventTookDiscard(player, cards);
      case GameEventType.knocked:
        return localizations.eventKnocked(player);
      case GameEventType.has31:
        return localizations.eventHas31(player);
      case GameEventType.flipped:
        return localizations.eventFlipped(player, cards);
      case GameEventType.busted:
        return localizations.eventBusted(player);
      case GameEventType.saved:
        return localizations.eventSaved(player);
      case GameEventType.stayed:
        return localizations.eventStayed(player);
      case GameEventType.froze:
        return localizations.eventFroze(player, target);
      case GameEventType.madeFlipThree:
        return localizations.eventMadeFlipThree(player, target);
      case GameEventType.gaveSecondChance:
        return localizations.eventGaveSecondChance(player, target);
      case GameEventType.flippedSeven:
        return localizations.eventFlippedSeven(player);
    }
  }
}
