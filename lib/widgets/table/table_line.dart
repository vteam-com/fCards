import 'package:cards/models/app/app_theme.dart';
import 'package:cards/models/app/constants_layout.dart';
import 'package:material_ui/material_ui.dart';

/// The double curved line that parts the piles from a player's hand, like
/// the betting line of a casino table.
class TableLine extends StatelessWidget {
  /// Creates the line.
  const TableLine({super.key});

  @override
  Widget build(BuildContext context) {
    return const SizedBox(
      width: double.infinity,
      height: ConstLayout.tableLineHeight,
      child: CustomPaint(painter: _TableLinePainter()),
    );
  }
}

class _TableLinePainter extends CustomPainter {
  const _TableLinePainter();

  /// Space between the thin line and the thick one under it.
  static const double _gap = ConstLayout.sizeS;

  /// A quadratic curve dips half as deep as its control point.
  static const double _controlDepth = 2.0;

  @override
  void paint(Canvas canvas, Size size) {
    _paintCurve(canvas, size, ConstLayout.strokeXS, ConstLayout.strokeXS);
    _paintCurve(canvas, size, _gap, ConstLayout.strokeM);
  }

  @override
  bool shouldRepaint(_TableLinePainter oldDelegate) => false;

  /// Paints one curve that starts [top] below the edge.
  void _paintCurve(Canvas canvas, Size size, double top, double strokeWidth) {
    final double depth = size.height - _gap - ConstLayout.strokeM;
    canvas.drawPath(
      Path()
        ..moveTo(0, top)
        ..quadraticBezierTo(
          size.width / _controlDepth,
          top + depth * _controlDepth,
          size.width,
          top,
        ),
      Paint()
        ..color = AppTheme.paint
        ..style = PaintingStyle.stroke
        ..strokeCap = StrokeCap.round
        ..strokeWidth = strokeWidth,
    );
  }
}
