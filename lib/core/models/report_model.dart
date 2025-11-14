import 'finding.dart';

class ReportModel {
  final List<Finding> findings = [];

  void add(Finding f) => findings.add(f);

  Map<String, dynamic> toJson() => {
        'generated_at': DateTime.now().toIso8601String(),
        'findings': findings.map((f) => f.toJson()).toList(),
      };
}
