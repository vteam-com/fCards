import 'package:cards/widgets/text/app_text.dart';
import 'package:material_ui/material_ui.dart';

/// Circular avatar showing a profile photo, falling back to initials or icon.
///
/// Shared by every place that shows a user or player avatar so photo loading,
/// error handling, and fallback rendering stay consistent.
class PlayerAvatar extends StatelessWidget {
  /// Creates an avatar of the given [radius].
  const PlayerAvatar({
    super.key,
    required this.radius,
    this.photoUrl,
    this.initials,
    this.fallbackIcon,
    this.initialsShape = TextShape.label,
    this.backgroundColor,
    this.foregroundColor,
  });

  /// Circle fill color; defaults to the [CircleAvatar] theme color.
  final Color? backgroundColor;

  /// Icon shown when neither a photo nor initials are available.
  final IconData? fallbackIcon;

  /// Text and icon color; defaults to the [CircleAvatar] theme color.
  final Color? foregroundColor;

  /// Text shown when no photo is available or while it loads.
  final String? initials;

  /// Shape of [initials], drawn in [foregroundColor]; the text is always
  /// scaled down to fit the circle.
  final TextShape initialsShape;

  /// Profile photo URL; ignored when null or empty.
  final String? photoUrl;

  /// Circle radius.
  final double radius;
  @override
  Widget build(BuildContext context) {
    final String? url = photoUrl;
    final bool hasPhoto = url != null && url.isNotEmpty;
    final String? text = initials;

    return CircleAvatar(
      radius: radius,
      backgroundColor: backgroundColor,
      foregroundColor: foregroundColor,
      foregroundImage: hasPhoto ? NetworkImage(url) : null,
      onForegroundImageError: hasPhoto ? (_, _) {} : null,
      child: text != null && text.isNotEmpty
          ? FittedBox(
              fit: BoxFit.scaleDown,
              // Inherits the avatar's foreground color, which sits on the
              // avatar fill rather than on the table top.
              child: Builder(
                builder: (BuildContext context) => Text(
                  text,
                  style: initialsShape.styleWith(
                    foregroundColor ??
                        DefaultTextStyle.of(context).style.color ??
                        Theme.of(context).colorScheme.onSurface,
                  ),
                ),
              ),
            )
          : fallbackIcon == null
          ? null
          : Icon(fallbackIcon),
    );
  }
}
