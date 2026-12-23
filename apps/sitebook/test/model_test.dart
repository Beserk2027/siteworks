import 'package:flutter_test/flutter_test.dart';
import 'package:sitebook/model.dart';
import 'package:sitebook/report.dart';

import '../../../packages/site_core/test/support/languages.dart';

void main() {
  setUpAll(() => useLanguage('en'));
  test('range filter and report', () async {
    final all = [
      DiaryEntry(id: 'a', siteId: 's', date: DateTime(2026, 12, 1, 9), crew: [3, 2, 0, 0, 0, 0, 0, 1], work: 'Blockwork level 1', progress: 20),
      DiaryEntry(id: 'b', siteId: 's', date: DateTime(2026, 12, 7, 17), work: 'Plaster'),
      DiaryEntry(id: 'c', siteId: 's', date: DateTime(2026, 12, 8)),
    ];
    final r = inRange(all, DateTime(2026, 12, 1), DateTime(2026, 12, 7));
    expect(r.map((e) => e.id), ['a', 'b']);
    expect(r.first.headcount, 6);
    final json = DiaryEntry.fromJson(r.first.toJson());
    expect(json.crew.length, crewTrades.length);
    final bytes = await buildSiteReport(Site(id: 's', name: 'Villa 12', client: 'Owner'), r, DateTime(2026, 12, 1), DateTime(2026, 12, 7), watermark: true);
    expect(bytes.length, greaterThan(1000));
  });
}
