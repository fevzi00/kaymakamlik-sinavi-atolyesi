import 'package:flutter/material.dart';
import 'package:exam_engine/exam_engine.dart';

/// Original line drawings; stroke-only, no external bitmap or font dependency.
class ModeSymbol extends StatelessWidget {
  final LearningMode mode;
  final Color color;
  final double size;
  const ModeSymbol({
    super.key,
    required this.mode,
    required this.color,
    this.size = 42,
  });
  @override
  Widget build(BuildContext context) => ExcludeSemantics(
    child: SizedBox(
      width: size,
      height: size,
      child: CustomPaint(painter: _SymbolPainter(mode, color)),
    ),
  );
}

class _SymbolPainter extends CustomPainter {
  final LearningMode mode;
  final Color color;
  const _SymbolPainter(this.mode, this.color);
  @override
  void paint(Canvas canvas, Size size) {
    canvas.scale(size.width / 48, size.height / 48);
    final p = Paint()
      ..color = color
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.5
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round;
    void line(double a, double b, double c, double d) =>
        canvas.drawLine(Offset(a, b), Offset(c, d), p);
    switch (mode) {
      case LearningMode.quiz:
        for (final y in [12.0, 24.0, 36.0]) {
          canvas.drawCircle(Offset(10, y), 3, p);
          line(20, y, 40, y);
        }
        line(7, 24, 10, 27);
        line(10, 27, 15, 20);
      case LearningMode.trueFalse:
        canvas.drawRRect(
          RRect.fromRectAndRadius(
            const Rect.fromLTWH(4, 8, 40, 32),
            const Radius.circular(4),
          ),
          p,
        );
        line(24, 8, 24, 40);
        line(9, 24, 13, 28);
        line(13, 28, 20, 18);
        line(29, 19, 39, 29);
        line(39, 19, 29, 29);
      case LearningMode.fillBlank:
        line(6, 13, 40, 13);
        line(6, 24, 17, 24);
        line(27, 24, 40, 24);
        line(6, 35, 40, 35);
        canvas.drawRect(const Rect.fromLTWH(19, 19, 6, 10), p);
      case LearningMode.flashcard:
        canvas.drawRRect(
          RRect.fromRectAndRadius(
            const Rect.fromLTWH(6, 13, 30, 28),
            const Radius.circular(3),
          ),
          p,
        );
        line(12, 7, 42, 7);
        line(42, 7, 42, 34);
        line(13, 24, 29, 24);
        line(13, 30, 24, 30);
      case LearningMode.recall:
        canvas.drawArc(const Rect.fromLTWH(7, 7, 34, 34), .4, 5.5, false, p);
        line(39, 11, 39, 20);
        line(39, 20, 30, 18);
        line(17, 21, 17, 31);
        line(24, 16, 24, 31);
        line(31, 23, 31, 31);
      case LearningMode.comparison:
        canvas.drawRRect(
          RRect.fromRectAndRadius(
            const Rect.fromLTWH(5, 7, 38, 14),
            const Radius.circular(3),
          ),
          p,
        );
        canvas.drawRRect(
          RRect.fromRectAndRadius(
            const Rect.fromLTWH(5, 27, 38, 14),
            const Radius.circular(3),
          ),
          p,
        );
        line(13, 14, 35, 14);
        line(13, 34, 35, 34);
      case LearningMode.compass:
        canvas.drawCircle(const Offset(24, 24), 18, p);
        canvas.drawPath(
          Path()
            ..moveTo(31, 14)
            ..lineTo(28, 28)
            ..lineTo(17, 34)
            ..lineTo(20, 20)
            ..close(),
          p,
        );
        line(24, 3, 24, 7);
        line(41, 24, 45, 24);
    }
  }

  @override
  bool shouldRepaint(covariant _SymbolPainter old) =>
      old.color != color || old.mode != mode;
}
