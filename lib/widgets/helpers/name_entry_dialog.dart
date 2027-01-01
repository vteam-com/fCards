import 'package:cards/gen/l10n/app_localizations.dart';
import 'package:cards/models/app/app_theme.dart';
import 'package:cards/models/app/constants_layout.dart';
import 'package:cards/widgets/buttons/my_button_rectangle.dart';
import 'package:cards/widgets/text/app_text.dart';
import 'package:material_ui/material_ui.dart';

/// Asks for a name, such as a shared score sheet's table or a guest's own.
///
/// Pops with the trimmed name, or `null` when cancelled.
class NameEntryDialog extends StatefulWidget {
  /// Creates a dialog titled [title] that explains what to type in [prompt].
  const NameEntryDialog({
    super.key,
    required this.title,
    required this.prompt,
    required this.hint,
    required this.confirmLabel,
    required this.fieldKey,
    this.initialValue = '',
    this.maxLength,
  });

  /// Label of the button that accepts the name.
  final String confirmLabel;

  /// Key of the text field.
  final Key fieldKey;

  /// Shown in the field while it is empty.
  final String hint;

  /// Name shown when the dialog opens.
  final String initialValue;

  /// Longest name accepted, or null for no limit.
  final int? maxLength;

  /// Explains what to type.
  final String prompt;

  /// Heading of the dialog.
  final String title;

  @override
  State<NameEntryDialog> createState() => _NameEntryDialogState();
}

class _NameEntryDialogState extends State<NameEntryDialog> {
  late final TextEditingController _controller = TextEditingController(
    text: widget.initialValue,
  );

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final AppLocalizations localizations = AppLocalizations.of(context);
    return Dialog(
      child: ConstrainedBox(
        constraints: const BoxConstraints(
          maxWidth: ConstLayout.mainMenuMaxWidth,
        ),
        child: Padding(
          padding: const EdgeInsets.all(ConstLayout.paddingL),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextTitle(widget.title, align: TextAlign.center),
              const SizedBox(height: ConstLayout.sizeM),
              TextBody(widget.prompt, align: TextAlign.center),
              const SizedBox(height: ConstLayout.sizeM),
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: ConstLayout.paddingM,
                ),
                decoration: BoxDecoration(
                  color: AppTheme.panelInputZone,
                  borderRadius: BorderRadius.circular(ConstLayout.radiusM),
                ),
                child: TextField(
                  key: widget.fieldKey,
                  controller: _controller,
                  autofocus: true,
                  maxLength: widget.maxLength,
                  textCapitalization: TextCapitalization.characters,
                  textAlign: TextAlign.center,
                  onSubmitted: (_) => _submit(),
                  style: appTextStyle(
                    context,
                    TextShape.title,
                    color: TextColor.accent,
                  ),
                  decoration: InputDecoration(
                    border: InputBorder.none,
                    counterText: '',
                    hintText: widget.hint,
                  ),
                ),
              ),
              const SizedBox(height: ConstLayout.sizeL),
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                spacing: ConstLayout.sizeM,
                children: [
                  Expanded(
                    child: MyButtonRectangle.secondary(
                      width: double.infinity,
                      height: ConstLayout.dialogButtonHeight,
                      onTap: () => Navigator.of(context).pop(),
                      child: TextLabel(localizations.cancel),
                    ),
                  ),
                  Expanded(
                    child: MyButtonRectangle.primary(
                      width: double.infinity,
                      height: ConstLayout.dialogButtonHeight,
                      onTap: _submit,
                      child: TextLabel(widget.confirmLabel),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }

  void _submit() {
    final String name = _controller.text.trim();
    if (name.isEmpty) {
      return;
    }
    Navigator.of(context).pop(name);
  }
}
