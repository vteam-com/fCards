import 'package:cards/gen/l10n/app_localizations.dart';
import 'package:cards/models/app/constants_layout.dart';
import 'package:cards/widgets/text/app_text.dart';
import 'package:material_ui/material_ui.dart';

/// Shows a player's rank, name, and total score above their score column.
class PlayerHeader extends StatelessWidget {
  /// Creates an [PlayerHeader] widget.
  const PlayerHeader({
    super.key,
    required this.playerName,
    this.onLongPress,
    required this.rank,
    required this.numberOfPlayers,
    required this.totalScore,
  });

  /// Spacing between column children
  static const double _columnSpacing = 8.0;

  /// Opacity for last place player
  static const double _lastPlaceOpacity = 0.5;

  /// Height of the player name display, shared by initials and long names.
  static const double _nameHeight = ConstLayout.sizeXL;

  /// Opacity for non-first place players
  static const double _nonFirstPlaceOpacity = 0.7;

  /// Height of the score display
  static const double _scoreHeight = 30.0;

  /// Selection color alpha value
  static const int _selectionColorAlpha = 150;

  /// Height of the winning position display
  static const double _winningPositionHeight = 24.0;

  /// The total number of players.
  final int numberOfPlayers;

  /// Called when the header is long-pressed.
  final VoidCallback? onLongPress;

  /// The name of the player.
  final String playerName;

  /// The rank of the player.
  final int rank;

  /// The total score of the player.
  final int totalScore;
  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onLongPress: onLongPress,
      // The button gives the header its look; only a long press acts on it.
      child: IgnorePointer(
        child: ElevatedButton(
          style: ElevatedButton.styleFrom(
            backgroundColor: _getScoreColor().withAlpha(_selectionColorAlpha),
          ),
          onPressed: () {},
          child: Column(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            crossAxisAlignment: CrossAxisAlignment.center,
            spacing: _columnSpacing,
            children: [
              //
              // Running place King,2,3,4,Last
              //
              SizedBox(
                height: _winningPositionHeight,
                child: Center(child: _buildWiningPosition(context)),
              ),

              //
              // Name of the Player
              //
              SizedBox(
                height: _nameHeight,
                width: double.infinity,
                child: FittedBox(
                  fit: BoxFit.scaleDown,
                  child: TextTitle(
                    playerName,
                    align: TextAlign.center,
                    maxLines: 1,
                    softWrap: false,
                  ),
                ),
              ),

              //
              // Score
              //
              SizedBox(
                height: _scoreHeight,
                child: FittedBox(
                  child: TextTitle(
                    totalScore.toString(),
                    align: TextAlign.center,
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  /// Builds the rank badge for first, last, or middle leaderboard positions.
  Widget _buildWiningPosition(BuildContext context) {
    if (rank == 1) {
      return const TextLabel('👑');
    } else if (rank == numberOfPlayers) {
      return Opacity(
        opacity: _lastPlaceOpacity,
        child: TextLabel(AppLocalizations.of(context).last),
      );
    } else {
      return Opacity(
        opacity: _nonFirstPlaceOpacity,
        child: TextLabel('#$rank'),
      );
    }
  }

  /// Returns a score color based on player rank.
  Color _getScoreColor() {
    if (rank == 1) {
      return Colors.green.shade300;
    } else if (rank == numberOfPlayers) {
      return Colors.red.shade300;
    } else {
      return Colors.orange.shade300;
    }
  }
}
