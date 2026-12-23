import 'package:crewclock/model.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:site_core/site_core.dart';

import '../../../packages/site_core/test/support/languages.dart';

void main() {
  test('pay with overtime, half day and day off', () {
    final w = Worker(id: 'a', dailyWage: 80);
    final r = Rules(hoursPerDay: 8, otMultiplier: 1.25, offDay: DateTime.friday, offDayMultiplier: 1.5);
    // 2026-12-14 is a Monday; 2026-12-18 a Friday.
    final entries = [
      Entry(date: '2026-12-14', workerId: 'a', ot: 2), // 80 + 2*10*1.25 = 105
      Entry(date: '2026-12-15', workerId: 'a', mark: Mark.half), // 40
      Entry(date: '2026-12-16', workerId: 'a', mark: Mark.absent), // 0
      Entry(date: '2026-12-18', workerId: 'a'), // 80*1.5 = 120
      Entry(date: '2027-01-02', workerId: 'a'), // outside range
    ];
    final s = summarize(entries, [w], r, '2026-12-01', '2026-12-31')['a']!;
    expect(s.days, 2.5);
    expect(s.absent, 1);
    expect(s.ot, 2);
    expect(s.pay, closeTo(265, 1e-9));
  });
  test('the currency of an older version is kept', () async {
    await useLanguage('en');
    await const JsonStore('cc_rules').saveObject({'h': 9, 'c': 'AED'});
    await Repo.migrate();
    expect(Settings.instance.currency, 'AED');
    expect(Repo.rules().hoursPerDay, 9);
    Settings.instance.currency = 'JPY';
    await Repo.migrate();
    expect(Settings.instance.currency, 'JPY');
  });
}
