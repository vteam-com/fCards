import 'package:cards/gen/l10n/app_localizations.dart';
import 'package:cards/models/table_game/table_game.dart';
import 'package:material_ui/material_ui.dart';

/// What the table of every round game shows: one game, seen by one person.
abstract class TableGameView extends StatelessWidget {
  /// Creates the view of a table.
  const TableGameView({
    super.key,
    required this.ownIndex,
    required this.viewedIndex,
    required this.onSeatTap,
  });

  /// Called with the seat of a tapped tile that reacts to taps.
  final ValueChanged<int> onSeatTap;

  /// Seat of the person using this device, or null when they only watch.
  final int? ownIndex;

  /// Seat whose cards are shown large, or null when there is none.
  final int? viewedIndex;

  /// Whether this person makes the next move.
  bool get canAct => viewedIndex == game.actingIndex && !game.isRoundOver;

  /// The game being played.
  TableGame get game;

  /// Whether this person plays for somebody else.
  bool get isStandIn => viewedIndex != null && viewedIndex != ownIndex;

  /// Name on the tile at [index].
  String seatName(int index, AppLocalizations localizations) =>
      index == ownIndex ? localizations.you : game.names[index];

  /// What a tap on the tile at [index] does: play for the player whose turn
  /// it is, or return to one's own cards. Null when it does nothing.
  VoidCallback? seatTap(int index) {
    final bool isUseful =
        !game.isRoundOver &&
        index != viewedIndex &&
        (index == ownIndex || index == game.actingIndex);
    return isUseful ? () => onSeatTap(index) : null;
  }
}
