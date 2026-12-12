import 'package:flutter/material.dart';

/// VenueEase brand mark, drawn from the Figma vector paths (34 x 34 base box).
class VenueLogoMark extends StatelessWidget {
  final double size;
  final Color color;
  final Color dotColor;
  final bool showDot;

  const VenueLogoMark({
    super.key,
    this.size = 34,
    this.color = const Color(0xFF14150E),
    this.dotColor = const Color(0xFFC3E453),
    this.showDot = true,
  });

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: size,
      height: size,
      child: CustomPaint(
        painter: _VenueLogoPainter(
          color: color,
          dotColor: dotColor,
          showDot: showDot,
        ),
      ),
    );
  }
}

class _VenueLogoPainter extends CustomPainter {
  final Color color;
  final Color dotColor;
  final bool showDot;

  const _VenueLogoPainter({
    required this.color,
    required this.dotColor,
    required this.showDot,
  });

  static const _vOffset = Offset(3.399993896484375, 6.995361328125);
  static const _dotOffset = Offset(13.79425048828125, 6.206298828125);

  static Path _vPath() {
    return Path()
      ..moveTo(13.5941, 12.9367)
      ..cubicTo(14.6564, 10.7589, 15.6013, 8.51327, 16.6533, 6.33025)
      ..cubicTo(17.3877, 4.80649, 18.0474, 3.07187, 19.1469, 1.77461)
      ..cubicTo(19.985, 0.785687, 21.3302, 0.0794834, 22.6283, 0.00881927)
      ..cubicTo(23.8195, -0.0666326, 24.9903, 0.344498, 25.8729, 1.14819)
      ..cubicTo(26.7304, 1.92275, 27.1424, 2.93199, 27.2, 4.0677)
      ..cubicTo(26.8343, 4.14651, 26.5491, 4.14624, 26.1164, 4.25961)
      ..cubicTo(24.4752, 4.68968, 23.3694, 5.83478, 22.5371, 7.24646)
      ..cubicTo(22.3408, 7.58532, 22.0981, 8.16424, 21.9253, 8.5377)
      ..lineTo(20.8367, 10.8936)
      ..cubicTo(20.0449, 12.6444, 19.1979, 14.398, 18.3859, 16.1415)
      ..cubicTo(18.0335, 16.898, 17.5585, 18.0677, 17.1319, 18.7499)
      ..cubicTo(16.8492, 19.2007, 16.4911, 19.5994, 16.0731, 19.9284)
      ..cubicTo(14.2718, 21.3367, 11.8038, 20.9894, 10.3814, 19.2164)
      ..cubicTo(9.76279, 18.4452, 9.36241, 17.3712, 8.94125, 16.4651)
      ..cubicTo(8.19601, 14.8617, 7.41579, 13.2601, 6.6887, 11.6491)
      ..lineTo(5.54987, 9.17004)
      ..cubicTo(4.87189, 7.68377, 4.34766, 6.34978, 3.03718, 5.28149)
      ..cubicTo(2.04656, 4.47397, 1.24186, 4.23069, 0.000431684, 4.07229)
      ..cubicTo(-0.00656049, 3.58557, 0.0713666, 3.23553, 0.235822, 2.77976)
      ..cubicTo(0.81502, 1.17447, 2.32898, 0.104833, 4.028, 0.0115414)
      ..cubicTo(4.575, -0.0232642, 5.12379, 0.0407637, 5.64808, 0.200568)
      ..cubicTo(8.29585, 1.02466, 9.25598, 3.57562, 10.3182, 5.86292)
      ..lineTo(12.1743, 9.86834)
      ..cubicTo(12.6116, 10.8317, 13.1061, 12.0083, 13.5941, 12.9367)
      ..close();
  }

  static Path _dotPath() {
    return Path()
      ..moveTo(3.19803, 2.58906e-06)
      ..cubicTo(4.96653, -0.00222243, 6.40191, 1.42995, 6.4039, 3.1987)
      ..cubicTo(6.40588, 4.96747, 4.97368, 6.40288, 3.20518, 6.40463)
      ..cubicTo(1.43693, 6.4064, 0.00198852, 4.97436, 2.10597e-06, 3.20593)
      ..cubicTo(-0.00200417, 1.4375, 1.42972, 0.0022276, 3.19803, 2.58906e-06)
      ..close();
  }

  @override
  void paint(Canvas canvas, Size size) {
    final scale = size.width / 34.0;
    canvas.save();
    canvas.scale(scale, scale);
    canvas.drawPath(_vPath().shift(_vOffset), Paint()..color = color);
    if (showDot) {
      canvas.drawPath(_dotPath().shift(_dotOffset), Paint()..color = dotColor);
    }
    canvas.restore();
  }

  @override
  bool shouldRepaint(covariant _VenueLogoPainter oldDelegate) =>
      oldDelegate.color != color ||
      oldDelegate.dotColor != dotColor ||
      oldDelegate.showDot != showDot;
}
