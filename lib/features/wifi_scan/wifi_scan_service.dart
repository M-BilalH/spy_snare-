import 'dart:io';
import 'package:http/http.dart' as http;
import 'package:spy_snare/core/utils/html_parse.dart';
import '../../core/utils/subnet_util.dart';

Future<List<Map<String, dynamic>>> scanWifiHosts(String? ip) async {
  final prefix = getSubnet(ip);
  if (prefix == null) return [];

  final foundHosts = <Map<String, dynamic>>[];
  final commonPorts = [80, 554, 8080, 8000, 8888];

  // You can add ping_discover_network here if you want
  // For each IP:
  for (final ipHost in ['192.168.1.1', '192.168.1.2']) { // example placeholder
    final open = <int>[];
    for (final port in commonPorts) {
      try {
        final socket = await Socket.connect(ipHost, port, timeout: const Duration(milliseconds: 500));
        await socket.close();
        open.add(port);
      } catch (e) {}
    }
    final host = {'ip': ipHost, 'open_ports': open};
    if (open.contains(80) || open.contains(8080)) {
      try {
        final p = open.contains(80) ? 80 : 8080;
        final resp = await http.get(Uri.parse('http://$ipHost:$p/')).timeout(const Duration(seconds: 2));
        host['http_title'] = extractTitle(resp.body);
      } catch (e) {}
    }
    foundHosts.add(host);
  }

  return foundHosts;
}
