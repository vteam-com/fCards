import 'package:cards/gen/l10n/app_localizations.dart';
import 'package:cards/models/app/app_theme.dart';
import 'package:cards/models/app/constants_layout.dart';
import 'package:cards/widgets/table/on_paint.dart';
import 'package:cards/widgets/text/app_text.dart';
import 'package:material_ui/material_ui.dart';

/// Shows a player's rank, name, and total score above their score column.
class PlayerHeader extends StatelessWidget {
  /// Creates an [PlayerHeader] widget.
  const PlayerHeader({
    super.key,
    required this.playerName,
    required this.isLeading,
    this.onLongPress,
    required this.rank,
    required this.numberOfPlayers,
    required this.totalScore,
  });

  /// Height of the player name display, shared by initials and long names.
  static const double _nameHeight = ConstLayout.sizeXL;

  /// Whether the header is filled with paint, for a player in the lead.
  final bool isLeading;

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
      child: Container(
        margin: const EdgeInsets.symmetric(horizontal: ConstLayout.strokeXS),
        padding: const EdgeInsets.all(ConstLayout.paddingS),
        decoration: BoxDecoration(
          color: isLeading ? AppTheme.paint : null,
          borderRadius: const BorderRadius.vertical(
            top: Radius.circular(ConstLayout.radiusM),
          ),
        ),
        child: OnPaint(
          isPainted: isLeading,
          child: Column(
            children: [
              TextBody(
                rank == numberOfPlayers
                    ? AppLocalizations.of(context).last
                    : '#$rank',
              ),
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
              FittedBox(
                fit: BoxFit.scaleDown,
                child: TextHero(
                  totalScore.toString(),
                  align: TextAlign.center,
                  color: TextColor.accent,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
