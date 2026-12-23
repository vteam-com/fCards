import 'dart:math';

import 'package:cards/widgets/helpers/screen.dart';
import 'package:material_ui/material_ui.dart';

/// Scrolls [child] when it is taller than the screen, and centers it
/// vertically when it fits. Reaches the bottom edge, with [padding] plus the
/// home indicator inset at its end.
class CenteredScrollView extends StatelessWidget {
  /// Creates the view around [child].
  const CenteredScrollView({
    super.key,
    required this.child,
    this.padding = EdgeInsets.zero,
  });

  /// The content.
  final Widget child;

  /// Space around [child], before the home indicator inset is added.
  final EdgeInsets padding;

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (BuildContext _, BoxConstraints constraints) {
        final EdgeInsets inset = Screen.withBottomInset(context, padding);
        return SingleChildScrollView(
          padding: inset,
          child: ConstrainedBox(
            constraints: BoxConstraints(
              minHeight: max(0, constraints.maxHeight - inset.vertical),
            ),
            child: Center(child: child),
          ),
        );
      },
    );
  }
}
