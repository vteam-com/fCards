// ignore_for_file: deprecated_member_use

import 'package:cards/models/app/app_theme.dart';
import 'package:cards/models/app/constants_layout.dart';
import 'package:cards/widgets/buttons/menu_button_content.dart';
import 'package:cards/widgets/buttons/my_button.dart';
import 'package:cards/widgets/text/app_text.dart';
import 'package:material_ui/material_ui.dart';

/// A rectangular button painted on the table, with a ripple on tap. The child
/// widget is centered inside it.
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

  /// Creates a primary button filled with yellow paint, for the main choice.
  const MyButtonRectangle.primary({
    super.key,
    required super.onTap,
    required super.child,
    super.height = ConstLayout.buttonHeight,
    super.width = ConstLayout.buttonWidth,
    super.padding,
    super.fillColor = AppTheme.buttonPrimary,
  }) : super();

  /// Creates a secondary button: only a worn line, for the less important
  /// choice next to a primary one.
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
    super.fillColor = AppTheme.buttonInfo,
  }) : super();

  /// Creates a warning semantic button (orange, caution-oriented).
  const MyButtonRectangle.warning({
    super.key,
    required super.onTap,
    required super.child,
    super.height = ConstLayout.buttonHeight,
    super.width = ConstLayout.buttonWidth,
    super.padding,
    super.fillColor = AppTheme.buttonWarning,
  }) : super();

  /// Creates a danger semantic button (red, destructive-oriented).
  const MyButtonRectangle.danger({
    super.key,
    required super.onTap,
    required super.child,
    super.height = ConstLayout.buttonHeight,
    super.width = ConstLayout.buttonWidth,
    super.padding,
    super.fillColor = AppTheme.buttonDanger,
  }) : super();

  /// Creates a full-width menu button, a double-lined box like a betting
  /// area, with a leading [icon] (or a custom [leading] widget, such as a
  /// preview), a [label], and an optional [subLabel] under the label.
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
    return MyButtonRectangle(
      key: key,
      onTap: onTap,
      width: double.infinity,
      height: ConstLayout.mainMenuButtonHeight,
      child: Container(
        height: double.infinity,
        margin: const EdgeInsets.all(ConstLayout.paddingXS),
        padding: const EdgeInsets.symmetric(horizontal: ConstLayout.paddingL),
        decoration: BoxDecoration(
          border: Border.all(
            color: AppTheme.paint,
            width: ConstLayout.strokeXS,
          ),
          borderRadius: BorderRadius.circular(ConstLayout.radiusM),
        ),
        child: MenuButtonContent(
          icon: icon,
          leading: leading,
          label: label,
          labelColor: TextColor.accent,
          subLabel: subLabel,
          showChevron: showChevron,
        ),
      ),
    );
  }
}
