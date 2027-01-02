import 'package:cards/models/app/app_theme.dart';
import 'package:cards/models/app/constants_layout.dart';
import 'package:cards/widgets/buttons/menu_button_content.dart';
import 'package:material_ui/material_ui.dart';

/// A full-width menu entry under a painted line, for choices that matter
/// less than the boxed ones of `MyButtonRectangle.menu`.
class MenuRow extends StatelessWidget {
  /// Creates the entry.
  const MenuRow({
    super.key,
    required this.icon,
    required this.label,
    required this.subLabel,
    required this.onTap,
  });

  /// Icon before the label.
  final IconData icon;

  /// Name of the entry.
  final String label;

  /// Called when the entry is tapped.
  final VoidCallback onTap;

  /// Smaller text under [label].
  final String subLabel;

  @override
  Widget build(BuildContext context) {
    return DecoratedBox(
      decoration: const BoxDecoration(
        border: Border(
          top: BorderSide(
            color: AppTheme.paintFaded,
            width: ConstLayout.strokeM,
          ),
        ),
      ),
      child: Material(
        type: MaterialType.transparency,
        child: InkWell(
          onTap: onTap,
          child: Padding(
            padding: const EdgeInsets.symmetric(
              horizontal: ConstLayout.paddingM,
              vertical: ConstLayout.paddingL,
            ),
            child: MenuButtonContent(
              icon: icon,
              label: label,
              subLabel: subLabel,
            ),
          ),
        ),
      ),
    );
  }
}
