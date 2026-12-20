import 'package:flutter_test/flutter_test.dart';
import 'package:pricewatch/logic.dart';

void main() {
  test('parses feed and computes changes', () {
    final s = Series.parse({
      'series': {
        'copper': {'en': 'Copper', 'unit': 'USD/t', 'points': [['2026-01', 100], ['2026-02', 110], ['2026-03', 121]]},
      },
    }).single;
    expect(s.latest, 121);
    expect(s.change(1), closeTo(10, 1e-9));
    expect(s.change(2), closeTo(21, 1e-9));
    expect(s.change(12), isNull);
  });
  test('groups prices by material', () {
    final g = byMaterial([
      PriceEntry('Cement', 'A', 1.2, 'bag', DateTime(2026, 1)),
      PriceEntry('Cement ', 'B', 1.1, 'bag', DateTime(2026, 2)),
      PriceEntry('Steel', 'A', 600, 't', DateTime(2026, 1)),
    ]);
    expect(g['Cement']!.first.supplier, 'B');
    expect(g.length, 2);
  });
}
