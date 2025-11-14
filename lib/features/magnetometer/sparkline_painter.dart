import 'package:flutter/material.dart';
import 'dart:math';

class SparklinePainter extends CustomPainter {
  final List<double> values;
  SparklinePainter(this.values);

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2
      ..color = Colors.cyanAccent;

    if (values.isEmpty) return;

    final path = Path();
    final maxV = values.reduce(max);
    final minV = values.reduce(min);
    final span = maxV - minV == 0 ? 1.0 : maxV - minV;

    for (var i = 0; i < values.length; i++) {
      final x = i / (values.length - 1) * size.width;
      final y = size.height - ((values[i] - minV) / span * size.height);
      if (i == 0) path.moveTo(x, y);
      else path.lineTo(x, y);
    }

    canvas.drawPath(path, paint);
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => true;
}
