import 'package:cards/models/app/constants_layout.dart';
import 'package:material_ui/material_ui.dart';

/// A semi-transparent rounded panel that groups related content on the
/// table top, with a thin white rim like the app's glass buttons.
class AppPanel extends StatelessWidget {
  /// Creates a panel around [child].
  const AppPanel({super.key, required this.child});

  /// Content of the panel.
  final Widget child;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(ConstLayout.paddingL),
      decoration: BoxDecoration(
        color: Colors.black.withAlpha(ConstLayout.alphaM),
        borderRadius: BorderRadius.circular(ConstLayout.radiusL),
        border: Border.all(
          color: Colors.white.withAlpha(ConstLayout.alphaH),
          width: ConstLayout.strokeXXS,
        ),
      ),
      child: child,
    );
  }
}
