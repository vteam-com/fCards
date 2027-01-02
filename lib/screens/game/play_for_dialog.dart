import 'package:cards/gen/l10n/app_localizations.dart';
import 'package:cards/models/app/constants_layout.dart';
import 'package:cards/widgets/buttons/my_button_rectangle.dart';
import 'package:cards/widgets/text/app_text.dart';
import 'package:material_ui/material_ui.dart';

/// Asks whether to play the current turn for [playerName], so that nobody
/// does it by an accidental tap. Returns true when confirmed.
Future<bool> confirmPlayFor(BuildContext context, String playerName) async {
  final AppLocalizations localizations = AppLocalizations.of(context);
  final bool? isConfirmed = await showDialog<bool>(
    context: context,
    builder: (BuildContext dialogContext) => AlertDialog(
      title: TextTitle(
        localizations.playForTitle(playerName),
        align: TextAlign.center,
      ),
      content: TextBody(localizations.playForHint),
      actionsAlignment: MainAxisAlignment.center,
      actionsOverflowButtonSpacing: ConstLayout.sizeM,
      actions: [
        MyButtonRectangle.secondary(
          width: ConstLayout.dialogButtonWidth,
          height: ConstLayout.dialogButtonHeight,
          onTap: () => Navigator.of(dialogContext).pop(false),
          child: TextLabel(localizations.cancel),
        ),
        MyButtonRectangle.primary(
          key: const Key('playFor.confirm'),
          width: ConstLayout.dialogButtonWidth,
          height: ConstLayout.dialogButtonHeight,
          onTap: () => Navigator.of(dialogContext).pop(true),
          child: TextLabel(localizations.playForConfirm),
        ),
      ],
    ),
  );
  return isConfirmed ?? false;
}
