import 'package:flutter/material.dart';

/// Vector Google icon rendered from the exact Appwrite OAuth2 SVG markup
/// (viewBox 0 0 24 24, fill #C4C6D7) without requiring an extra SVG package.
class GoogleIcon extends StatelessWidget {
  final double size;
  final Color color;

  const GoogleIcon({
    super.key,
    this.size = 20,
    this.color = const Color(0xFFC4C6D7),
  });

  @override
  Widget build(BuildContext context) {
    return CustomPaint(
      size: Size.square(size),
      painter: _GoogleIconPainter(color: color),
    );
  }
}

class _GoogleIconPainter extends CustomPainter {
  final Color color;

  const _GoogleIconPainter({required this.color});

  @override
  void paint(Canvas canvas, Size size) {
    final sx = size.width / 24.0;
    final sy = size.height / 24.0;
    canvas.save();
    canvas.scale(sx, sy);

    final path = Path()
      ..fillType = PathFillType.evenOdd
      ..moveTo(15.7034, 7.91133)
      ..cubicTo(14.7554, 7.02509, 13.4903, 6.54228, 12.1813, 6.56212)
      ..cubicTo(9.78605, 6.56212, 7.75176, 8.14611, 7.02642, 10.279)
      ..lineTo(7.02642, 10.2791)
      ..cubicTo(6.64183, 11.3968, 6.64183, 12.6071, 7.02642, 13.7249)
      ..lineTo(7.02979, 13.7249)
      ..cubicTo(7.75849, 15.8545, 9.78941, 17.4385, 12.1847, 17.4385)
      ..cubicTo(13.4211, 17.4385, 14.4826, 17.1285, 15.3053, 16.5809)
      ..lineTo(15.3053, 16.5787)
      ..cubicTo(16.2735, 15.9504, 16.9348, 14.9616, 17.1406, 13.8439)
      ..lineTo(12.1813, 13.8439)
      ..lineTo(12.1813, 10.3783)
      ..lineTo(20.8414, 10.3783)
      ..cubicTo(20.9494, 10.9802, 21.0, 11.5952, 21.0, 12.207)
      ..cubicTo(21.0, 14.9443, 20.002, 17.2586, 18.2655, 18.826)
      ..lineTo(18.2673, 18.8274)
      ..cubicTo(16.7458, 20.203, 14.6576, 21.0, 12.1813, 21.0)
      ..cubicTo(8.70985, 21.0, 5.53527, 19.082, 3.97666, 16.043)
      ..lineTo(3.97666, 16.043)
      ..cubicTo(2.67445, 13.5, 2.67445, 10.5039, 3.97666, 7.96096)
      ..lineTo(3.97668, 7.96096)
      ..lineTo(3.97666, 7.96094)
      ..cubicTo(5.53527, 4.9186, 8.70985, 3.00061, 12.1813, 3.00061)
      ..cubicTo(14.4619, 2.97415, 16.6649, 3.8141, 18.3247, 5.34188)
      ..lineTo(15.7034, 7.91133)
      ..close();

    final paint = Paint()
      ..color = color
      ..style = PaintingStyle.fill;

    canvas.drawPath(path, paint);
    canvas.restore();
  }

  @override
  bool shouldRepaint(covariant _GoogleIconPainter oldDelegate) =>
      oldDelegate.color != color;
}
