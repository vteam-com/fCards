import 'package:cards/models/app/app_theme.dart';
import 'package:cards/models/app/constants_layout.dart';
import 'package:material_ui/material_ui.dart';

/// The green felt of the card table: a small woven image repeated over the
/// whole area, lit in the middle and darker at the edges.
class FeltBackground extends StatelessWidget {
  /// Creates the felt, with [child] lying on it.
  const FeltBackground({super.key, this.child});

  /// Where between its center and its rim the light has faded.
  static const double _lightFadeStop = 0.6;

  /// How far the light reaches, as a fraction of the shortest side.
  static const double _lightRadius = 1.3;

  /// What lies on the felt.
  final Widget? child;
  @override
  Widget build(BuildContext context) {
    return DecoratedBox(
      decoration: const BoxDecoration(
        color: AppTheme.felt,
        image: DecorationImage(
          image: AssetImage('assets/images/felt.webp'),
          repeat: ImageRepeat.repeat,
          scale: ConstLayout.feltTileScale,
        ),
      ),
      child: DecoratedBox(
        decoration: const BoxDecoration(
          gradient: RadialGradient(
            radius: _lightRadius,
            colors: [AppTheme.feltLight, Colors.transparent, AppTheme.feltEdge],
            stops: [0, _lightFadeStop, 1],
          ),
        ),
        child: child,
      ),
    );
  }
}
