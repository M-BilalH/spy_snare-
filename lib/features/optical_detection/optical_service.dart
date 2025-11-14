import 'dart:typed_data';
import 'dart:math';
import 'package:image/image.dart' as img;

Future<List<Map<String, dynamic>>> computeBrightnessHotspots(Uint8List jpgBytes) async {
  final image = img.decodeImage(jpgBytes);
  if (image == null) return [];
  final small = img.copyResize(image, width: 200); // downscale for speed
  final gray = img.grayscale(small);

  final w = gray.width;
  final h = gray.height;
  final threshold = 230; // tweakable
  final points = <Point<int>>[];

  for (var y = 0; y < h; y++) {
    for (var x = 0; x < w; x++) {
      final p = gray.getPixel(x, y);
      final lum = img.getLuminance(p);
      if (lum >= threshold) points.add(Point(x, y));
    }
  }

  if (points.isEmpty) return [];

  // cluster points into bounding boxes
  final clusters = <List<Point<int>>>[];
  const proximity = 8;
  for (final pt in points) {
    var foundCluster = false;
    for (final c in clusters) {
      for (final cp in c) {
        if ((cp.x - pt.x).abs() <= proximity && (cp.y - pt.y).abs() <= proximity) {
          c.add(pt);
          foundCluster = true;
          break;
        }
      }
      if (foundCluster) break;
    }
    if (!foundCluster) clusters.add([pt]);
  }

  final results = <Map<String, dynamic>>[];
  for (final c in clusters) {
    final xs = c.map((e) => e.x);
    final ys = c.map((e) => e.y);
    results.add({
      'minx': xs.reduce(min),
      'maxx': xs.reduce(max),
      'miny': ys.reduce(min),
      'maxy': ys.reduce(max),
      'size': c.length
    });
  }
  return results;
}
