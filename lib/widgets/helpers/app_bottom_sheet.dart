import 'package:cards/models/app/app_theme.dart';
import 'package:cards/models/app/constants_layout.dart';
import 'package:cards/widgets/table/felt_background.dart';
import 'package:material_ui/material_ui.dart';

/// Shows content in the app's shared dismissible bottom-sheet surface.
Future<T?> showAppBottomSheet<T>({
  required BuildContext context,
  required WidgetBuilder builder,
}) {
  const BorderRadius borderRadius = BorderRadius.vertical(
    top: Radius.circular(ConstLayout.radiusL),
  );
  return showModalBottomSheet<T>(
    context: context,
    backgroundColor: Colors.transparent,
    enableDrag: true,
    isDismissible: true,
    isScrollControlled: true,
    useSafeArea: false,
    // The sheet sits flush on the bottom edge; only its content stays above
    // the home indicator.
    builder: (BuildContext sheetContext) => SafeArea(
      top: false,
      bottom: false,
      child: Padding(
        padding: EdgeInsets.only(
          left: ConstLayout.paddingL,
          top: ConstLayout.paddingL,
          right: ConstLayout.paddingL,
          bottom: MediaQuery.viewInsetsOf(sheetContext).bottom,
        ),
        child: Align(
          alignment: Alignment.bottomCenter,
          child: ConstrainedBox(
            constraints: const BoxConstraints(
              maxWidth: ConstLayout.mainMenuMaxWidth,
            ),
            child: Container(
              clipBehavior: Clip.antiAlias,
              decoration: BoxDecoration(
                border: Border.all(
                  color: AppTheme.paint,
                  width: ConstLayout.strokeM,
                ),
                borderRadius: borderRadius,
              ),
              child: FeltBackground(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    _buildGrabber(),
                    Flexible(child: builder(sheetContext)),
                    SizedBox(height: MediaQuery.paddingOf(sheetContext).bottom),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    ),
  );
}

/// Builds the iOS-style handle that hints the sheet can be swiped away.
Widget _buildGrabber() {
  return Padding(
    padding: const EdgeInsets.only(top: ConstLayout.paddingS),
    child: Container(
      width: ConstLayout.sizeXL,
      height: ConstLayout.sizeS,
      decoration: BoxDecoration(
        color: AppTheme.paintFaded,
        borderRadius: const BorderRadius.all(
          Radius.circular(ConstLayout.radiusXS),
        ),
      ),
    ),
  );
}
