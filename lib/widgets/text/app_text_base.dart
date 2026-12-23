import 'package:cards/models/app/text_shape.dart';
import 'package:material_ui/material_ui.dart';

/// Returns the style of [shape] in [color], for widgets that take a style
/// rather than a child, such as text fields, rich text and dropdowns.
TextStyle appTextStyle(
  BuildContext context,
  TextShape shape, {
  TextColor color = TextColor.normal,
}) {
  return shape.styleWith(color.resolve(Theme.of(context).colorScheme));
}

/// Base of the semantic text widgets: shows [text] in one [TextShape] and
/// one [TextColor]. Use [TextHero], [TextTitle], [TextSubtitle],
/// [TextLabel] or [TextBody] rather than a raw [Text] with a [TextStyle].
abstract class AppText extends StatelessWidget {
  /// Creates text in the shape of the subclass.
  const AppText(
    this.text, {
    super.key,
    this.color = TextColor.normal,
    this.align,
    this.maxLines,
    this.overflow,
    this.softWrap,
  });

  /// How the text is aligned; inherits the surrounding alignment when null.
  final TextAlign? align;

  /// Color of the text.
  final TextColor color;

  /// Maximum number of lines; unlimited when null.
  final int? maxLines;

  /// How overflowing text is shown.
  final TextOverflow? overflow;

  /// Whether the text wraps at the end of a line.
  final bool? softWrap;

  /// The text to show.
  final String text;
  @override
  Widget build(BuildContext context) {
    return Text(
      text,
      style: appTextStyle(context, shape, color: color),
      textAlign: align,
      maxLines: maxLines,
      overflow: overflow,
      softWrap: softWrap,
    );
  }

  /// Shape of the text, set by each subclass.
  TextShape get shape;
}
