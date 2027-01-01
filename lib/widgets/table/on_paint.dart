import 'package:cards/models/app/app_theme.dart';
import 'package:material_ui/material_ui.dart';

/// Gives [child] text and icon colors that read on a patch of yellow paint,
/// while [isPainted] is true.
class OnPaint extends StatelessWidget {
  /// Creates the wrapper.
  const OnPaint({super.key, this.isPainted = true, required this.child});

  /// What lies on the paint.
  final Widget child;

  /// Whether there is paint under [child] at all.
  final bool isPainted;

  @override
  Widget build(BuildContext context) {
    if (!isPainted) {
      return child;
    }
    return Theme(
      data: AppTheme.onPaintTheme(Theme.of(context)),
      child: IconTheme.merge(
        data: const IconThemeData(color: AppTheme.onPaint),
        child: child,
      ),
    );
  }
}
