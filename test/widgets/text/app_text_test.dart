import 'package:cards/models/app/app_theme.dart';
import 'package:cards/models/app/constants_animation.dart';
import 'package:cards/widgets/text/app_text.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

/// Shows [text] in the app theme and returns the style it is drawn with.
Future<TextStyle> _styleOf(WidgetTester tester, Widget text) async {
  await tester.pumpWidget(MaterialApp(theme: AppTheme.theme, home: text));
  return tester.widget<Text>(find.byType(Text)).style!;
}

void main() {
  testWidgets('each widget draws its shape', (WidgetTester tester) async {
    final Map<Widget, TextShape> widgets = <Widget, TextShape>{
      const TextHero('a'): TextShape.hero,
      const TextTitle('a'): TextShape.title,
      const TextSubtitle('a'): TextShape.subtitle,
      const TextLabel('a'): TextShape.label,
      const TextBody('a'): TextShape.body,
    };
    for (final MapEntry<Widget, TextShape> entry in widgets.entries) {
      final TextStyle style = await _styleOf(tester, entry.key);
      expect(style.fontSize, entry.value.size);
      expect(style.fontWeight, entry.value.weight);
      expect(style.fontFamily, AppTheme.fontFamily);
    }
  });

  test('the five shapes keep their sizes', () {
    expect(
      TextShape.values.map((TextShape shape) => shape.size).toList(),
      <double>[30, 26, 22, 18, 14],
    );
  });

  testWidgets('each color comes from the theme', (WidgetTester tester) async {
    final ColorScheme colorScheme = AppTheme.theme.colorScheme;
    final Map<TextColor, Color> expected = <TextColor, Color>{
      TextColor.normal: colorScheme.onSurface,
      TextColor.muted: colorScheme.onSurface.withAlpha(
        ConstAnimation.mutedTextAlpha,
      ),
      TextColor.accent: colorScheme.secondary,
      TextColor.alert: colorScheme.error,
    };
    for (final MapEntry<TextColor, Color> entry in expected.entries) {
      final TextStyle style = await _styleOf(
        tester,
        TextBody('a', color: entry.key),
      );
      expect(style.color, entry.value);
    }
  });

  test('every text color keeps WCAG AA contrast on the tinted table', () {
    // Lightest table-top color measured on a device: the lit felt under
    // the ambient glow, before the dark tint.
    const Color lightestTable = Color.fromARGB(255, 80, 140, 60);
    final Color background = Color.alphaBlend(
      Colors.black.withAlpha(ConstAnimation.tableTopScrimAlpha),
      lightestTable,
    );
    final ColorScheme colorScheme = AppTheme.theme.colorScheme;
    double contrast(Color a, Color b) {
      final double la = a.computeLuminance();
      final double lb = b.computeLuminance();
      final double hi = la > lb ? la : lb;
      final double lo = la > lb ? lb : la;
      return (hi + 0.05) / (lo + 0.05);
    }

    for (final TextColor color in TextColor.values) {
      final Color text = Color.alphaBlend(
        color.resolve(colorScheme),
        background,
      );
      expect(
        contrast(text, background),
        greaterThanOrEqualTo(4.5),
        reason: '${color.name} on the table top',
      );
    }
  });
}
