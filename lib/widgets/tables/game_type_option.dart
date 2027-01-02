import 'package:cards/gen/l10n/app_localizations.dart';
import 'package:cards/models/app/app_theme.dart';
import 'package:cards/models/app/constants_layout.dart';
import 'package:cards/models/card/card_model.dart';
import 'package:cards/models/game/game_styles.dart';
import 'package:cards/models/table_game/flip7_card.dart';
import 'package:cards/widgets/buttons/my_button_rectangle.dart';
import 'package:cards/widgets/tables/table_summary.dart';
import 'package:material_ui/material_ui.dart';

const double _miniCardWidth = ConstLayout.sizeM;
const double _miniCardHeight = ConstLayout.sizeL;
const double _miniCardSpacing = ConstLayout.sizeXS;

/// Rows the seven cards of Flip 7 are shown in.
const int _flip7Rows = 2;

/// Width of the widest preview (Skyjo's columns), shared by every option.
const double _previewSlotWidth =
    CardModel.skyjoColumns * (_miniCardWidth + _miniCardSpacing) -
    _miniCardSpacing;

/// Game type choice with a miniature preview of its cards; tapping it
/// picks the game.
class GameTypeOption extends StatelessWidget {
  /// Creates the option for [gameType].
  const GameTypeOption({
    super.key,
    required this.gameType,
    required this.onTap,
  });

  /// Game type this option picks.
  final GameStyles gameType;

  /// Called when the option is tapped.
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final AppLocalizations localizations = AppLocalizations.of(context);
    return MyButtonRectangle.menu(
      key: Key('gameType.${gameType.name}'),
      leading: _buildPreview(Theme.of(context).colorScheme),
      label: gameType == GameStyles.frenchCards9
          ? localizations.golf9CardsFull
          : gameTypeLabel(gameType, localizations),
      subLabel: switch (gameType) {
        GameStyles.flip7 => localizations.flip7Hint,
        GameStyles.thirtyOne => localizations.thirtyOneHint,
        _ => localizations.columnsByRows(_columns, _rows),
      },
      onTap: onTap,
    );
  }

  /// Builds a miniature grid mirroring the game's card layout.
  Widget _buildPreview(ColorScheme colorScheme) {
    final Color fill = AppTheme.feltShade;
    // Yellow like the icons of the other menu buttons; sized for the widest
    // grid so every option's label lines up.
    final Color border = colorScheme.secondary;
    return SizedBox(
      width: _previewSlotWidth,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        spacing: _miniCardSpacing,
        children: [
          for (int row = 0; row < _rows; row++)
            Row(
              mainAxisSize: MainAxisSize.min,
              spacing: _miniCardSpacing,
              children: [
                for (
                  int column = 0;
                  column < _columns && row * _columns + column < _cardCount;
                  column++
                )
                  Container(
                    width: _miniCardWidth,
                    height: _miniCardHeight,
                    decoration: BoxDecoration(
                      color: fill,
                      borderRadius: BorderRadius.circular(ConstLayout.radiusXS),
                      border: Border.all(
                        color: border,
                        width: ConstLayout.strokeS,
                      ),
                    ),
                  ),
              ],
            ),
        ],
      ),
    );
  }

  /// Cards in the preview; seven for Flip 7, or else a full grid.
  int get _cardCount =>
      gameType == GameStyles.flip7 ? Flip7Card.numbersToWin : _columns * _rows;

  int get _columns => switch (gameType) {
    GameStyles.skyjo || GameStyles.flip7 => CardModel.skyjoColumns,
    _ => CardModel.standardColumns,
  };

  int get _rows => switch (gameType) {
    GameStyles.skyjo => CardModel.skyjoRows,
    GameStyles.frenchCards9 => CardModel.standardRows,
    GameStyles.flip7 => _flip7Rows,
    GameStyles.thirtyOne => 1,
  };
}
