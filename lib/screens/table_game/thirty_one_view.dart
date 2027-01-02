import 'package:cards/gen/l10n/app_localizations.dart';
import 'package:cards/models/app/app_theme.dart';
import 'package:cards/models/app/constants_layout.dart';
import 'package:cards/models/table_game/thirty_one_game.dart';
import 'package:cards/screens/table_game/table_game_view.dart';
import 'package:cards/widgets/cards/round_card.dart';
import 'package:cards/widgets/table_game/seat_tile.dart';
import 'package:cards/widgets/table_game/table_game_button.dart';
import 'package:cards/widgets/table_game/table_game_guide.dart';
import 'package:cards/widgets/table_game/table_game_layout.dart';
import 'package:cards/widgets/text/app_text.dart';
import 'package:material_ui/material_ui.dart';

/// The table of a game of 31.
class ThirtyOneView extends TableGameView {
  /// Creates the table of [game].
  const ThirtyOneView({
    super.key,
    required this.game,
    required super.ownIndex,
    required super.viewedIndex,
    required super.onSeatTap,
  });

  static const double _largeCardHeight = 144.0;
  static const double _pileCardHeight = 89.0;

  @override
  final ThirtyOneGame game;

  @override
  Widget build(BuildContext context) {
    final AppLocalizations localizations = AppLocalizations.of(context);
    return TableGameLayout(
      seatCount: game.playerCount,
      buildSeat: (int index, double cardHeight) =>
          _buildSeat(index, cardHeight, localizations),
      guide: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        spacing: ConstLayout.sizeM,
        children: [
          _buildPile(
            key: const Key('thirtyOne.stock'),
            name: localizations.pileDraw,
            card: null,
            isEmpty: false,
            onTap: game.drawFromStock,
          ),
          _buildPile(
            key: const Key('thirtyOne.discards'),
            name: localizations.pileDiscard,
            card: game.discards.lastOrNull,
            isEmpty: game.discards.isEmpty,
            onTap: game.takeDiscard,
          ),
          Expanded(
            child: TableGameGuide(
              game: game,
              instruction: _instruction(localizations),
              isStandIn: isStandIn,
            ),
          ),
        ],
      ),
      hand: _buildHand(localizations),
      actions: buildActions(localizations, [
        TableGameButton(
          key: const Key('thirtyOne.knock'),
          label: localizations.actionKnock,
          isMain: false,
          onTap: game.canKnock ? game.knock : null,
        ),
      ]),
    );
  }

  /// Builds the cards of the viewed player, to throw one away with a tap.
  Widget _buildHand(AppLocalizations localizations) {
    final int? seat = viewedIndex;
    if (seat == null || game.hands[seat].isEmpty) {
      return const SizedBox.shrink();
    }
    final List<String> hand = game.hands[seat];
    final bool mustDiscard = canAct && game.phase == ThirtyOnePhase.discard;
    return FittedBox(
      fit: BoxFit.scaleDown,
      child: Column(
        spacing: ConstLayout.paddingM,
        children: [
          Row(
            spacing: ConstLayout.paddingM,
            children: [
              for (int i = 0; i < hand.length; i++)
                RoundCard(
                  key: Key('thirtyOne.card$i'),
                  card: hand[i],
                  height: _largeCardHeight,
                  isDimmed: mustDiscard && !game.canDiscard(i),
                  onTap: mustDiscard && game.canDiscard(i)
                      ? () => game.discard(i)
                      : null,
                ),
            ],
          ),
          TextLabel(localizations.handPoints(game.pointsOf(seat))),
        ],
      ),
    );
  }

  /// Builds a pile with its [name]; [card] is its top card when that is open.
  Widget _buildPile({
    required Key key,
    required String name,
    required String? card,
    required bool isEmpty,
    required VoidCallback onTap,
  }) {
    final bool canDraw = canAct && game.phase == ThirtyOnePhase.draw;
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        if (isEmpty)
          Container(
            key: key,
            width: RoundCard.widthFor(_pileCardHeight),
            height: _pileCardHeight,
            decoration: BoxDecoration(
              border: Border.all(
                color: AppTheme.paintFaded,
                width: ConstLayout.strokeM,
              ),
              borderRadius: BorderRadius.circular(ConstLayout.radiusS),
            ),
          )
        else
          RoundCard(
            key: key,
            card: card,
            height: _pileCardHeight,
            isDimmed: !canDraw,
            onTap: canDraw ? onTap : null,
          ),
        TextBody(name, color: TextColor.accent),
      ],
    );
  }

  /// Builds the tile of the player at [index], with the lives they have left.
  Widget _buildSeat(
    int index,
    double cardHeight,
    AppLocalizations localizations,
  ) {
    final int lives = game.lives[index];
    return SeatTile(
      key: Key('tableGame.seat$index'),
      name: seatName(index, localizations),
      score: lives > 0
          ? Semantics(
              label: localizations.livesCount(lives),
              child: Row(
                children: [
                  for (int i = 0; i < lives; i++)
                    const Icon(Icons.favorite, size: ConstLayout.iconXS),
                ],
              ),
            )
          : TextBody(
              game.isIn(index)
                  ? localizations.lastChance
                  : localizations.statusOut,
            ),
      // Everyone's cards are open once the round is over.
      cards: [
        for (final String card in game.hands[index])
          RoundCard(card: game.isRoundOver ? card : null, height: cardHeight),
      ],
      cardHeight: cardHeight,
      note: _note(index, localizations),
      isNoteBad: game.livesLost[index] > 0,
      isActing: index == game.actingIndex && !game.isRoundOver,
      isOut: !game.isIn(index),
      onTap: seatTap(index),
    );
  }

  /// What to do next, or what the others wait for.
  String _instruction(AppLocalizations localizations) {
    if (game.isRoundOver) {
      return '';
    }
    if (!canAct) {
      return _waitingFor(localizations);
    }
    if (game.phase == ThirtyOnePhase.discard) {
      return localizations.guideDiscard;
    }
    return game.canKnock
        ? localizations.guideDrawOrKnock
        : localizations.guideLastTurn(game.names[game.knockerIndex]);
  }

  /// What the others wait for the acting player to do.
  String _waitingFor(AppLocalizations localizations) {
    if (game.phase == ThirtyOnePhase.discard) {
      return localizations.waitingDiscard(actingName);
    }
    return game.canKnock
        ? localizations.waitingDrawOrKnock(actingName)
        : localizations.waitingLastTurn(actingName);
  }

  /// Points and lost lives after a round, or who knocked during it.
  String _note(int index, AppLocalizations localizations) {
    if (game.isRoundOver && game.hands[index].isNotEmpty) {
      final int lost = game.livesLost[index];
      final String points = '${game.pointsOf(index)}';
      return lost > 0 ? '$points (-${localizations.livesCount(lost)})' : points;
    }
    return index == game.knockerIndex ? localizations.statusKnocked : '';
  }
}
