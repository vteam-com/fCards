import 'package:cards/models/app/app_theme.dart';
import 'package:cards/models/app/constants_layout.dart';
import 'package:material_ui/material_ui.dart';

/// A semi-transparent rounded panel that groups related content on the
/// table top, with a worn painted line around it.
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
        color: AppTheme.feltShade,
        borderRadius: BorderRadius.circular(ConstLayout.radiusM),
        border: Border.all(
          color: AppTheme.paintFaded,
          width: ConstLayout.strokeXS,
        ),
      ),
      child: child,
    );
  }
}
