import 'package:cards/gen/l10n/app_localizations.dart';
import 'package:cards/models/app/constants_layout.dart';
import 'package:cards/models/table_game/flip7_game.dart';
import 'package:cards/screens/table_game/table_game_view.dart';
import 'package:cards/widgets/cards/round_card.dart';
import 'package:cards/widgets/table_game/seat_tile.dart';
import 'package:cards/widgets/table_game/table_game_button.dart';
import 'package:cards/widgets/table_game/table_game_guide.dart';
import 'package:cards/widgets/table_game/table_game_layout.dart';
import 'package:cards/widgets/text/app_text.dart';
import 'package:material_ui/material_ui.dart';

/// The table of a game of Flip 7.
class Flip7View extends TableGameView {
  /// Creates the table of [game].
  const Flip7View({
    super.key,
    required this.game,
    required super.ownIndex,
    required super.viewedIndex,
    required super.onSeatTap,
  });

  static const double _largeCardHeight = 89.0;

  @override
  final Flip7Game game;

  @override
  Widget build(BuildContext context) {
    final AppLocalizations localizations = AppLocalizations.of(context);
    return TableGameLayout(
      seatCount: game.playerCount,
      buildSeat: (int index, double cardHeight) =>
          _buildSeat(index, cardHeight, localizations),
      guide: Row(
        spacing: ConstLayout.sizeM,
        children: [
          if (_isChoosing)
            RoundCard(card: game.pendingCard, height: _largeCardHeight),
          Expanded(
            child: TableGameGuide(
              game: game,
              instruction: _instruction(localizations),
              isStandIn: isStandIn,
            ),
          ),
        ],
      ),
      hand: _isChoosing
          ? _buildTargets(localizations)
          : _buildHand(localizations),
      actions: _buildActions(localizations),
    );
  }

  /// Whether this person picks who gets an action card.
  bool get _isChoosing => canAct && game.phase == Flip7Phase.chooseTarget;

  /// Builds the buttons of the turn, or the one that deals the next round.
  Widget _buildActions(AppLocalizations localizations) {
    if (game.isRoundOver) {
      return TableGameButton(
        key: const Key('tableGame.nextRound'),
        label: localizations.nextRound,
        isMain: true,
        onTap: game.isGameOver ? null : game.startNextRound,
      );
    }
    if (_isChoosing) {
      return const SizedBox.shrink();
    }
    return Row(
      spacing: ConstLayout.sizeM,
      children: [
        Expanded(
          child: TableGameButton(
            key: const Key('flip7.stay'),
            label: localizations.actionStay,
            isMain: false,
            onTap: canAct && game.canStay ? game.stay : null,
          ),
        ),
        Expanded(
          child: TableGameButton(
            key: const Key('flip7.flip'),
            label: localizations.actionFlip,
            isMain: true,
            onTap: canAct ? game.flip : null,
          ),
        ),
      ],
    );
  }

  /// Builds the cards of the viewed player, wrapping at a readable size.
  Widget _buildHand(AppLocalizations localizations) {
    final int? seat = viewedIndex;
    if (seat == null) {
      return const SizedBox.shrink();
    }
    final bool isBusted = game.statuses[seat] == Flip7Status.busted;
    return LayoutBuilder(
      builder: (BuildContext _, BoxConstraints constraints) => FittedBox(
        fit: BoxFit.scaleDown,
        child: SizedBox(
          width: constraints.maxWidth,
          child: Column(
            spacing: ConstLayout.paddingM,
            children: [
              Wrap(
                alignment: WrapAlignment.center,
                spacing: ConstLayout.paddingM,
                runSpacing: ConstLayout.paddingM,
                children: [
                  for (final String card in game.hands[seat])
                    RoundCard(
                      card: card,
                      height: _largeCardHeight,
                      isDimmed: isBusted,
                    ),
                ],
              ),
              TextLabel(
                isBusted
                    ? localizations.statusBusted
                    : localizations.roundPoints(game.pointsOf(seat)),
                color: isBusted ? TextColor.alert : TextColor.normal,
              ),
            ],
          ),
        ),
      ),
    );
  }

  /// Builds the tile of the player at [index], with all their cards.
  Widget _buildSeat(
    int index,
    double cardHeight,
    AppLocalizations localizations,
  ) {
    return SeatTile(
      key: Key('tableGame.seat$index'),
      name: seatName(index, localizations),
      score: TextBody('${game.totals[index]}'),
      cards: [
        for (final String card in game.hands[index])
          RoundCard(card: card, height: cardHeight),
      ],
      cardHeight: cardHeight,
      note: _note(index, localizations),
      isNoteBad: game.statuses[index] == Flip7Status.busted,
      isActing: index == game.actingIndex && !game.isRoundOver,
      isOut: false,
      onTap: seatTap(index),
    );
  }

  /// Builds a button for every player the action card can go to.
  Widget _buildTargets(AppLocalizations localizations) {
    return SingleChildScrollView(
      child: Wrap(
        spacing: ConstLayout.paddingM,
        runSpacing: ConstLayout.paddingM,
        alignment: WrapAlignment.center,
        children: [
          for (final int target in game.targets)
            SizedBox(
              width: ConstLayout.dialogButtonWideWidth,
              child: TableGameButton(
                key: Key('flip7.target$target'),
                label: seatName(target, localizations),
                isMain: false,
                onTap: () => game.chooseTarget(target),
              ),
            ),
        ],
      ),
    );
  }

  /// What to do next, for the person who plays this turn.
  String _instruction(AppLocalizations localizations) {
    if (!canAct) {
      return '';
    }
    if (game.phase == Flip7Phase.chooseTarget) {
      switch (game.pendingCard) {
        case Flip7Card.freeze:
          return localizations.guideFreeze;
        case Flip7Card.flipThree:
          return localizations.guideFlipThree;
        default:
          return localizations.guideSecondChance;
      }
    }
    return game.canStay
        ? localizations.guideFlipOrStay
        : localizations.guideFlipFirst;
  }

  /// Points of the round, and why a player stopped.
  String _note(int index, AppLocalizations localizations) {
    final String points = '+${game.pointsOf(index)}';
    switch (game.statuses[index]) {
      case Flip7Status.playing:
        return points;
      case Flip7Status.busted:
        return localizations.statusBusted;
      case Flip7Status.stayed:
        return game.isRoundOver ? points : localizations.statusStayed;
      case Flip7Status.frozen:
        return game.isRoundOver ? points : localizations.statusFrozen;
    }
  }
}
