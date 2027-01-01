import 'package:cards/models/app/app_theme.dart';
import 'package:cards/models/app/constants_animation.dart';
import 'package:cards/models/app/constants_layout.dart';
import 'package:cards/widgets/table/on_paint.dart';
import 'package:material_ui/material_ui.dart';

/// A base widget for buttons painted on the table: a box (or a circle when
/// [isRound]) in a yellow line on slightly darker felt, with a ripple.
///
/// An [isOutlined] button has a worn line and no shade. A button without
/// [onTap] is disabled: grey, with its content dimmed.
class MyButton extends StatelessWidget {
  /// Creates a [MyButton].
  const MyButton({
    super.key,
    required this.onTap,
    required this.child,
    this.width,
    this.height,
    this.padding = EdgeInsets.zero,
    this.isRound = false,
    this.isOutlined = false,
    this.fillColor,
  });

  /// The widget displayed at the center of the button.
  final Widget child;

  /// Color inside the line, in place of the shade on the felt. Content on
  /// the yellow paint turns dark.
  final Color? fillColor;

  /// The height of the button.
  final double? height;

  /// Whether the button is only a worn line, for the less important choice.
  final bool isOutlined;

  /// Whether the button should be perfectly round (circular).
  final bool isRound;

  /// Called when the button is tapped.
  final VoidCallback? onTap;

  /// Padding around the button.
  final EdgeInsets padding;

  /// The width of the button.
  final double? width;

  @override
  Widget build(BuildContext context) {
    final bool isEnabled = onTap != null;
    final Color fill = _fill(isEnabled);
    final BorderSide line = BorderSide(
      color: isEnabled && !isOutlined ? AppTheme.paint : AppTheme.paintFaded,
      width: ConstLayout.strokeS,
    );
    final OutlinedBorder shape = isRound
        ? CircleBorder(side: line)
        : RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(ConstLayout.radiusM),
            side: line,
          );

    return Padding(
      padding: padding,
      child: SizedBox(
        width: width,
        height: height,
        child: Material(
          color: fill,
          shape: shape,
          clipBehavior: Clip.antiAlias,
          child: InkWell(
            enableFeedback: isEnabled,
            onTap: onTap,
            splashColor: AppTheme.paintFaded,
            highlightColor: AppTheme.paintFaded.withAlpha(ConstLayout.alphaM),
            customBorder: shape,
            // Labels that wrap stay centered line by line.
            child: Center(
              child: Opacity(
                opacity: isEnabled ? 1 : ConstAnimation.disabledOpacity,
                child: OnPaint(
                  isPainted: fill == AppTheme.paint,
                  child: DefaultTextStyle.merge(
                    textAlign: TextAlign.center,
                    child: child,
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }

  /// Color inside the line: grey when disabled and clear when outlined.
  Color _fill(bool isEnabled) {
    if (!isEnabled) {
      return AppTheme.buttonDisabled;
    }
    return isOutlined ? Colors.transparent : fillColor ?? AppTheme.feltShade;
  }
}
