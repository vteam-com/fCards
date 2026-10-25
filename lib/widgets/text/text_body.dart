import 'package:cards/models/app/text_shape.dart';
import 'package:cards/widgets/text/app_text_base.dart';

/// Text in the [TextShape.body] shape.
class TextBody extends AppText {
  /// Creates body text.
  const TextBody(
    super.text, {
    super.key,
    super.color,
    super.align,
    super.maxLines,
    super.overflow,
    super.softWrap,
  });

  @override
  TextShape get shape => TextShape.body;
}
