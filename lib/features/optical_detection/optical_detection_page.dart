import 'dart:async';
import 'package:flutter/material.dart';
import 'package:camera/camera.dart';
import '../../core/models/report_model.dart';
import '../../core/models/finding.dart';
import 'optical_service.dart';
import 'hotspot_painter.dart';
import 'package:permission_handler/permission_handler.dart';

class OpticalDetectionPage extends StatefulWidget {
  final ReportModel? report;
  const OpticalDetectionPage({super.key, this.report});

  @override
  State<OpticalDetectionPage> createState() => _OpticalDetectionPageState();
}

class _OpticalDetectionPageState extends State<OpticalDetectionPage> {
  CameraController? controller;
  List<CameraDescription>? cameras;
  bool running = false;
  String status = 'Idle';
  List<Map<String, dynamic>> hotspots = [];
  Timer? _frameTimer;

  @override
  void initState() {
    super.initState();
    _initCameras();
  }

  @override
  void dispose() {
    _frameTimer?.cancel();
    controller?.dispose();
    super.dispose();
  }

  Future<void> _initCameras() async {
    final perm = await Permission.camera.request();
    if (!perm.isGranted) {
      setState(() => status = 'Camera permission required.');
      return;
    }

    try {
      cameras = await availableCameras();
      if (cameras!.isNotEmpty) {
        controller = CameraController(cameras!.first, ResolutionPreset.medium, enableAudio: false);
        await controller!.initialize();
        setState(() {});
      }
    } catch (e) {
      setState(() => status = 'Camera init error: $e');
    }
  }

  void _startDetection() {
    if (controller == null || !controller!.value.isInitialized) {
      setState(() => status = 'Camera not ready.');
      return;
    }

    setState(() {
      running = true;
      hotspots.clear();
      status = 'Scanning — slowly pan the room.';
    });

    _frameTimer = Timer.periodic(const Duration(milliseconds: 900), (_) async {
      try {
        final xfile = await controller!.takePicture();
        final bytes = await xfile.readAsBytes();
        final detected = await computeBrightnessHotspots(bytes);
        if (detected.isNotEmpty) {
          hotspots.addAll(detected);
          widget.report?.add(Finding(
              type: 'optical',
              message: 'Hotspot(s) detected',
              data: {'count': detected.length, 'samples': detected.take(3).toList()}));
        }
        setState(() {});
      } catch (e) {}
    });
  }

  void _stopDetection() {
    _frameTimer?.cancel();
    setState(() {
      running = false;
      status = 'Stopped — found ${hotspots.length} hotspots.';
    });
  }

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.all(16),
      child: Column(
        children: [
          const Text('Optical Detection', style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold)),
          Text(status, style: const TextStyle(color: Colors.white70)),
          const SizedBox(height: 12),
          Expanded(
            child: controller == null || !controller!.value.isInitialized
                ? Center(child: Text(status))
                : Stack(
                    children: [
                      CameraPreview(controller!),
                      if (hotspots.isNotEmpty)
                        Positioned.fill(
                          child: CustomPaint(painter: HotspotPainter(hotspots)),
                        ),
                    ],
                  ),
          ),
          const SizedBox(height: 12),
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              ElevatedButton.icon(
                  onPressed: running ? null : _startDetection,
                  icon: const Icon(Icons.play_arrow),
                  label: const Text('Start')),
              const SizedBox(width: 12),
              ElevatedButton.icon(
                  onPressed: running ? _stopDetection : null,
                  icon: const Icon(Icons.stop),
                  label: const Text('Stop')),
            ],
          ),
        ],
      ),
    );
  }
}
