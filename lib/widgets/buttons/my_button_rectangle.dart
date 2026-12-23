// ignore_for_file: deprecated_member_use

import 'package:cards/models/app/app_theme.dart';
import 'package:cards/models/app/constants_layout.dart';
import 'package:cards/widgets/buttons/my_button.dart';
import 'package:cards/widgets/text/app_text.dart';
import 'package:material_ui/material_ui.dart';

/// A pill-shaped glass-like button with a lightly transparent gradient, a
/// thin rim and a ripple on tap. The child widget is centered inside it.
class MyButtonRectangle extends MyButton {
  /// Creates a [MyButtonRectangle].
  ///
  /// [onTap] is called when the button is tapped.
  /// [child] is the widget displayed inside the button.
  /// [height] determines the height of the button (default is 44).
  /// [width] determines the width of the button (default is 200).
  /// [padding] adds padding around the button (default is [EdgeInsets.all(0)]).
  const MyButtonRectangle({
    super.key,
    required super.onTap,
    required super.child,
    super.height = ConstLayout.buttonHeight,
    super.width = ConstLayout.buttonWidth,
    super.padding,
  });

  /// Creates a primary semantic button (green, success-oriented).
  const MyButtonRectangle.primary({
    super.key,
    required super.onTap,
    required super.child,
    super.height = ConstLayout.buttonHeight,
    super.width = ConstLayout.buttonWidth,
    super.padding,
    super.gradientTop = AppTheme.buttonPrimaryTop,
    super.gradientBottom = AppTheme.buttonPrimaryBottom,
  }) : super();

  /// Creates a secondary button: an outline on a nearly clear fill, for the
  /// less important choice next to a primary one.
  const MyButtonRectangle.secondary({
    super.key,
    required super.onTap,
    required super.child,
    super.height = ConstLayout.buttonHeight,
    super.width = ConstLayout.buttonWidth,
    super.padding,
  }) : super(isOutlined: true);

  /// Creates an info semantic button (blue, informational).
  const MyButtonRectangle.info({
    super.key,
    required super.onTap,
    required super.child,
    super.height = ConstLayout.buttonHeight,
    super.width = ConstLayout.buttonWidth,
    super.padding,
    super.gradientTop = AppTheme.buttonInfoTop,
    super.gradientBottom = AppTheme.buttonInfoBottom,
  }) : super();

  /// Creates a warning semantic button (orange, caution-oriented).
  const MyButtonRectangle.warning({
    super.key,
    required super.onTap,
    required super.child,
    super.height = ConstLayout.buttonHeight,
    super.width = ConstLayout.buttonWidth,
    super.padding,
    super.gradientTop = AppTheme.buttonWarningTop,
    super.gradientBottom = AppTheme.buttonWarningBottom,
  }) : super();

  /// Creates a danger semantic button (red, destructive-oriented).
  const MyButtonRectangle.danger({
    super.key,
    required super.onTap,
    required super.child,
    super.height = ConstLayout.buttonHeight,
    super.width = ConstLayout.buttonWidth,
    super.padding,
    super.gradientTop = AppTheme.buttonDangerTop,
    super.gradientBottom = AppTheme.buttonDangerBottom,
  }) : super();

  /// Creates a full-width menu button with a leading [icon] (or a custom
  /// [leading] widget, such as a preview), a [label], and an optional
  /// [subLabel] shown below the label in a smaller font.
  ///
  /// A trailing chevron shows that it opens another screen; set
  /// [showChevron] to false for a menu entry that performs an action.
  factory MyButtonRectangle.menu({
    Key? key,
    IconData? icon,
    Widget? leading,
    required String label,
    String? subLabel,
    required VoidCallback onTap,
    bool showChevron = true,
  }) {
    assert(icon != null || leading != null);
    return MyButtonRectangle(
      key: key,
      onTap: onTap,
      width: double.infinity,
      height: ConstLayout.mainMenuButtonHeight,
      child: Builder(
        builder: (BuildContext context) {
          final ColorScheme colorScheme = Theme.of(context).colorScheme;
          // Wide side padding keeps the icon and chevron off the pill's ends.
          return Padding(
            padding: const EdgeInsets.symmetric(
              horizontal: ConstLayout.paddingXL,
            ),
            child: Row(
              spacing: ConstLayout.sizeM,
              children: [
                leading ??
                    Icon(
                      icon,
                      size: ConstLayout.iconM,
                      color: colorScheme.secondary,
                    ),
                Expanded(
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    mainAxisSize: MainAxisSize.min,
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      // One line for the label, two for the sub-label, so
                      // long translations never outgrow the button.
                      FittedBox(
                        fit: BoxFit.scaleDown,
                        alignment: Alignment.centerLeft,
                        child: TextTitle(label, align: TextAlign.start),
                      ),
                      if (subLabel != null)
                        TextBody(
                          subLabel,
                          color: TextColor.muted,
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
                    color: TextColor.muted.resolve(colorScheme),
                  ),
              ],
            ),
          );
        },
      ),
    );
  }
}
