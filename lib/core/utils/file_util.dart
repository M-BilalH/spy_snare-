import 'dart:convert';
import 'dart:io';
import 'package:path_provider/path_provider.dart';

Future<String> saveJsonFile(Map<String, dynamic> data, String prefix) async {

  final dir = await getApplicationDocumentsDirectory();
  final file = File('${dir.path}/$prefix _${DateTime.now().millisecondsSinceEpoch}.json');
  await file.writeAsString(jsonEncode(data));
  return file.path;
}
