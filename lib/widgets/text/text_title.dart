import 'package:cards/models/app/text_shape.dart';
import 'package:cards/widgets/text/app_text_base.dart';

/// Text in the [TextShape.title] shape.
class TextTitle extends AppText {
  /// Creates title text.
  const TextTitle(
    super.text, {
    super.key,
    super.color,
    super.align,
    super.maxLines,
    super.overflow,
    super.softWrap,
  });

  @override
  TextShape get shape => TextShape.title;
}
