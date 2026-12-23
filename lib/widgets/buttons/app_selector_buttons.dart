import 'package:cards/models/app/app_theme.dart';
import 'package:cards/models/app/constants_animation.dart';
import 'package:cards/models/app/constants_layout.dart';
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

/// A segmented control: one pill split into equal segments, one per option,
/// with the [selected] one filled. Tapping a segment calls [onSelected].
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
      padding: const EdgeInsets.all(ConstLayout.paddingXS),
      decoration: ShapeDecoration(
        color: Colors.black.withAlpha(ConstLayout.alphaM),
        shape: StadiumBorder(
          side: BorderSide(
            color: Colors.white.withAlpha(ConstAnimation.buttonOutlineRimAlpha),
            width: ConstLayout.strokeXS,
          ),
        ),
      ),
      child: Row(
        children: [
          for (final AppSelectorOption<T> option in options)
            Expanded(child: _buildSegment(option, option.value == selected)),
        ],
      ),
    );
  }

  /// Builds one segment, filled with the primary color while [isSelected].
  Widget _buildSegment(AppSelectorOption<T> option, bool isSelected) {
    final TextColor color = isSelected ? TextColor.normal : TextColor.muted;
    return Semantics(
      selected: isSelected,
      button: true,
      child: Material(
        key: option.key,
        type: MaterialType.transparency,
        child: InkWell(
          customBorder: const StadiumBorder(),
          onTap: () => onSelected(option.value),
          child: AnimatedContainer(
            duration: const Duration(
              milliseconds: ConstLayout.animationDuration300,
            ),
            decoration: ShapeDecoration(
              shape: const StadiumBorder(),
              color: isSelected ? AppTheme.buttonPrimaryTop : null,
            ),
            padding: const EdgeInsets.symmetric(
              horizontal: ConstLayout.paddingS,
            ),
            alignment: Alignment.center,
            child: FittedBox(
              fit: BoxFit.scaleDown,
              child: Builder(
                builder: (BuildContext context) => Row(
                  mainAxisSize: MainAxisSize.min,
                  spacing: ConstLayout.sizeS,
                  children: [
                    if (option.icon != null)
                      Icon(
                        option.icon,
                        size: ConstLayout.iconXS,
                        color: color.resolve(Theme.of(context).colorScheme),
                      ),
                    TextLabel(option.label, color: color),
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
