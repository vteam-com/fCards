import 'package:cards/models/app/constants_layout.dart';
import 'package:cards/widgets/text/app_text.dart';
import 'package:material_ui/material_ui.dart';

/// What a menu entry shows: [leading], a [label] over an optional
/// [subLabel], and a chevron when it opens another screen.
class MenuButtonContent extends StatelessWidget {
  /// Creates the content, with an [icon] or a custom [leading] widget.
  const MenuButtonContent({
    super.key,
    this.icon,
    this.leading,
    required this.label,
    this.labelColor = TextColor.normal,
    this.subLabel,
    this.showChevron = true,
  }) : assert(icon != null || leading != null);

  /// Icon before the label, unless [leading] is given.
  final IconData? icon;

  /// Name of the entry.
  final String label;

  /// Color of [label].
  final TextColor labelColor;

  /// Widget before the label in place of [icon], such as a preview.
  final Widget? leading;

  /// Whether a chevron shows that the entry opens another screen.
  final bool showChevron;

  /// Smaller text under [label].
  final String? subLabel;

  @override
  Widget build(BuildContext context) {
    final ColorScheme colorScheme = Theme.of(context).colorScheme;
    final String? subLabel = this.subLabel;
    return Row(
      spacing: ConstLayout.sizeM,
      children: [
        leading ??
            Icon(icon, size: ConstLayout.iconM, color: colorScheme.secondary),
        Expanded(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // One line for the label, two for the sub-label, so long
              // translations never outgrow the button.
              FittedBox(
                fit: BoxFit.scaleDown,
                alignment: Alignment.centerLeft,
                child: TextTitle(
                  label,
                  align: TextAlign.start,
                  color: labelColor,
                ),
              ),
              if (subLabel != null)
                TextBody(
                  subLabel,
                  align: TextAlign.start,
                  maxLines: ConstLayout.menuSubLabelMaxLines,
                  overflow: TextOverflow.ellipsis,
                ),
            ],
          ),
        ),
        // Like iOS, a chevron marks a choice that opens another screen.
        if (showChevron)
          Icon(
            Icons.chevron_right,
            size: ConstLayout.iconS,
            color: colorScheme.secondary,
          ),
      ],
    );
  }
}
