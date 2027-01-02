import 'package:cards/models/app/app_theme.dart';
import 'package:cards/models/app/constants_layout.dart';
import 'package:cards/widgets/helpers/input_keyboard.dart';
import 'package:cards/widgets/text/app_text.dart';
import 'package:material_ui/material_ui.dart';

/// A reusable widget for creating a text input field.
///
/// This widget can include a label, a text field, and a trailing widget (e.g., an
/// icon button). It is used for both the room name and player name input fields.
/// Displays the [InputKeyboard.alpha] virtual keyboard below when [showKeyboard] is true.
class EditBox extends StatefulWidget {
  /// Creates an [EditBox] widget.
  ///
  /// [label] is the text to display as the label for the input field (optional).
  /// [controller] is the text editing controller for the text field.
  /// [onSubmitted] is the callback function to execute when the text field is submitted.
  /// [errorStatus] is the error text to display (currently unused).
  /// [rightSideChild] is the widget to display on the right side of the input field.
  /// [prefixIcon] is an optional icon to display at the beginning of the text field.
  /// [onChanged] is an optional callback function called when the text changes.
  const EditBox({
    super.key,
    this.label,
    required this.controller,
    required this.onSubmitted,
    required this.rightSideChild,
    this.prefixIcon,
    this.onChanged,
    this.showKeyboard = true,
    this.autofocus = false,
    this.hint,
  }) : errorStatus = '';

  /// Whether the field takes focus, opening the keyboard, when shown.
  final bool autofocus;

  /// The text editing controller for the text field.
  final TextEditingController controller;

  /// The error text to display (currently unused).
  final String errorStatus;

  /// Share of the row the text field gets for each share of the label.
  static const int fieldFlex = 2;

  /// Placeholder shown in the empty field.
  final String? hint;

  /// The text to display as the label for the input field.
  final String? label;

  /// Optional callback function called when the text changes.
  final Function(String)? onChanged;

  /// The callback function to execute when the text field is submitted.
  final Function() onSubmitted;

  /// An optional icon to display at the beginning of the text field.
  final Widget? prefixIcon;

  /// The widget to display on the right side of the input field.
  final Widget? rightSideChild;

  /// Whether to show the virtual alpha keyboard below the input field.
  ///
  /// Defaults to `true`. Set to `false` for contexts where a native keyboard
  /// or no keyboard is preferred (e.g., search boxes in constrained layouts).
  final bool showKeyboard;
  @override
  State<EditBox> createState() => _EditBoxState();
}

class _EditBoxState extends State<EditBox> {
  late final FocusNode _focusNode;
  @override
  void initState() {
    super.initState();
    _focusNode = FocusNode();
  }

  @override
  void dispose() {
    _focusNode.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(
          width: ConstLayout.startGameScreenMaxWidth,
          padding: const EdgeInsets.all(ConstLayout.paddingM),
          decoration: BoxDecoration(
            color: AppTheme.panelInputZone,
            border: Border.all(
              color: AppTheme.paintFaded,
              width: ConstLayout.strokeS,
            ),
            borderRadius: BorderRadius.circular(ConstLayout.radiusM),
          ),
          child: Row(
            spacing: ConstLayout.sizeM,
            children: [
              // A long label shrinks so the field always keeps room to type.
              if (widget.label != null)
                Flexible(
                  child: FittedBox(
                    fit: BoxFit.scaleDown,
                    child: TextTitle(widget.label!),
                  ),
                ),
              Expanded(
                flex: EditBox.fieldFlex,
                child: TextField(
                  focusNode: _focusNode,
                  autofocus: widget.autofocus,
                  controller: widget.controller,
                  onEditingComplete: widget.onSubmitted,
                  onSubmitted: (_) {
                    widget.onSubmitted();
                  },
                  onChanged: (String text) {
                    final String uppercaseText = text.toUpperCase();
                    widget.controller.value = widget.controller.value.copyWith(
                      text: uppercaseText,
                      selection: TextSelection.collapsed(
                        offset: uppercaseText.length,
                      ),
                      composing: TextRange.empty,
                    );
                    widget.onChanged?.call(uppercaseText);
                  },
                  style: appTextStyle(
                    context,
                    TextShape.title,
                    color: TextColor.accent,
                  ),
                  decoration: InputDecoration(
                    hintText: widget.hint,
                    prefixIcon: widget.prefixIcon,
                    border: InputBorder.none,
                    enabledBorder: InputBorder.none,
                    focusedBorder: InputBorder.none,
                    contentPadding: const EdgeInsets.symmetric(
                      horizontal: ConstLayout.paddingS,
                      vertical: ConstLayout.paddingXS,
                    ),
                  ),
                ),
              ),
              ?widget.rightSideChild,
            ],
          ),
        ),
        if (widget.showKeyboard)
          InputKeyboard.alpha(onKeyPressed: _handleVirtualKey),
      ],
    );
  }

  /// Handles a key press from the virtual [InputKeyboard.alpha].
  ///
  /// Appends letters and spaces to the controller, or removes the last
  /// character when [keyBackspace] is pressed. Fires [EditBox.onChanged]
  /// and retains focus on the text field.
  void _handleVirtualKey(String key) {
    final String current = widget.controller.text;
    final String updated;
    if (key == keyBackspace) {
      updated = current.isEmpty
          ? current
          : current.substring(0, current.length - 1);
    } else {
      updated = current + key;
    }
    final String uppercased = updated.toUpperCase();
    widget.controller.value = widget.controller.value.copyWith(
      text: uppercased,
      selection: TextSelection.collapsed(offset: uppercased.length),
      composing: TextRange.empty,
    );
    widget.onChanged?.call(uppercased);
    // Keep focus on the text field so the keyboard stays visible
    _focusNode.requestFocus();
  }
}
