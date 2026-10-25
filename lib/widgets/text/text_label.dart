import 'package:cards/models/app/text_shape.dart';
import 'package:cards/widgets/text/app_text_base.dart';

/// Text in the [TextShape.label] shape.
class TextLabel extends AppText {
  /// Creates label text.
  const TextLabel(
    super.text, {
    super.key,
    super.color,
    super.align,
    super.maxLines,
    super.overflow,
    super.softWrap,
  });

  @override
  TextShape get shape => TextShape.label;
}
