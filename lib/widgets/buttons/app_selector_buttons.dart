import 'package:cards/models/app/app_theme.dart';
import 'package:cards/models/app/constants_layout.dart';
import 'package:cards/widgets/table/on_paint.dart';
import 'package:cards/widgets/text/app_text.dart';
import 'package:material_ui/material_ui.dart';

/// One choice of an [AppSelectorButtons]: its [value], its [label], an
/// optional [icon], and an optional widget [key] (for tests).
typedef AppSelectorOption<T> = ({
  T value,
  String label,
  IconData? icon,
  Key? key,
});

/// A segmented control: one painted box split into equal segments, one per option,
/// with the [selected] one filled with paint. Tapping a segment calls [onSelected].
class AppSelectorButtons<T> extends StatelessWidget {
  /// Creates a selector over [options].
  const AppSelectorButtons({
    super.key,
    required this.options,
    required this.selected,
    required this.onSelected,
  });

  /// Called with the value of the tapped segment.
  final ValueChanged<T> onSelected;

  /// The choices, in display order.
  final List<AppSelectorOption<T>> options;

  /// The value of the segment shown as selected.
  final T selected;

  @override
  Widget build(BuildContext context) {
    return Container(
      height: ConstLayout.buttonHeight,
      clipBehavior: Clip.antiAlias,
      decoration: BoxDecoration(
        color: AppTheme.feltShade,
        borderRadius: BorderRadius.circular(ConstLayout.radiusM),
      ),
      foregroundDecoration: BoxDecoration(
        border: Border.all(color: AppTheme.paint, width: ConstLayout.strokeS),
        borderRadius: BorderRadius.circular(ConstLayout.radiusM),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          for (final AppSelectorOption<T> option in options)
            Expanded(child: _buildSegment(option, option.value == selected)),
        ],
      ),
    );
  }

  /// Builds one segment, filled with paint while [isSelected].
  Widget _buildSegment(AppSelectorOption<T> option, bool isSelected) {
    return Semantics(
      selected: isSelected,
      button: true,
      child: Material(
        key: option.key,
        type: MaterialType.transparency,
        child: InkWell(
          onTap: () => onSelected(option.value),
          child: AnimatedContainer(
            duration: const Duration(
              milliseconds: ConstLayout.animationDuration300,
            ),
            color: isSelected ? AppTheme.paint : Colors.transparent,
            padding: const EdgeInsets.symmetric(
              horizontal: ConstLayout.paddingS,
            ),
            alignment: Alignment.center,
            child: OnPaint(
              isPainted: isSelected,
              child: FittedBox(
                fit: BoxFit.scaleDown,
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  spacing: ConstLayout.sizeS,
                  children: [
                    if (option.icon != null)
                      Icon(option.icon, size: ConstLayout.textBody),
                    TextLabel(option.label),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
