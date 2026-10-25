import 'package:cards/models/app/text_shape.dart';
import 'package:cards/widgets/text/app_text_base.dart';

/// Text in the [TextShape.subtitle] shape.
class TextSubtitle extends AppText {
  /// Creates subtitle text.
  const TextSubtitle(
    super.text, {
    super.key,
    super.color,
    super.align,
    super.maxLines,
    super.overflow,
    super.softWrap,
  });

  @override
  TextShape get shape => TextShape.subtitle;
}
