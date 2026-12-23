import 'package:punchpro/home.dart';
import 'package:punchpro/main.dart';
import 'package:punchpro/model.dart';
import 'package:punchpro/report.dart';

import '../../../packages/site_core/test/support/languages.dart';

void main() {
  final villa = Project(id: 'p', name: 'Villa 12', client: 'Owner', defects: [
    for (final s in Status.values)
      Defect(id: s.name, title: 'Paint stain', status: s, trade: 2, due: DateTime(2026, 12, 30), x: .5, y: .5),
  ]);
  testEveryLanguage(config, const HomePage(), prepare: () => Repo.save(villa));
  testPdfInEveryLanguage('handover', () => buildReport(villa));
}
