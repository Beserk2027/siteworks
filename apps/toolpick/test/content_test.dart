import 'package:flutter_test/flutter_test.dart';
import 'package:toolpick/content.dart';

import '../../../packages/site_core/test/support/languages.dart';

void main() {
  test('store links without and with tag', () {
    final s = {'name': 'A', 'url': 'https://www.amazon.com/s?k={q}&tag={tag}', 'tag': ''};
    expect(storeLink(s, '18V drill'), 'https://www.amazon.com/s?k=18V+drill');
    expect(storeLink({...s, 'tag': 'abc-20'}, 'x'), 'https://www.amazon.com/s?k=x&tag=abc-20');
  });
  test('rent or buy', () {
    final r = rentOrBuy(price: 1500, resalePct: 30, years: 3, maintenancePerYear: 100, daysPerYear: 20, rentPerDay: 40);
    expect(r.buyPerYear, closeTo(450, 1e-9));
    expect(r.rentPerYear, 800);
    expect(r.breakEvenDays, closeTo(11.25, 1e-9));
  });
  test('every spec value has Arabic wording', () async {
    await useLanguage('ar');
    for (final g in guides) {
      for (final s in g.specs) {
        for (final v in [s.$3, s.$4]) {
          if (v == 'SDS-plus') continue;
          expect(specValue(v), contains(RegExp('[\u0600-\u06FF]')), reason: '${g.en}: $v');
        }
      }
    }
  });
}
