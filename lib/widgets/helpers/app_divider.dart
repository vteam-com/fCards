import 'package:cards/models/app/app_theme.dart';
import 'package:cards/models/app/constants_layout.dart';
import 'package:material_ui/material_ui.dart';

/// The app's one divider: a 1-point line in the muted text color, so it
/// stays visible on the table top, with the same space around it everywhere.
/// Use it instead of a raw [Divider].
class AppDivider extends StatelessWidget {
  /// Creates the divider.
  const AppDivider({super.key});

  @override
  Widget build(BuildContext context) {
    return Divider(
      height: ConstLayout.sizeL,
      thickness: ConstLayout.strokeXS,
      color: AppTheme.dividerColor,
    );
  }
}
