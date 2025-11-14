import 'dart:convert';
import 'dart:io';
import 'package:path_provider/path_provider.dart';

Future<String> saveReport(Map<String, dynamic> data) async {
  final dir = await getApplicationDocumentsDirectory();
  final file = File('${dir.path}/spy_scan_report_${DateTime.now().millisecondsSinceEpoch}.json');
  await file.writeAsString(jsonEncode(data));
  return file.path;
}
