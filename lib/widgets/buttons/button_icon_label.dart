import 'package:cards/models/app/constants_layout.dart';
import 'package:cards/widgets/text/app_text.dart';
import 'package:material_ui/material_ui.dart';

/// The content of a button that shows an [icon] before its [label]. A long
/// label wraps onto a second line first, and only shrinks if two lines still
/// do not fit, so it stays readable in a narrow button.
class ButtonIconLabel extends StatelessWidget {
  /// Creates the icon and label.
  const ButtonIconLabel({super.key, required this.icon, required this.label});

  /// Icon shown before the label.
  final IconData icon;

  /// Text of the button.
  final String label;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: ConstLayout.paddingL),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.center,
        spacing: ConstLayout.sizeS,
        children: [
          Icon(icon, size: ConstLayout.iconS),
          Flexible(
            child: LayoutBuilder(
              builder: (BuildContext _, BoxConstraints constraints) =>
                  FittedBox(
                    fit: BoxFit.scaleDown,
                    child: ConstrainedBox(
                      constraints: BoxConstraints(
                        maxWidth: constraints.maxWidth,
                      ),
                      child: TextLabel(
                        label,
                        align: TextAlign.center,
                        maxLines: ConstLayout.buttonLabelMaxLines,
                      ),
                    ),
                  ),
            ),
          ),
        ],
      ),
    );
  }
}
