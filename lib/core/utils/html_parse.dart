String extractTitle(String html) {
  final reg = RegExp(r'<title>(.*?)<\/title>', caseSensitive: false);
  final m = reg.firstMatch(html);
  return m?.group(1) ?? '';
}
