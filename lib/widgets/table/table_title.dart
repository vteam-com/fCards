import 'dart:math' as math;

import 'package:cards/models/app/app_theme.dart';
import 'package:cards/models/app/constants_layout.dart';
import 'package:cards/widgets/table/suit_icon.dart';
import 'package:cards/widgets/text/app_text.dart';
import 'package:material_ui/material_ui.dart';

/// The name of the app in large letters along an arc, between painted lines
/// and over the four suits, as on a casino table.
class TableTitle extends StatelessWidget {
  /// Creates the title showing [text].
  const TableTitle(this.text, {super.key});

  /// Height of the arched lettering with its lines.
  static const double _archHeight = 144.0;

  /// The words painted.
  final String text;

  @override
  Widget build(BuildContext context) {
    return Stack(
      alignment: Alignment.bottomCenter,
      children: [
        Semantics(
          header: true,
          label: text,
          child: SizedBox(
            width: double.infinity,
            height: _archHeight,
            child: CustomPaint(
              painter: _TableTitlePainter(
                text: text,
                style: appTextStyle(
                  context,
                  TextShape.hero,
                  color: TextColor.accent,
                ),
              ),
            ),
          ),
        ),
        Row(
          mainAxisSize: MainAxisSize.min,
          spacing: ConstLayout.sizeM,
          children: [for (final Suit suit in Suit.values) SuitIcon(suit)],
        ),
      ],
    );
  }
}

class _TableTitlePainter extends CustomPainter {
  const _TableTitlePainter({required this.text, required this.style});

  /// How much larger than a hero text the letters are painted.
  static const double _textScale = 1.4;

  /// Splits a length into its halves.
  static const double _half = 2.0;

  /// Share of the width the inner line spans.
  static const double _innerLineFraction = 0.8;

  /// Radians from the right, where canvas angles start, up to the top.
  static const double _top = -math.pi / _half;

  /// Style of the letters before they are scaled.
  final TextStyle style;

  /// The words painted.
  final String text;

  @override
  void paint(Canvas canvas, Size size) {
    final List<TextPainter> letters = [
      for (final String letter in text.characters)
        TextPainter(
          text: TextSpan(text: letter, style: style),
          textDirection: TextDirection.ltr,
          textScaler: const TextScaler.linear(_textScale),
        )..layout(),
    ];
    final double letterHeight = letters.first.height;
    const double radius = ConstLayout.tableArcRadius;
    final double outerRadius = radius + letterHeight + ConstLayout.sizeS;
    final Offset center = Offset(
      size.width / _half,
      outerRadius + ConstLayout.sizeM,
    );

    final double halfWidth = size.width / _half;
    _paintArc(
      canvas,
      center,
      outerRadius + ConstLayout.paddingM,
      halfWidth,
      ConstLayout.strokeM,
    );
    _paintArc(canvas, center, outerRadius, halfWidth, ConstLayout.strokeXS);
    _paintArc(
      canvas,
      center,
      radius - ConstLayout.sizeS,
      halfWidth * _innerLineFraction,
      ConstLayout.strokeS,
    );

    final double textWidth = letters.fold(
      0,
      (double width, TextPainter letter) => width + letter.width,
    );
    double angle = -textWidth / _half / radius;
    for (final TextPainter letter in letters) {
      final double halfAngle = letter.width / _half / radius;
      angle += halfAngle;
      canvas
        ..save()
        ..translate(center.dx, center.dy)
        ..rotate(angle);
      letter.paint(
        canvas,
        Offset(-letter.width / _half, -radius - letter.height),
      );
      canvas.restore();
      letter.dispose();
      angle += halfAngle;
    }
  }

  @override
  bool shouldRepaint(_TableTitlePainter oldDelegate) =>
      oldDelegate.text != text || oldDelegate.style != style;

  /// Paints a line on the circle of [radius], [halfWidth] to either side.
  void _paintArc(
    Canvas canvas,
    Offset center,
    double radius,
    double halfWidth,
    double strokeWidth,
  ) {
    final double halfAngle = math.asin(math.min(1, halfWidth / radius));
    canvas.drawArc(
      Rect.fromCircle(center: center, radius: radius),
      _top - halfAngle,
      halfAngle * _half,
      false,
      Paint()
        ..color = AppTheme.paint
        ..style = PaintingStyle.stroke
        ..strokeCap = StrokeCap.round
        ..strokeWidth = strokeWidth,
    );
  }
}
