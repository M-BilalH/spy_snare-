import 'dart:convert';

import 'package:flutter/material.dart';
import '../../core/models/report_model.dart';
import '../../core/models/finding.dart';
import 'report_exporter.dart';

class ReportPage extends StatefulWidget {
  final ReportModel? report;
  const ReportPage({super.key, this.report});

  @override
  State<ReportPage> createState() => _ReportPageState();
}

class _ReportPageState extends State<ReportPage> {
  String status = 'Idle';

  Future<void> _exportReport() async {
    final path = await saveReport(widget.report?.toJson() ?? {});
    setState(() => status = 'Saved to $path');
  }

  @override
  Widget build(BuildContext context) {
    final findings = widget.report?.findings ?? [];
    return Padding(
      padding: const EdgeInsets.all(16),
      child: Column(
        children: [
          const Text('Scan Report', style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold)),
          Padding(
            padding: const EdgeInsets.all(8.0),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                ElevatedButton.icon(onPressed: _exportReport, icon: const Icon(Icons.save), label: const Text('Export JSON')),
                const SizedBox(width: 12),
                ElevatedButton.icon(
                    onPressed: () {
                      setState(() {
                        widget.report?.findings.clear();
                        status = 'Cleared';
                      });
                    },
                    icon: const Icon(Icons.clear),
                    label: const Text('Clear Report')),
              ],
            ),
          ),
          Text(status, style: const TextStyle(color: Colors.white70)),
          Expanded(
            child: findings.isEmpty
                ? const Center(child: Text('No findings yet — run scans to populate the report.'))
                : ListView.builder(
                    itemCount: findings.length,
                    itemBuilder: (context, i) {
                      final f = findings[i];
                      return Card(
                        color: const Color(0xFF0F1720),
                        child: ListTile(
                          leading: Icon(_iconForType(f.type)),
                          title: Text(f.message),
                          subtitle: Text(jsonEncode(f.data ?? {})),
                        ),
                      );
                    },
                  ),
          ),
        ],
      ),
    );
  }

  IconData _iconForType(String t) {
    switch (t) {
      case 'wifi':
        return Icons.wifi;
      case 'optical':
        return Icons.camera;
      case 'magnetometer':
        return Icons.my_location;
      default:
        return Icons.info;
    }
  }
}
