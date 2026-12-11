import 'package:flutter/material.dart';

enum ArcadeArrowDirection { left, right, upRight }

class ArcadeArrow extends StatelessWidget {
  final ArcadeArrowDirection direction;
  final double size;
  final Color color;
  final double strokeWidth;

  const ArcadeArrow({
    super.key,
    required this.direction,
    this.size = 14,
    required this.color,
    this.strokeWidth = 2.0,
  });

  @override
  Widget build(BuildContext context) {
    return CustomPaint(
      size: Size.square(size),
      painter: _ArcadeArrowPainter(
        direction: direction,
        color: color,
        strokeWidth: strokeWidth,
      ),
    );
  }
}

class _ArcadeArrowPainter extends CustomPainter {
  final ArcadeArrowDirection direction;
  final Color color;
  final double strokeWidth;

  const _ArcadeArrowPainter({
    required this.direction,
    required this.color,
    required this.strokeWidth,
  });

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = color
      ..style = PaintingStyle.stroke
      ..strokeWidth = strokeWidth
      ..strokeCap = StrokeCap.square
      ..strokeJoin = StrokeJoin.miter;

    final w = size.width;
    final h = size.height;

    switch (direction) {
      case ArcadeArrowDirection.right:
        final cy = h * 0.5;
        canvas.drawLine(Offset(w * 0.1, cy), Offset(w * 0.86, cy), paint);
        final head = Path()
          ..moveTo(w * 0.54, h * 0.18)
          ..lineTo(w * 0.88, cy)
          ..lineTo(w * 0.54, h * 0.82);
        canvas.drawPath(head, paint);
      case ArcadeArrowDirection.left:
        final cy = h * 0.5;
        canvas.drawLine(Offset(w * 0.9, cy), Offset(w * 0.14, cy), paint);
        final head = Path()
          ..moveTo(w * 0.46, h * 0.18)
          ..lineTo(w * 0.12, cy)
          ..lineTo(w * 0.46, h * 0.82);
        canvas.drawPath(head, paint);
      case ArcadeArrowDirection.upRight:
        canvas.drawLine(
            Offset(w * 0.18, h * 0.82), Offset(w * 0.82, h * 0.18), paint);
        final head = Path()
          ..moveTo(w * 0.34, h * 0.16)
          ..lineTo(w * 0.84, h * 0.16)
          ..lineTo(w * 0.84, h * 0.66);
        canvas.drawPath(head, paint);
    }
  }

  @override
  bool shouldRepaint(covariant _ArcadeArrowPainter oldDelegate) =>
      oldDelegate.direction != direction ||
      oldDelegate.color != color ||
      oldDelegate.strokeWidth != strokeWidth;
}

enum DpadDirection { up, down, left, right }

class DpadTriangle extends StatelessWidget {
  final DpadDirection direction;
  final double size;
  final Color color;

  const DpadTriangle({
    super.key,
    required this.direction,
    this.size = 13,
    required this.color,
  });

  @override
  Widget build(BuildContext context) {
    return CustomPaint(
      size: Size.square(size),
      painter: _DpadTrianglePainter(direction: direction, color: color),
    );
  }
}

class _DpadTrianglePainter extends CustomPainter {
  final DpadDirection direction;
  final Color color;

  const _DpadTrianglePainter({required this.direction, required this.color});

  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width;
    final h = size.height;
    final path = Path();

    switch (direction) {
      case DpadDirection.up:
        path
          ..moveTo(w * 0.5, h * 0.12)
          ..lineTo(w * 0.92, h * 0.88)
          ..lineTo(w * 0.08, h * 0.88)
          ..close();
      case DpadDirection.down:
        path
          ..moveTo(w * 0.5, h * 0.88)
          ..lineTo(w * 0.92, h * 0.12)
          ..lineTo(w * 0.08, h * 0.12)
          ..close();
      case DpadDirection.left:
        path
          ..moveTo(w * 0.12, h * 0.5)
          ..lineTo(w * 0.88, h * 0.08)
          ..lineTo(w * 0.88, h * 0.92)
          ..close();
      case DpadDirection.right:
        path
          ..moveTo(w * 0.88, h * 0.5)
          ..lineTo(w * 0.12, h * 0.08)
          ..lineTo(w * 0.12, h * 0.92)
          ..close();
    }

    canvas.drawPath(path, Paint()..color = color);
  }

  @override
  bool shouldRepaint(covariant _DpadTrianglePainter oldDelegate) =>
      oldDelegate.direction != direction || oldDelegate.color != color;
}
