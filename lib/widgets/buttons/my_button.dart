import 'package:cards/models/app/app_theme.dart';
import 'package:cards/models/app/constants_animation.dart';
import 'package:cards/models/app/constants_layout.dart';
import 'package:material_ui/material_ui.dart';

/// A base widget for glass-like buttons: a pill (or a circle when [isRound])
/// with a lightly transparent gradient, a thin white rim and a ripple.
///
/// An [isOutlined] button is a rim on a nearly clear fill. A button without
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
    this.gradientTop,
    this.gradientBottom,
  });

  /// The widget displayed at the center of the button.
  final Widget child;

  /// Custom gradient bottom color (overrides default).
  final Color? gradientBottom;

  /// Custom gradient top color (overrides default).
  final Color? gradientTop;

  /// The height of the button.
  final double? height;

  /// Whether the button is drawn as an outline on a nearly clear fill.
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
    final bool showOutline = isOutlined && isEnabled;
    // A stadium keeps fully rounded ends whatever the button's size.
    final BorderSide rim = BorderSide(
      color: Colors.white.withAlpha(
        showOutline ? ConstAnimation.buttonOutlineRimAlpha : ConstLayout.alphaM,
      ),
      width: showOutline ? ConstLayout.strokeXS : ConstLayout.strokeXXS,
    );
    final OutlinedBorder shape = isRound
        ? CircleBorder(side: rim)
        : StadiumBorder(side: rim);
    final LinearGradient backgroundGradient = _gradient(showOutline, isEnabled);

    return Padding(
      padding: padding,
      child: SizedBox(
        width: width,
        height: height,
        child: ClipPath(
          clipper: ShapeBorderClipper(shape: shape),
          clipBehavior: Clip.antiAlias,
          child: DecoratedBox(
            decoration: ShapeDecoration(
              shape: shape,
              gradient: backgroundGradient,
            ),
            child: Material(
              type: MaterialType.transparency,
              child: InkWell(
                enableFeedback: onTap != null,
                onTap: onTap,
                splashColor: Colors.white.withAlpha(ConstLayout.alphaL),
                highlightColor: Colors.white.withAlpha(ConstLayout.alphaL),
                customBorder: shape,
                // Labels that wrap stay centered line by line.
                child: Center(
                  child: Opacity(
                    opacity: isEnabled ? 1 : ConstAnimation.disabledOpacity,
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
      ),
    );
  }

  /// Background: solid grey when disabled, nearly clear when outlined, otherwise
  /// the button's colors, lightly transparent.
  LinearGradient _gradient(bool showOutline, bool isEnabled) {
    if (showOutline) {
      final Color clear = Colors.white.withAlpha(
        ConstAnimation.buttonOutlineFillAlpha,
      );
      return AppTheme.surfaceGradient(
        topColor: clear,
        bottomColor: clear,
        softenBottom: false,
      );
    }
    final Color top = isEnabled
        ? gradientTop ?? AppTheme.buttonGradientTop
        : AppTheme.buttonDisabledTop;
    final Color bottom = isEnabled
        ? gradientBottom ?? AppTheme.buttonGradientBottom
        : AppTheme.buttonDisabledBottom;
    // Disabled grey is solid so the table top cannot tint it.
    final int alpha = isEnabled
        ? ConstAnimation.buttonGradientAlpha
        : ConstLayout.alphaFull;
    return AppTheme.surfaceGradient(
      topColor: top.withAlpha(alpha),
      bottomColor: bottom.withAlpha(alpha),
      softenBottom: false,
    );
  }
}
