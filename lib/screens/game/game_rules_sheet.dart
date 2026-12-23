import 'package:cards/gen/l10n/app_localizations.dart';
import 'package:cards/models/app/constants_layout.dart';
import 'package:cards/models/game/game_styles.dart';
import 'package:cards/screens/game/game_style.dart';
import 'package:cards/widgets/helpers/app_bottom_sheet.dart';
import 'package:cards/widgets/text/app_text.dart';
import 'package:material_ui/material_ui.dart';

/// Shows the rules of [gameStyle] in a bottom sheet, so they stay one tap
/// away without taking room on the screen.
Future<void> showGameRulesSheet(BuildContext context, GameStyles gameStyle) {
  final AppLocalizations localizations = AppLocalizations.of(context);
  return showAppBottomSheet<void>(
    context: context,
    builder: (BuildContext _) => Padding(
      padding: const EdgeInsets.all(ConstLayout.paddingL),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: ConstLayout.sizeM,
        children: [
          TextTitle(localizations.gameRules, align: TextAlign.center),
          Flexible(
            child: SizedBox(
              height: ConstLayout.gameStyleWidgetHeight,
              child: GameStyle(style: gameStyle),
            ),
          ),
        ],
      ),
    ),
  );
}
