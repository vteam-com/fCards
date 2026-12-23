// ignore: fcheck_hardcoded_strings
// A developer reference: its strings name code styles, not user-facing copy.

import 'package:cards/models/app/constants_layout.dart';
import 'package:cards/models/app/hig.dart';
import 'package:cards/widgets/buttons/app_selector_buttons.dart';
import 'package:cards/widgets/buttons/button_icon_label.dart';
import 'package:cards/widgets/buttons/my_button_rectangle.dart';
import 'package:cards/widgets/buttons/my_button_round.dart';
import 'package:cards/widgets/helpers/app_divider.dart';
import 'package:cards/widgets/helpers/app_panel.dart';
import 'package:cards/widgets/helpers/screen.dart';
import 'package:cards/widgets/text/app_text.dart';
import 'package:material_ui/material_ui.dart';

/// Layout values for [HigScreen].
class _HigScreenConstants {
  /// Widest the reference list grows on large screens.
  static const double maxWidth = 610.0;

  /// Text shown in every text style sample.
  static const String sample = 'The quick brown fox jumps 0123456789';

  /// A label long enough to wrap inside a dialog-sized button.
  static const String wrappingLabel = 'Jogar novamente';
}

/// Debug-only reference of the text shapes, text colors and button styles,
/// opened from the account sheet to check the visual language at a glance.
class HigScreen extends StatelessWidget {
  /// Creates the style reference screen.
  const HigScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Screen(
      title: higTitle,
      isWaiting: false,
      child: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(
            maxWidth: _HigScreenConstants.maxWidth,
          ),
          child: ListView(
            padding: Screen.withBottomInset(
              context,
              const EdgeInsets.all(ConstLayout.paddingL),
            ),
            children: [
              ...TextShape.values.map(_buildTextShapeRow),
              _buildSectionHeader('Buttons · MyButtonRectangle'),
              ..._rectangleButtons().entries.map(
                (MapEntry<String, Widget> entry) =>
                    _buildButtonRow(entry.key, entry.value),
              ),
              _buildSectionHeader('Selectors · AppSelectorButtons'),
              _buildButtonRow(
                'two options, the first selected',
                AppSelectorButtons<int>(
                  options: const <AppSelectorOption<int>>[
                    (value: 0, label: 'Global', icon: Icons.public, key: null),
                    (
                      value: 1,
                      label: 'My Tables',
                      icon: Icons.table_restaurant,
                      key: null,
                    ),
                  ],
                  selected: 0,
                  onSelected: (int _) {},
                ),
              ),
              _buildSectionHeader('Buttons · MyButtonRound'),
              ..._roundButtons().entries.map(
                (MapEntry<String, Widget> entry) =>
                    _buildButtonRow(entry.key, entry.value),
              ),
            ],
          ),
        ),
      ),
    );
  }

  /// Builds one button sample with its constructor name above it.
  Widget _buildButtonRow(String name, Widget button) {
    return Padding(
      padding: const EdgeInsets.only(bottom: ConstLayout.paddingL),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        spacing: ConstLayout.sizeS,
        children: [_buildCaption(name), button],
      ),
    );
  }

  /// Builds the muted caption that names a sample.
  Widget _buildCaption(String caption) {
    return TextBody(caption, color: TextColor.muted);
  }

  /// Builds a section title with a divider under it.
  Widget _buildSectionHeader(String title) {
    return Padding(
      padding: const EdgeInsets.only(
        top: ConstLayout.paddingXL,
        bottom: ConstLayout.paddingM,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          TextTitle(title, color: TextColor.accent),
          const AppDivider(),
        ],
      ),
    );
  }

  /// Builds one shape: its widget name, size and weight, then a sample in
  /// each of the four colors.
  Widget _buildTextShapeRow(TextShape shape) {
    // Each shape sits on its own panel.
    return Padding(
      padding: const EdgeInsets.only(bottom: ConstLayout.paddingL),
      child: AppPanel(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _buildCaption(
              '${_widgetName(shape)} · size ${shape.size.toStringAsFixed(0)}'
              ' · weight ${shape.weight.value}',
            ),
            ...TextColor.values.map(
              (TextColor color) => _textSample(
                shape,
                '${color.name} · ${_HigScreenConstants.sample}',
                color,
              ),
            ),
          ],
        ),
      ),
    );
  }

  /// Every [MyButtonRectangle] variant, with the default size unless noted.
  Map<String, Widget> _rectangleButtons() {
    return <String, Widget>{
      'MyButtonRectangle()': MyButtonRectangle(
        onTap: () {},
        child: const TextLabel('Default'),
      ),
      '.primary': MyButtonRectangle.primary(
        onTap: () {},
        child: const TextLabel('Primary'),
      ),
      '.secondary': MyButtonRectangle.secondary(
        onTap: () {},
        child: const TextLabel('Secondary'),
      ),
      '.info': MyButtonRectangle.info(
        onTap: () {},
        child: const TextLabel('Info'),
      ),
      '.warning': MyButtonRectangle.warning(
        onTap: () {},
        child: const TextLabel('Warning'),
      ),
      '.danger': MyButtonRectangle.danger(
        onTap: () {},
        child: const TextLabel('Danger'),
      ),
      'disabled (onTap: null)': const MyButtonRectangle(
        onTap: null,
        child: Text('Disabled'),
      ),
      'dialog size (dialogButtonWidth) with a wrapping label':
          MyButtonRectangle.primary(
            width: ConstLayout.dialogButtonWidth,
            height: ConstLayout.dialogButtonHeight,
            onTap: () {},
            child: const TextLabel(_HigScreenConstants.wrappingLabel),
          ),
      'wide dialog size (dialogButtonWideWidth)': MyButtonRectangle.primary(
        width: ConstLayout.dialogButtonWideWidth,
        height: ConstLayout.dialogButtonHeight,
        onTap: () {},
        child: const TextLabel(_HigScreenConstants.wrappingLabel),
      ),
      'ButtonIconLabel (icon before a label)': MyButtonRectangle.secondary(
        height: ConstLayout.dialogButtonHeight,
        onTap: () {},
        child: const ButtonIconLabel(icon: Icons.person_add, label: 'Add'),
      ),
      'ButtonIconLabel in a narrow button (label wraps)':
          MyButtonRectangle.secondary(
            width: ConstLayout.dialogButtonWideWidth,
            height: ConstLayout.dialogButtonHeight,
            onTap: () {},
            child: const ButtonIconLabel(
              icon: Icons.qr_code,
              label: 'Invite a player with QR',
            ),
          ),
      '.menu': MyButtonRectangle.menu(
        icon: Icons.style,
        label: 'Menu label',
        subLabel: 'Optional sub-label',
        onTap: () {},
      ),
    };
  }

  /// [MyButtonRound] samples with an icon and with text.
  Map<String, Widget> _roundButtons() {
    return <String, Widget>{
      'MyButtonRound() with icon': MyButtonRound(
        onTap: () {},
        child: const Icon(Icons.camera_alt),
      ),
      'size: iconL with text (keypad key)': MyButtonRound(
        size: ConstLayout.iconL,
        onTap: () {},
        child: const TextSubtitle('7'),
      ),
    };
  }

  /// Returns [text] in the semantic widget of [shape] and [color].
  Widget _textSample(TextShape shape, String text, TextColor color) {
    switch (shape) {
      case TextShape.hero:
        return TextHero(text, color: color);
      case TextShape.title:
        return TextTitle(text, color: color);
      case TextShape.subtitle:
        return TextSubtitle(text, color: color);
      case TextShape.label:
        return TextLabel(text, color: color);
      case TextShape.body:
        return TextBody(text, color: color);
    }
  }

  /// Name of the semantic widget that draws [shape].
  String _widgetName(TextShape shape) {
    switch (shape) {
      case TextShape.hero:
        return 'TextHero';
      case TextShape.title:
        return 'TextTitle';
      case TextShape.subtitle:
        return 'TextSubtitle';
      case TextShape.label:
        return 'TextLabel';
      case TextShape.body:
        return 'TextBody';
    }
  }
}
