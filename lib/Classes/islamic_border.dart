import 'package:flutter/material.dart';

class IslamicBorderPainter extends CustomPainter {
  final Color color;
  IslamicBorderPainter({this.color = const Color(0xFF8B6914)});

  @override
  void paint(Canvas canvas, Size size) {
    final thinPaint = Paint()
      ..color = color.withValues(alpha:0.6)
      ..strokeWidth = 1.0
      ..style = PaintingStyle.stroke;

    final thickPaint = Paint()
      ..color = color.withValues(alpha:0.8)
      ..strokeWidth = 2.0
      ..style = PaintingStyle.stroke;

 
    canvas.drawRect(Rect.fromLTWH(4, 4, size.width - 8, size.height - 8), thickPaint);

    canvas.drawRect(Rect.fromLTWH(11, 11, size.width - 22, size.height - 22), thinPaint);


    _drawHorizontalDiamonds(canvas, thinPaint, 30, size.width - 30, 7.5, 13);
    _drawHorizontalDiamonds(canvas, thinPaint, 30, size.width - 30, size.height - 7.5, 13);
    _drawVerticalDiamonds(canvas, thinPaint, 30, size.height - 30, 7.5, 13);
    _drawVerticalDiamonds(canvas, thinPaint, 30, size.height - 30, size.width - 7.5, 13);

    final dotPaint = Paint()..color = color..style = PaintingStyle.fill;
    for (final o in [
      const Offset(7.5, 7.5),
      Offset(size.width - 7.5, 7.5),
      Offset(size.width - 7.5, size.height - 7.5),
      Offset(7.5, size.height - 7.5),
    ]) {
      canvas.drawCircle(o, 3.5, dotPaint);
    }
  }

  void _drawHorizontalDiamonds(Canvas canvas, Paint paint,
      double startX, double endX, double y, double spacing) {
    for (double x = startX; x <= endX; x += spacing) {
      _drawTinyDiamond(canvas, paint, x, y, 3.0);
    }
  }

  void _drawVerticalDiamonds(Canvas canvas, Paint paint,
      double startY, double endY, double x, double spacing) {
    for (double y = startY; y <= endY; y += spacing) {
      _drawTinyDiamond(canvas, paint, x, y, 3.0);
    }
  }

  void _drawTinyDiamond(Canvas canvas, Paint paint, double x, double y, double r) {
    final path = Path()
      ..moveTo(x, y - r)
      ..lineTo(x + r, y)
      ..lineTo(x, y + r)
      ..lineTo(x - r, y)
      ..close();
    canvas.drawPath(path, paint);
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}