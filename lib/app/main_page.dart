import 'package:flutter/material.dart';
import '../core/models/report_model.dart';
import '../features/wifi_scan/wifi_scan_page.dart';
import '../features/optical_detection/optical_detection_page.dart';
import '../features/magnetometer/magnetometer_page.dart';
import '../features/report/report_page.dart';

class MainPage extends StatefulWidget {
  const MainPage({super.key});

  @override
  State<MainPage> createState() => _MainPageState();
}

class _MainPageState extends State<MainPage> {
  final ReportModel report = ReportModel();
  int _currentIndex = 0;

  final tabs = const [
    WifiScanPage(),
    OpticalDetectionPage(),
    MagnetometerPage(),
    ReportPage(),
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Spy Camera Detector'),
        centerTitle: true,
        elevation: 0,
      ),
      body: IndexedStack(
        index: _currentIndex,
        children: tabs.map((w) {
          if (w is WifiScanPage) return WifiScanPage(report: report);
          if (w is OpticalDetectionPage) return OpticalDetectionPage(report: report);
          if (w is MagnetometerPage) return MagnetometerPage(report: report);
          return ReportPage(report: report);
        }).toList(),
      ),
      bottomNavigationBar: BottomNavigationBar(
        currentIndex: _currentIndex,
        type: BottomNavigationBarType.fixed,
        selectedItemColor: Colors.cyanAccent,
        unselectedItemColor: Colors.white70,
        backgroundColor: const Color(0xFF0B0E13),
        items: const [
          BottomNavigationBarItem(icon: Icon(Icons.wifi), label: 'Wi-Fi'),
          BottomNavigationBarItem(icon: Icon(Icons.camera), label: 'Optical'),
          BottomNavigationBarItem(icon: Icon(Icons.my_location), label: 'Magnetometer'),
          BottomNavigationBarItem(icon: Icon(Icons.report), label: 'Report'),
        ],
        onTap: (i) => setState(() => _currentIndex = i),
      ),
    );
  }
}
