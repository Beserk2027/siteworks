import 'package:flutter_test/flutter_test.dart';
import 'package:punchpro/model.dart';
import 'package:punchpro/report.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  String trade(String t) => trades[suggestTrade(t)].$1;
  test('trade suggestions', () {
    expect(trade('Water leak under sink'), 'Plumbing');
    expect(trade('Socket not working'), 'Electrical');
    expect(trade('Cracked tile in hall'), 'Tiling');
    expect(trade('تسريب ماء في الحمام'), 'Plumbing');
    expect(trade('Something odd'), 'Other');
  });
  test('json round trip and report', () async {
    final p = Project(id: 'p', name: 'Villa 12', defects: [Defect(id: 'a', title: 'Paint stain', status: Status.closed, x: .5, y: .5)]);
    final q = Project.fromJson(p.toJson());
    expect(q.count(Status.closed), 1);
    final bytes = await buildReport(q);
    expect(bytes.length, greaterThan(1000));
  });
}
