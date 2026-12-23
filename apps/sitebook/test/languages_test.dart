import 'package:sitebook/home.dart';
import 'package:sitebook/main.dart';
import 'package:sitebook/model.dart';
import 'package:sitebook/report.dart';

import '../../../packages/site_core/test/support/languages.dart';

void main() {
  final site = Site(id: 's', name: 'Villa 12', client: 'Owner');
  final entry = DiaryEntry(id: 'a', siteId: 's', date: DateTime.now(), crew: [3, 2, 1, 1, 1, 1, 1, 1],
      work: 'Blockwork level 1', issues: 'Late delivery', materials: '200 bags', visitors: 'Municipality', progress: 20);
  testEveryLanguage(config, const HomePage(), prepare: () async {
    await Repo.saveSites([site]);
    await Repo.saveEntry(entry);
  });
  testPdfInEveryLanguage('diary', () => buildSiteReport(site, [entry], entry.date, entry.date, watermark: true));
}
