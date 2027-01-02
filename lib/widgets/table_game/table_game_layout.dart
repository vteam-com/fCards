import 'dart:math';

import 'package:cards/models/app/constants_layout.dart';
import 'package:cards/widgets/helpers/responsive_layout.dart';
import 'package:cards/widgets/helpers/screen.dart';
import 'package:cards/widgets/table_game/seat_tile.dart';
import 'package:material_ui/material_ui.dart';

/// Places everyone's tiles, the guide, the large hand and the buttons of a
/// round: above each other, or in two halves on a wide screen.
class TableGameLayout extends StatelessWidget {
  /// Creates the layout for [seatCount] players.
  const TableGameLayout({
    super.key,
    required this.seatCount,
    required this.buildSeat,
    required this.guide,
    required this.hand,
    required this.actions,
  });

  /// Tiles side by side.
  static const int _seatColumns = 2;

  /// Most of the height the tiles take before they scroll.
  static const double _seatsHeightFraction = 0.45;

  /// The buttons of the player's turn.
  final Widget actions;

  /// Builds the tile of the player at an index, with cards of a height.
  final Widget Function(int index, double cardHeight) buildSeat;

  /// Says whose turn it is and what to do.
  final Widget guide;

  /// The large cards; they take the space that is left.
  final Widget hand;

  /// Number of players.
  final int seatCount;
  @override
  Widget build(BuildContext context) {
    final bool isWide = ResponsiveLayout.of(context).prefersSideBySide;
    return Padding(
      padding: Screen.withBottomInset(
        context,
        const EdgeInsets.all(ConstLayout.paddingM),
      ),
      child: LayoutBuilder(
        builder: (BuildContext _, BoxConstraints constraints) {
          final double seatsHeight =
              constraints.maxHeight * (isWide ? 1 : _seatsHeightFraction);
          final Widget seats = SingleChildScrollView(
            child: _buildSeats(_cardHeight(seatsHeight)),
          );
          final Widget play = Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(
                maxWidth: ConstLayout.breakpointPhone,
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                spacing: ConstLayout.paddingM,
                children: [
                  guide,
                  Expanded(child: hand),
                  actions,
                ],
              ),
            ),
          );
          if (isWide) {
            return Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              spacing: ConstLayout.paddingXL,
              children: [
                Expanded(child: seats),
                Expanded(child: play),
              ],
            );
          }
          return Column(
            spacing: ConstLayout.paddingM,
            children: [
              ConstrainedBox(
                constraints: BoxConstraints(maxHeight: seatsHeight),
                child: seats,
              ),
              Expanded(child: play),
            ],
          );
        },
      ),
    );
  }

  /// Builds everyone's tiles in rows.
  Widget _buildSeats(double cardHeight) {
    return Column(
      spacing: ConstLayout.paddingM,
      children: [
        for (int first = 0; first < seatCount; first += _seatColumns)
          Row(
            spacing: ConstLayout.paddingM,
            children: [
              for (int i = first; i < first + _seatColumns; i++)
                Expanded(
                  child: i < seatCount
                      ? buildSeat(i, cardHeight)
                      : const SizedBox.shrink(),
                ),
            ],
          ),
      ],
    );
  }

  /// Height of the small cards that keeps all tiles within [height], as long
  /// as they stay readable.
  double _cardHeight(double height) {
    final int rows = (seatCount / _seatColumns).ceil();
    final double tile = height / max(1, rows) - ConstLayout.paddingM;
    return (tile - SeatTile.chromeHeight).clamp(
      ConstLayout.sizeL,
      ConstLayout.sizeXL,
    );
  }
}
