import 'package:cards/models/app/app_theme.dart';
import 'package:cards/models/app/constants_layout.dart';
import 'package:material_ui/material_ui.dart';

/// The walnut rail along the top of the card table: a strip of real wood
/// grain that repeats sideways, with its shadow on the felt below.
class WoodRail extends StatelessWidget {
  /// Creates the rail, which fills the space it is given.
  const WoodRail({super.key});

  @override
  Widget build(BuildContext context) {
    return const DecoratedBox(
      decoration: BoxDecoration(
        // Shows until the image is ready.
        color: AppTheme.rail,
        image: DecorationImage(
          image: AssetImage('assets/images/wood.webp'),
          // Keeps the grain its natural size, however tall the bar is.
          fit: BoxFit.none,
          alignment: Alignment.bottomLeft,
          repeat: ImageRepeat.repeat,
          scale: ConstLayout.woodTileScale,
        ),
        boxShadow: [
          // The rail stands above the felt and shades it.
          BoxShadow(
            color: Colors.black54,
            blurRadius: ConstLayout.sizeM,
            offset: Offset(0, ConstLayout.sizeS),
          ),
        ],
      ),
      child: DecoratedBox(
        decoration: BoxDecoration(
          gradient: AppTheme.railShade,
          border: Border(
            bottom: BorderSide(
              color: Colors.black54,
              width: ConstLayout.strokeM,
            ),
          ),
        ),
        child: SizedBox.expand(),
      ),
    );
  }
}
