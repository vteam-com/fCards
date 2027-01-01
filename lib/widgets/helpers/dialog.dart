import 'package:cards/gen/l10n/app_localizations.dart';
import 'package:cards/models/app/constants_layout.dart';
import 'package:cards/widgets/buttons/my_button_rectangle.dart';
import 'package:cards/widgets/text/app_text.dart';
import 'package:material_ui/material_ui.dart';

/// Displays a custom dialog with a title, content, and optional buttons.
///
/// This function creates an [AlertDialog] with the provided [title], [content], and
/// [buttons]. If no [buttons] are provided, a default "Ok" button is added that
/// dismisses the dialog.
///
/// The [context] parameter is required and is used to display the dialog.
///
/// Example usage:
///
/// myDialog(
///   context: context,
///   title: 'My Dialog',
///   content: Text('This is the content of the dialog.'),
///   buttons: [
///     ElevatedButton(
///       onPressed: () {
///         // Handle button press
///       },
///       child: Text('Cancel'),
///     ),
///     ElevatedButton(
///       onPressed: () {
///         // Handle button press
///       },
///       child: Text('OK'),
///     ),
///   ],
/// );
///
void myDialog({
  required BuildContext context,
  required String title,
  required Widget content,
  List<Widget> buttons = const [],
}) {
  if (buttons.isEmpty) {
    final AppLocalizations localizations = AppLocalizations.of(context);
    buttons = [
      MyButtonRectangle(
        width: ConstLayout.dialogButtonWidth,
        height: ConstLayout.dialogButtonHeight,
        onTap: () {
          Navigator.of(context).pop();
        },
        // Use "Confirm" as default OK button
        child: TextLabel(localizations.confirm),
      ),
    ];
  }
  showDialog(
    context: context,
    builder: (BuildContext _) {
      return AlertDialog(
        title: TextTitle(title, align: TextAlign.center),
        content: content,
        actions: buttons,
        actionsOverflowButtonSpacing: ConstLayout.sizeM,
      );
    },
  );
}
