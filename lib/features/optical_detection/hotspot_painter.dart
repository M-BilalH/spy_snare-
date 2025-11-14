import 'package:flutter/material.dart';

class HotspotPainter extends CustomPainter {
  final List<Map<String, dynamic>> hotspots;
  HotspotPainter(this.hotspots);

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2
      ..color = Colors.cyanAccent.withOpacity(0.9);

    for (final h in hotspots) {
      final rect = Rect.fromLTWH(
        h['minx'] / 200 * size.width,
        h['miny'] / 200 * size.height,
        (h['maxx'] - h['minx']) / 200 * size.width,
        (h['maxy'] - h['miny']) / 200 * size.height,
      );
      canvas.drawRect(rect, paint);
    }
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => true;
}
