import 'package:cards/models/app/constants_layout.dart';
import 'package:cards/widgets/buttons/my_button_rectangle.dart';
import 'package:cards/widgets/text/app_text.dart';
import 'package:material_ui/material_ui.dart';

/// A button for a move, as wide as its place allows.
class TableGameButton extends StatelessWidget {
  /// Creates a button that says [label]; [isMain] marks the usual choice.
  const TableGameButton({
    super.key,
    required this.label,
    required this.isMain,
    required this.onTap,
  });

  /// Whether this is the main choice.
  final bool isMain;

  /// What the button does.
  final String label;

  /// Called when tapped; null disables the button.
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final Widget child = TextLabel(label);
    return isMain
        ? MyButtonRectangle.primary(
            onTap: onTap,
            width: double.infinity,
            height: ConstLayout.dialogButtonHeight,
            child: child,
          )
        : MyButtonRectangle(
            onTap: onTap,
            width: double.infinity,
            height: ConstLayout.dialogButtonHeight,
            child: child,
          );
  }
}
