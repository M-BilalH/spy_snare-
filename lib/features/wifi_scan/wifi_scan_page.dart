import 'package:flutter/material.dart';
import '../../core/models/report_model.dart';
import '../../core/models/finding.dart';
import 'wifi_scan_service.dart';

class WifiScanPage extends StatefulWidget {
  final ReportModel? report;
  const WifiScanPage({super.key, this.report});

  @override
  State<WifiScanPage> createState() => _WifiScanPageState();
}

class _WifiScanPageState extends State<WifiScanPage> {
  bool _scanning = false;
  List<Map<String, dynamic>> hosts = [];
  String status = 'Not Scanned Yet';

  Future<void> _startScan() async {
    setState(() {
      _scanning = true;
      hosts.clear();
      status = 'Scanning...';
    });

    final results = await scanWifiHosts('192.168.1.1'); // placeholder
    hosts.addAll(results);

    for (final h in hosts) {
      widget.report?.add(
        Finding(
          type: 'wifi',
          message: 'Device at ${h['ip']} with open ports ${h['open_ports']}',
          data: h,
        ),
      );
    }

    setState(() {
      _scanning = false;
      status = 'Scan finished. Found ${hosts.length} hosts.';
    });
  }

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'Wi-Fi Scan',
            style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
          ),
          Text(
            status,
            style: TextStyle(fontSize: 17, fontWeight: FontWeight.bold),
          ),
          Padding(
            padding: const EdgeInsets.all(8.0),
            child: Text(
              "Scanned Hosts Info:",
              style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
            ),
          ),
          Expanded(
            child: ListView.builder(
              itemCount: hosts.length,
              itemBuilder: (context, i) {
                final h = hosts[i];
                return Padding(
                  padding: const EdgeInsets.all(8.0),
                  child: Column(
                    children: [
                      ListTile(
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(10),
                        ),
                        tileColor: Colors.blueGrey,
                        title: Text("IP Address: ${h['ip']}"),
                        subtitle: Text(
                          'Open Port: ${h['open_ports'].join(", ")}\n${h['http_title'] ?? 'No More Information'}',
                        ),
                      ),
                    ],
                  ),
                );
              },
            ),
          ),
          Center(
            child: Container(
              height: 70,
              width: 200,
              child: ElevatedButton(
                style: ElevatedButton.styleFrom(
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(20), // Adjust the radius as needed
        ),
      ),
                autofocus: true,
                onPressed: _scanning ? null : _startScan,
                child: const Text(
                  'Start Scan',
                  style: TextStyle(
                  fontSize: 17,
                  fontWeight: FontWeight.bold),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
