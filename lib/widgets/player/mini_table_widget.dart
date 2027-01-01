import 'dart:math';

import 'package:cards/gen/l10n/app_localizations.dart';
import 'package:cards/models/app/app_theme.dart';
import 'package:cards/models/app/constants_animation.dart';
import 'package:cards/models/app/constants_layout.dart';
import 'package:cards/models/game/game_model.dart';
import 'package:cards/widgets/player/mini_player_tile.dart';
import 'package:material_ui/material_ui.dart';

/// Where the last changed card of a game sits.
typedef CardPosition = ({int playerIndex, int cardIndex});

/// Shows every player and their cards at once, so nobody has to scroll to
/// follow the game.
class MiniTableWidget extends StatelessWidget {
  /// Creates the mini table of [gameModel], at most [maxHeight] tall.
  const MiniTableWidget({
    super.key,
    required this.gameModel,
    required this.maxHeight,
    required this.viewedPlayerIndex,
    required this.ownPlayerIndex,
    required this.lastChangedCard,
    required this.onPlayerTap,
  });

  /// Most tiles side by side on a phone.
  static const int _maxColumns = 4;

  /// Rows the players split into once they no longer fit side by side.
  static const int _splitRows = 2;

  /// The game being played.
  final GameModel gameModel;

  /// The card that changed last, outlined in its tile.
  final CardPosition? lastChangedCard;

  /// Most height the table takes; cards shrink to stay within it.
  final double maxHeight;

  /// Called with the index of the player whose tile is tapped.
  final ValueChanged<int> onPlayerTap;

  /// Index of the person using this device, or null when they only watch.
  final int? ownPlayerIndex;

  /// Index of the player shown at full size.
  final int viewedPlayerIndex;
  @override
  Widget build(BuildContext context) {
    final int playerCount = gameModel.numPlayers;
    final int columns = playerCount <= _maxColumns
        ? max(1, playerCount)
        : min(_maxColumns, (playerCount / _splitRows).ceil());
    final int rows = (playerCount / columns).ceil();
    return Container(
      padding: const EdgeInsets.all(ConstLayout.paddingS),
      decoration: BoxDecoration(
        color: AppTheme.panelInputZone,
        borderRadius: BorderRadius.circular(ConstLayout.radiusM),
        border: Border.all(
          color: Colors.white.withValues(alpha: ConstAnimation.borderOpacity),
          width: ConstLayout.strokeXS,
        ),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        spacing: ConstLayout.paddingS,
        children: [
          for (int row = 0; row < rows; row++)
            _buildRow(context, row * columns, columns, _cardHeight(rows)),
        ],
      ),
    );
  }

  /// Builds the tiles of [columns] players starting at [firstIndex], leaving
  /// empty places so the last row lines up with the others.
  Widget _buildRow(
    BuildContext context,
    int firstIndex,
    int columns,
    double cardHeight,
  ) {
    return SizedBox(
      height: MiniPlayerTile.chromeHeight + cardHeight * CardModel.standardRows,
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: ConstLayout.paddingS,
        children: [
          for (int i = firstIndex; i < firstIndex + columns; i++)
            Expanded(
              child: i < gameModel.numPlayers
                  ? _buildTile(context, i, cardHeight)
                  : const SizedBox.shrink(),
            ),
        ],
      ),
    );
  }

  /// Builds the tile of the player at [index].
  Widget _buildTile(BuildContext context, int index, double cardHeight) {
    final PlayerModel player = gameModel.players[index];
    return MiniPlayerTile(
      key: Key('miniTable.player$index'),
      gameModel: gameModel,
      player: player,
      label: index == ownPlayerIndex
          ? AppLocalizations.of(context).you
          : player.name,
      cardHeight: cardHeight,
      isViewed: index == viewedPlayerIndex,
      highlightedCardIndex: lastChangedCard?.playerIndex == index
          ? lastChangedCard?.cardIndex
          : null,
      onTap: () => onPlayerTap(index),
    );
  }

  /// Height of each card that keeps [rows] rows of tiles within [maxHeight].
  double _cardHeight(int rows) {
    final double tileHeight = maxHeight / rows - ConstLayout.paddingM;
    final double available =
        (tileHeight - MiniPlayerTile.chromeHeight) / CardModel.standardRows;
    return available.clamp(ConstLayout.sizeM, ConstLayout.sizeXL);
  }
}
