import 'package:flutter/material.dart';
import 'dart:math';
import 'dart:async';
import 'package:sensors_plus/sensors_plus.dart';
import '../../core/models/finding.dart';
import '../../core/models/report_model.dart';
import 'sparkline_painter.dart';

class MagnetometerPage extends StatefulWidget {
  final ReportModel? report;
  const MagnetometerPage({super.key, this.report});

  @override
  State<MagnetometerPage> createState() => _MagnetometerPageState();
}

class _MagnetometerPageState extends State<MagnetometerPage> {
  double _strength = 0.0;
  final List<double> _history = [];
  StreamSubscription<MagnetometerEvent>? _sub;
  double baseline = 0.0;
  bool calibrated = false;

  @override
  void initState() {
    super.initState();
    _sub = magnetometerEvents.listen((event) {
      final s = sqrt(event.x * event.x + event.y * event.y + event.z * event.z);
      setState(() {
        _strength = s;
        _history.add(s);
        if (_history.length > 200) _history.removeAt(0);
      });

      if (calibrated && s > baseline + 25) {
        widget.report?.add(Finding(
            type: 'magnetometer',
            message: 'Magnetic spike detected: ${s.toStringAsFixed(1)} µT',
            data: {'value': s}));
      }
    });
  }

  @override
  void dispose() {
    _sub?.cancel();
    super.dispose();
  }

  void calibrate() {
    final take = _history.isEmpty ? 1 : min(50, _history.length);
    final avg = _history.reversed.take(take).fold<double>(0.0, (p, e) => p + e) / take;
    setState(() {
      baseline = avg;
      calibrated = true;
    });
  }

  @override
  Widget build(BuildContext context) {
    Color color;
    if (_strength > baseline + 40)
      color = Colors.redAccent;
    else if (_strength > baseline + 20)
      color = Colors.orangeAccent;
    else
      color = Colors.lightGreenAccent;

    return Padding(
      padding: const EdgeInsets.all(16),
      child: Column(
        children: [
          const Text('Magnetometer Scan', style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold)),
          Text('Baseline: ${baseline.toStringAsFixed(2)} µT', style: const TextStyle(color: Colors.white70)),
          Text('${_strength.toStringAsFixed(2)} µT', style: TextStyle(fontSize: 40, color: color)),
          ElevatedButton.icon(onPressed: calibrate, icon: const Icon(Icons.tune), label: const Text('Calibrate Baseline')),
          const SizedBox(height: 12),
          Expanded(
              child: _history.isEmpty
                  ? const Center(child: Text('No data yet'))
                  : CustomPaint(painter: SparklinePainter(_history), child: Container())),
          const SizedBox(height: 8),
          const Text('Move phone slowly around suspicious spots.', style: TextStyle(color: Colors.white70)),
        ],
      ),
    );
  }
}
